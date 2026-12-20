# 60회차 대표 지시: 지금 미출고로 잡힌 주문 전부 미출고 목록에서 제외 (2026-12-20 22:20)
set -e
cd /opt/nogui-order
./venv/bin/python - <<'PY'
import json, glob, re, os
D="/opt/nogui-order"
shipped={json.loads(l)["key"] for l in open(D+"/shipped.jsonl",encoding="utf-8")}
canc=set(open(D+"/cancelled.txt").read().split()) if os.path.exists(D+"/cancelled.txt") else set()
add=[]
for f in sorted(glob.glob(D+"/발주서_테스트_*_*_*.ids")):
    m=re.search(r"_(\d{8})_\d{4}_(.+)\.ids$",f)
    if not m or m.group(2) in ("미분류","품절확인"): continue
    rj=f[:-4]+".rows.json"
    pairs=[(o["key"],o["product"]) for row in json.load(open(rj)) for o in row] if os.path.exists(rj) else [(l.split("\t")[0],"") for l in open(f).read().splitlines()]
    for k,p in pairs:
        if k and k not in shipped and k not in canc and k not in [a[0] for a in add]:
            add.append((k,p,m.group(1),m.group(2)))
with open(D+"/cancelled.txt","a") as fo:
    for k,p,d,s in add: fo.write(k+"\n"); print("제외:",d,s,p[:30])
print("미출고에서 제외:",len(add),"건")
PY
