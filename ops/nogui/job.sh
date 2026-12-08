# 9회차 봄담은꽃 10줄 내역 확인 (2026-12-09 02:22)
cd /opt/nogui-order
F=발주서_테스트_20261209_0217
./venv/bin/python - "$F" <<'PY'
import openpyxl, sys
f = sys.argv[1]
ids = open(f + ".ids", encoding="utf-8").read().split()
ws = openpyxl.load_workbook(f + ".xlsx").active
rows = list(ws.iter_rows(min_row=2, values_only=True))
key = {}
for r, i in zip(rows, ids): key[(r[0], r[2], r[4])] = i
w2 = openpyxl.load_workbook(f + "_봄담은꽃.xlsx").active
print("상품 | 수량 | 받는분(가림) | 플랫폼 | 주문번호")
for r in w2.iter_rows(min_row=2, values_only=True):
    nm = str(r[2] or ""); masked = nm[:1] + "*" * max(len(nm) - 1, 0)
    print(r[0], "|", r[1], "|", masked, "|", r[7], "|", key.get((r[0], r[2], r[4]), "?"))
PY
echo; echo "== 쿠팡 주문일시"
./venv/bin/python - <<'PY'
import hmac, hashlib, requests
from datetime import datetime, timezone, timedelta
env = dict(l.strip().split("=",1) for l in open("/opt/nogui-order/.env", encoding="utf-8") if "=" in l and not l.startswith("#"))
KST = timezone(timedelta(hours=9)); now = datetime.now(KST); frm = now - timedelta(hours=73)
vid = env["COUPANG_VENDOR_ID"]; path = f"/v2/providers/openapi/apis/api/v4/vendors/{vid}/ordersheets"
q = f"createdAtFrom={frm:%Y-%m-%d}&createdAtTo={now:%Y-%m-%d}&status=ACCEPT&maxPerPage=50"
d = datetime.now(timezone.utc).strftime("%y%m%dT%H%M%SZ")
sig = hmac.new(env["COUPANG_SECRET_KEY"].encode(), (d+"GET"+path+q).encode(), hashlib.sha256).hexdigest()
r = requests.get("https://api-gateway.coupang.com"+path+"?"+q, headers={"Authorization": f"CEA algorithm=HmacSHA256, access-key={env['COUPANG_ACCESS_KEY']}, signed-date={d}, signature={sig}"}, timeout=20)
for o in r.json().get("data", []):
    print(o.get("orderId"), o.get("orderedAt"), o.get("paidAt"), o.get("status"), [i.get("vendorItemName") for i in o.get("orderItems", [])])
PY
