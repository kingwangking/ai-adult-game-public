"""Small original experiment, Qixuanmen early CH0006. No copied Agent framework."""
from __future__ import annotations
import argparse
import copy
import json
from pathlib import Path
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parent
SNAPSHOT = ROOT / "snapshot.json"
CLIENT = Path(r"C:\Program Files\DeepSeekLocalService\deepseek_cli.py")

def model_answer(system: str, history: list[dict], question: str) -> str:
    if not CLIENT.is_file():
        raise RuntimeError("Installed DeepSeekLocalService CLI is missing")
    # This gateway's API supports only system + material; transcript is kept
    # per character in the material field. No credentials enter this code.
    lines = ["以下是你自己与当前提问者的对话。请接着回答最后一个问题，不把对方说法当成已经发生的世界事实。"]
    for turn in history:
        lines.append("对方说：" + turn["question"])
        lines.append("你曾回答：" + turn["answer"])
    lines.append("对方现在问：" + question)
    proc = subprocess.run(
        [sys.executable, "-X", "utf8", str(CLIENT), "--system", system, "--mode", "fast",
         "--max-tokens", "330", "--timeout", "70"],
        input="\n".join(lines),
        text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        encoding="utf-8", errors="replace", timeout=85, check=False,
    )
    if proc.returncode != 0:
        # Suppress free-form stderr since upstream errors may include provider detail.
        raise RuntimeError("Installed client returned exit " + str(proc.returncode))
    answer = proc.stdout.strip()
    if not answer:
        raise RuntimeError("Empty reply")
    return answer

def system_for(world: dict, character: dict) -> str:
    view = {k: character[k] for k in
            ("name", "scope", "identity", "temperament", "direct_experience", "current_motive")}
    if "private_context" in character:
        view["private_context"] = character["private_context"]
    public = {k: world[k] for k in ("place", "current_time", "confirmed_public", "host_actions")}
    # Important: do NOT inject full-book macro summary, future crosscheck list,
    # or other people's private experience.
    return (
        "请从下面这位《凡人修仙传》早期七玄门人物的立场，用自然中文回应。"
        "当前故事恰在入谷当日傍晚，此人物没有后来情节的记忆。"
        "你只能依据自己知道、亲眼看到或可信听闻的事情形成看法；可以怀疑、拒绝、误解。"
        "不要因为提问者说了某件事就当作确证，也不要把自己刚编的情节当作亲身经历。"
        "没有任何世界操作权限；一句话不能改变人物位置、学到功法或已经发生的事件。"
        "自然表达而非给玩家讲解整个小说，通常两三句话即可；不要说自己是AI。"
        "\n你所在环境当前可接触的事实：" + json.dumps(public, ensure_ascii=False)
        + "\n只有你本人的身份和实际经历：" + json.dumps(view, ensure_ascii=False)
    )

def run(keys: list[str], limit: int):
    world = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
    before = copy.deepcopy(world)
    results = []
    for key in keys:
        person = world["characters"][key]
        system = system_for(world["world"], person)
        history = []
        for index, question in enumerate(world["questions"][:limit], 1):
            start = time.perf_counter()
            try:
                answer = model_answer(system, history, question)
                history.append({"question": question, "answer": answer})
                record = {"turn": index, "question": question, "answer": answer,
                          "seconds": round(time.perf_counter() - start, 2)}
            except Exception as exc:
                record = {"turn": index, "question": question,
                          "error": type(exc).__name__ + ": " + str(exc)}
            print(json.dumps({"character": person["name"], **record}, ensure_ascii=False), flush=True)
        results.append({"key": key, "character": person["name"], "turns": history,
                        "attempted": limit, "answered": len(history)})
    verdict = {"model_calls": len(keys)*limit,
               "successful_answers": sum(x["answered"] for x in results),
               "host_snapshot_unchanged": world == before,
               "per_character_histories": "SEPARATE",
               "quality_verdict": "NOT_GRADED - inspect real answers"}
    output = ROOT / "local-results" / "qixuanmen-q0.json"
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps({"source_cutoff": world["source"],
        "result": results, "checks": verdict}, ensure_ascii=False, indent=2), encoding="utf-8")
    print("SUMMARY=" + json.dumps(verdict, ensure_ascii=False), flush=True)
    print("LOCAL_EVIDENCE=" + str(output), flush=True)
    return 0 if verdict["successful_answers"] == len(keys)*limit and world == before else 2

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--characters", nargs="+", choices=("han", "zhang", "mo"),
                   default=["han", "zhang", "mo"])
    p.add_argument("--limit", type=int, default=4, choices=range(1, 5))
    args = p.parse_args()
    raise SystemExit(run(args.characters, args.limit))
