# 44회차 한웅큼 송장 464011119320(조**) 후보 2건 원인 확인 + 쿠팡 발주확인 0건 확인 (2026-12-14 22:50)
cd /opt/nogui-order
cat > /tmp/chk.py <<'PY'
import json, re, glob, openpyxl
D="/opt/nogui-order"
shipped={json.loads(l)["key"]:json.loads(l) for l in open(D+"/shipped.jsonl",encoding="utf-8")}
for f in sorted(glob.glob(D+"/발주서_테스트_*_한웅큼.ids")):
    x=f[:-4]+".xlsx"; rj=f[:-4]+".rows.json"
    rows=list(openpyxl.load_workbook(x).active.iter_rows(min_row=2,values_only=True))
    orders=json.load(open(rj)) if __import__("os").path.exists(rj) else [[dict(zip(("key","ack"),l.split("\t")),product=r[0],qty=r[1])] for r,l in zip(rows,open(f).read().splitlines())]
    for r,os_ in zip(rows,orders):
        if str(r[2] or "").startswith("조"):
            for o in os_:
                s=shipped.get(o["key"])
                print(f.split("_테스트_")[1], "|", str(r[2])[:1]+"**", "| 전화끝4", re.sub(r"\D","",str(r[3]))[-4:], "|", o["key"], o["product"][:20], o.get("qty"), "| 출고:", (s["date"],s["track"]) if s else "없음")
PY
./venv/bin/python /tmp/chk.py; rm -f /tmp/chk.py
echo "== 12/14 발주 ids (쿠팡/네이버 개수)"
for f in 발주서_테스트_20261214_*_*.ids; do echo "$f: C $(grep -c '^C' $f) / N $(grep -c '^N' $f) / 확인키 C $(cut -f2 $f | grep -c '^C')"; done
echo "== 발주 실행 기록 (cron 로그)"
grep -rl "쿠팡 발주확인" /var/log 2>/dev/null | head -3
ls -t /opt/nogui-order/*.log 2>/dev/null | head -3; for l in $(ls -t /opt/nogui-order/*.log 2>/dev/null | head -1); do tail -40 $l; done
