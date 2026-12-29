import csv
import hashlib
import io
import json
import os
import pathlib
import subprocess
from collections import Counter

AUDIT = pathlib.Path(r"D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026")
PCK_LIST = AUDIT / "pck-resource-listing.tsv"
SOURCE_MANIFEST = AUDIT / "source-allowed-paths.tsv"
STAGE = pathlib.Path(r"D:\Dev\Repos\_verification\bootstrap-playable-v0-gatefix-20261026\work\project")
OUT = AUDIT / "pck-closure-audit"
OUT.mkdir(parents=True, exist_ok=True)

def digest(path):
    h = hashlib.sha256()
    n = 0
    with path.open("rb") as f:
        while True:
            b = f.read(1024 * 1024)
            if not b:
                break
            n += len(b)
            h.update(b)
    return n, h.hexdigest()

def posix(path):
    return path.replace("\\", "/").lstrip("/")

with PCK_LIST.open(encoding="utf-8-sig", newline="") as f:
    pck = list(csv.DictReader(f, delimiter="\t"))
with SOURCE_MANIFEST.open(encoding="utf-8-sig", newline="") as f:
    source_rows = list(csv.DictReader(f, delimiter="\t"))
source = {posix(r["path"]): r for r in source_rows}
pck_names = {r["path"] for r in pck}

# Verify that the staged source copy corresponds to the exact source Git blobs
# after normalizing only checkout line endings (the staging worktree uses CRLF).
stage_source_verification = Counter()
stage_source = {}
stage_source_other_differences = []
git_batch = subprocess.run(
    ["git", "-C", r"C:\Users\LOCAL_USER\.codex\worktrees\bootstrap-playable-v0\ai-adult-game", "cat-file", "--batch"],
    input="".join(r["blob_sha"] + "\n" for r in source_rows).encode("ascii"),
    stdout=subprocess.PIPE,
    stderr=subprocess.PIPE,
)
if git_batch.returncode:
    raise RuntimeError("git cat-file --batch failed: " + git_batch.stderr.decode("utf-8", "replace"))
git_blob_stream = io.BytesIO(git_batch.stdout)
git_blobs = {}
for row in source_rows:
    header = git_blob_stream.readline().decode("ascii", "replace").strip().split()
    if len(header) != 3 or header[1] != "blob":
        raise RuntimeError("unexpected git cat-file batch header: " + repr(header))
    size = int(header[2])
    payload = git_blob_stream.read(size)
    if len(payload) != size or git_blob_stream.read(1) != b"\n":
        raise RuntimeError("invalid git cat-file batch payload for " + row["path"])
    git_blobs[row["blob_sha"]] = payload
for path, row in source.items():
    fp = STAGE.joinpath(*path.split("/"))
    if not fp.is_file():
        stage_source_verification["stage_source_missing"] += 1
        continue
    n, sha256 = digest(fp)
    raw = git_blobs[row["blob_sha"]]
    stage_source_verification["tracked_source_file"] += 1
    if fp.read_bytes() == raw:
        stage_source_verification["stage_raw_equals_git_blob"] += 1
    elif fp.read_bytes().replace(b"\r\n", b"\n").replace(b"\r", b"\n") == raw.replace(b"\r\n", b"\n").replace(b"\r", b"\n"):
        stage_source_verification["stage_matches_git_after_newline_normalization"] += 1
    else:
        stage_source_verification["stage_other_difference"] += 1
        stage_source_other_differences.append({"path": path, "git_blob_sha1": row["blob_sha"], "git_blob_bytes": int(row["bytes"]), "stage_bytes": n, "stage_sha256": sha256})
    stage_source[path] = {"path": path, "bytes": n, "sha256": sha256, "blob_sha": row["blob_sha"]}

stage_generated = {}
godot_dir = STAGE / ".godot"
for fp in godot_dir.rglob("*"):
    if fp.is_file():
        rel = ".godot/" + fp.relative_to(godot_dir).as_posix()
        n, sha256 = digest(fp)
        stage_generated[rel] = {"bytes": n, "sha256": sha256}

def extension(path):
    return pathlib.PurePosixPath(path).suffix.lower()

rows = []
for r in pck:
    p = posix(r["path"].removeprefix("res://"))
    n, sha = int(r["bytes"]), r["sha256"]
    category, evidence, counterpart, exact = "unexplained", "no source/stage path relation", "", False
    if p.startswith(".godot/"):
        st = stage_generated.get(p)
        if st and st["bytes"] == n and st["sha256"] == sha:
            category, evidence, counterpart, exact = "stage_generated_exact_sha", "PCK resource SHA/size equals clean staging .godot artifact", str(STAGE / pathlib.Path(*p.split("/"))), True
        elif st and p in {".godot/global_script_class_cache.cfg", ".godot/uid_cache.bin"}:
            category, evidence, counterpart = "godot_generated_export_metadata", "known Godot class/UID cache path; exporter PCK bytes differ from staged editor cache", str(STAGE / pathlib.Path(*p.split("/")))
        elif st:
            category, evidence, counterpart = "stage_generated_path_hash_diff", "same stage-generated path but bytes/hash differ", str(STAGE / pathlib.Path(*p.split("/")))
        else:
            category, evidence = "generated_metadata_path_unmatched", "PCK .godot path absent from clean staging .godot tree"
    elif p == "icudt_godot.dat":
        category, evidence = "godot_engine_icu_resource", "Godot 4.7.2 export/runtime ICU data resource; no application source counterpart"
    elif p == "project.binary":
        category, evidence, counterpart = "godot_exported_project_metadata", "Godot export-generated compiled project settings; derived from project.godot", str(STAGE / "project.godot")
    elif p.endswith(".import") and p[:-len(".import")] in source:
        original = p[:-len(".import")]
        sidecar = STAGE.joinpath(*p.split("/"))
        if sidecar.is_file():
            sn, ssha = digest(sidecar)
            if sn == n and ssha == sha:
                category, evidence, counterpart, exact = "godot_import_metadata_exact_sha", "generated import sidecar SHA/size equals clean stage sidecar; references tracked source", str(STAGE / pathlib.Path(*p.split("/"))), True
            else:
                category, evidence, counterpart = "godot_import_metadata_for_source", "generated import metadata references same-path tracked source", original
        else:
            category, evidence, counterpart = "godot_import_metadata_for_source", "generated import metadata references same-path tracked source", original
    elif p in source:
        s = stage_source.get(p)
        if s and s["bytes"] == n and s["sha256"] == sha:
            category, evidence, counterpart, exact = "source_exact_sha", "PCK resource SHA/size equals tracked source file", str(STAGE / pathlib.Path(*p.split("/"))), True
        else:
            category, evidence, counterpart = "source_path_bytes_changed", "tracked source path exists but PCK bytes differ (compiled/rewritten/import data)", str(STAGE / pathlib.Path(*p.split("/")))
    elif p.endswith(".remap"):
        original = p[:-len(".remap")]
        if original in source:
            category, evidence, counterpart = "godot_remap_for_source", "export remap metadata corresponds to tracked resource path", original
        else:
            category, evidence = "remap_target_path_unmatched", "remap path has no same-path tracked source"
    elif extension(p) == ".gdc":
        original = p[:-len(".gdc")] + ".gd"
        if original in source:
            category, evidence, counterpart = "compiled_gdscript_source", "Godot compiled GDScript; same relative path tracked as .gd source", original
        else:
            category, evidence = "compiled_gdscript_unmatched", "no same-path tracked .gd source"
    elif extension(p) == ".scn":
        original = p[:-len(".scn")] + ".tscn"
        if original in source:
            category, evidence, counterpart = "compiled_scene_source", "Godot compiled scene; same relative path tracked as .tscn source", original
        else:
            category, evidence = "compiled_scene_unmatched", "no same-path tracked .tscn source"
    elif extension(p) == ".res":
        original = p[:-len(".res")] + ".tres"
        if original in source:
            category, evidence, counterpart = "compiled_resource_source", "Godot compiled resource; same relative path tracked as .tres source", original
        else:
            category, evidence = "compiled_resource_unmatched", "no same-path tracked .tres source"
    elif extension(p) == ".translation":
        stem = pathlib.PurePosixPath(p).with_suffix("").as_posix()
        matches = [q for q in source if q == stem + ".po" or pathlib.PurePosixPath(q).stem == pathlib.PurePosixPath(stem).stem and q.endswith(".po")]
        if matches:
            category, evidence, counterpart = "compiled_translation_source", "Godot compiled translation; source PO candidate(s) tracked", ";".join(matches)
        else:
            category, evidence = "compiled_translation_unmatched", "no tracked PO candidate"
    elif extension(p) == ".ctex":
        category, evidence = "imported_texture_generated_path_outside_godot", "imported texture output not stored under .godot path"
    elif extension(p) in {".sample", ".bin"}:
        category, evidence = "imported_audio_or_binary_generated_path_outside_godot", "imported output not stored under .godot path"
    rows.append({"pck_path": "res://" + p, "bytes": n, "sha256": sha, "category": category, "exact_sha_match": str(exact).lower(), "counterpart": counterpart, "evidence": evidence})

relation_validation = {"relation_rows": 0, "counts_by_type": {}, "missing_tracked_sources": [], "missing_pck_targets": [], "parse_error_rows": 0}
relation_file = OUT / "pck-relations.tsv"
if relation_file.is_file():
    with relation_file.open(encoding="utf-8-sig", newline="") as f:
        relations = list(csv.DictReader(f, delimiter="\t"))
    relation_validation["relation_rows"] = len(relations)
    relation_counts = Counter(r["type"] for r in relations)
    relation_validation["counts_by_type"] = dict(relation_counts)
    for relation in relations:
        source_path = posix(relation["source_path"].removeprefix("res://"))
        if source_path not in source:
            relation_validation["missing_tracked_sources"].append({"path": relation["path"], "source_path": source_path})
        if relation.get("parse_error", ""):
            relation_validation["parse_error_rows"] += 1
        for target in filter(None, relation["target_paths"].split(";")):
            if target not in pck_names:
                relation_validation["missing_pck_targets"].append({"path": relation["path"], "target": target})

fields = ["pck_path", "bytes", "sha256", "category", "exact_sha_match", "counterpart", "evidence"]
with (OUT / "pck-closure.tsv").open("w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=fields, delimiter="\t", lineterminator="\n")
    w.writeheader()
    w.writerows(rows)

summary = {
    "source_commit": "26136d2ef8d48dd336904d3771620c29c8c7806c",
    "source_manifest_count": len(source_rows),
    "stage_source_verification": dict(stage_source_verification),
    "stage_source_other_differences": stage_source_other_differences,
    "stage_generated_file_count": len(stage_generated),
    "pck_resource_count": len(rows),
    "pck_resource_bytes": sum(int(x["bytes"]) for x in rows),
    "pck_class_counts": dict(Counter(x["category"] for x in rows)),
    "unexplained": [x for x in rows if x["category"] == "unexplained" or x["category"].endswith("unmatched") or x["category"].endswith("diff")],
    "remap_import_relation_validation": relation_validation,
    "exact_sha_match_count": sum(x["exact_sha_match"] == "true" for x in rows),
}
(OUT / "pck-closure-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(json.dumps(summary, ensure_ascii=False, indent=2))
print("mapping=" + str(OUT / "pck-closure.tsv"))
print("summary=" + str(OUT / "pck-closure-summary.json"))
