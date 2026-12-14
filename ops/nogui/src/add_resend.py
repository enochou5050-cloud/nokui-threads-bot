"""다시 보낼 주문(resend.txt)을 오늘 발주서에 붙인다. 한 번 쓰면 resend.txt는 resend_done_<날짜>.txt로 바뀜.
resend.txt 한 줄: <발주서 기준 이름(예: 발주서_테스트_20261214_0200)>\t<거래처>\t<상품에 들어간 단어>
- 원래 발주서 줄(받는 분·주소 등)을 그대로 가져와 오늘 발주서 맨 아래에 붙임
- 이미 발주확인된 주문이라 resend_noack.txt에 확인키를 적어 send_orders가 발주확인을 다시 누르지 않게 함"""
import os, json, glob, re, openpyxl
from datetime import datetime, timezone, timedelta
D = "/opt/nogui-order"; KST = timezone(timedelta(hours=9))
R = D + "/resend.txt"
if not os.path.exists(R): raise SystemExit
src = sorted(f for f in glob.glob(D + "/발주서_테스트_*.xlsx") if re.search(r"_\d{8}_\d{4}\.xlsx$", f))[-1]
base = src[:-5]
wb = openpyxl.load_workbook(src); ws = wb.active
ids = open(base + ".ids", encoding="utf-8").read().splitlines() if os.path.exists(base + ".ids") else []
have = {l.split("\t")[0] for l in ids}
noack, added = [], 0
for line in open(R, encoding="utf-8").read().splitlines():
    if not line.strip() or line.startswith("#"): continue
    ob, sup, word = line.split("\t")
    x = f"{D}/{ob}_{sup}.xlsx"; rj = f"{D}/{ob}_{sup}.rows.json"
    rows = list(openpyxl.load_workbook(x).active.iter_rows(min_row=2, values_only=True))
    orders = json.load(open(rj, encoding="utf-8")) if os.path.exists(rj) else [[dict(zip(("key", "ack"), l.split("\t")))] for l in open(x[:-5] + ".ids", encoding="utf-8").read().splitlines()]
    for r, os_ in zip(rows, orders):
        for o in os_:
            prod = o.get("product") or str(r[0])
            if word in str(prod) and o["key"] not in have:
                ws.append([prod, o.get("qty", r[1])] + list(r[2:8])); ids.append(f"{o['key']}\t{o['ack']}")
                have.add(o["key"]); noack.append(o["ack"]); added += 1
                print("다시 발주:", sup, prod[:30])
wb.save(src); open(base + ".ids", "w", encoding="utf-8").write("\n".join(ids))
open(D + "/resend_noack.txt", "a", encoding="utf-8").write("".join(a + "\n" for a in noack))
os.rename(R, f"{D}/resend_done_{datetime.now(KST):%Y%m%d}.txt")
print("다시 발주 붙임:", added, "건")
