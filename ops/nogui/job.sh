# 74회차 수국 임** 취소건 출고기록 삭제 (2026-12-29 16:36)
set -e
cd /opt/nogui-order
cp shipped.jsonl backup_20261212/shipped.jsonl.$(date +%s)
./venv/bin/python - <<'PY'
import json
L=open("shipped.jsonl",encoding="utf-8").read().splitlines()
keep,gone=[],[]
for l in L:
    try: d=json.loads(l)
    except Exception: keep.append(l); continue
    (gone if d.get("track")=="464111241005" else keep).append(l if d.get("track")!="464111241005" else d)
open("shipped.jsonl","w",encoding="utf-8").write("\n".join(keep)+"\n")
c=open("cancelled.txt",encoding="utf-8").read().split()
with open("cancelled.txt","a",encoding="utf-8") as f:
    for d in gone:
        print("삭제:", d["product"][:25], d["key"], d["track"])
        if d["key"] not in c: f.write(d["key"]+"\n")
print("삭제 건수", len(gone))
PY
echo "===== 12/29 기록분 손익"
./venv/bin/python settle.py --date 20261229
