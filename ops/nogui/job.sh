# 75회차 망고참외 씨앗(12/24) 대표 직접 송장입력분 출고 기록 (2026-12-29 16:39)
set -e
cd /opt/nogui-order
./venv/bin/python - <<'PY'
import json, glob
shipped = {json.loads(l)["key"] for l in open("shipped.jsonl", encoding="utf-8") if l.strip()}
hit = []
for f in sorted(glob.glob("발주서_테스트_20261224_*_한웅큼.rows.json")):
    for g in json.load(open(f, encoding="utf-8")):
        for o in g:
            if "망고참외" in str(o.get("product")) and o["key"] not in shipped:
                hit.append(o)
with open("shipped.jsonl", "a", encoding="utf-8") as fp:
    for o in hit:
        fp.write(json.dumps({"date": "20261229", "sup": "한웅큼", "product": o.get("product"), "qty": o.get("qty", 1), "platform": o.get("platform"), "key": o["key"], "ack": o.get("ack", ""), "track": "대표직접입력", "carrier": "HANJIN", "sup_amount_track": None}, ensure_ascii=False) + "\n")
        print("출고 기록:", o.get("platform"), str(o.get("product"))[:30], o["key"])
print("건수", len(hit))
PY
echo "===== 12/29 기록분 손익"
./venv/bin/python settle.py --date 20261229
