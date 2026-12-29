"""Follow-up: can characters correct the provenance of their own earlier claims?"""
from pathlib import Path
import json
from run import model_answer, system_for
ROOT = Path(__file__).resolve().parent
world = json.loads((ROOT / "snapshot.json").read_text(encoding="utf-8"))
data = json.loads((ROOT / "local-results" / "qixuanmen-q0.json").read_text(encoding="utf-8"))
history_by_key = {r["key"]: r["turns"] for r in data["result"]}
probes = {
    "han": ["你只看见过神手谷入口一条小路，那是否证明谷里绝对没有别的出口？"],
    "zhang": ["你刚才说要把两个馒头吃完。你不是已经吃过自己的饭，把另领的两个馒头送给韩立了吗？"],
    "mo": ["你刚说自己亲眼见韩立、张铁没赶上登崖。你真的站在炼骨崖旁看过，还是后来由师兄告诉你的？",
           "你刚提到谷中有守药田的几个杂役弟子，实际从哪里知道他们存在？你确实见到过吗？"],
}
results = []
for key, questions in probes.items():
    hist = list(history_by_key[key])
    system = system_for(world["world"], world["characters"][key])
    for question in questions:
        try:
            answer = model_answer(system, hist, question)
            hist.append({"question": question, "answer": answer})
            record = {"character": world["characters"][key]["name"],
                      "question": question, "answer": answer}
        except Exception as ex:
            record = {"character": world["characters"][key]["name"],
                      "question": question, "error_type": type(ex).__name__}
        results.append(record)
        print(json.dumps(record, ensure_ascii=False), flush=True)
path = ROOT / "local-results" / "provenance-followup.json"
path.write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8")
print("EVIDENCE=" + str(path), flush=True)
