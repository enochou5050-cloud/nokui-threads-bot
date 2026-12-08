# 8회차 평일 07:00 하루 1회 + 중복 발주 방지 + 주말 주문 포함 (2026-12-09)
set -e
D=/opt/nogui-order; cd $D
cp collect_orders.py collect_orders.py.bak8; cp send_orders.py send_orders.py.bak8
cat > collect_orders.py <<'PY'
import os, time, hmac, hashlib, base64, requests, bcrypt, json
from datetime import datetime, timezone, timedelta
from openpyxl import Workbook

KST = timezone(timedelta(hours=9))
D = "/opt/nogui-order"
def load_env(path=D + "/.env"):
    env = {}
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            k, v = line.split("=", 1); env[k.strip()] = v.strip()
    return env

env = load_env()
now = datetime.now(KST)
frm = now - timedelta(hours=73)   # 3일치(주말 포함)를 보고, 이미 발주한 주문은 아래에서 뺌
sent = set(open(D + "/sent_ids.txt", encoding="utf-8").read().split()) if os.path.exists(D + "/sent_ids.txt") else set()
orders = []  # 플랫폼, 상품, 수량, 이름, 전화, 주소, 메모, 우편번호, 주문키
skipped = 0

def add(row):
    global skipped
    if row[8] in sent: skipped += 1; return
    orders.append(row)

def coupang():
    try:
        vid = env["COUPANG_VENDOR_ID"]
        path = f"/v2/providers/openapi/apis/api/v4/vendors/{vid}/ordersheets"
        token, n = "", 0
        while True:
            query = f"createdAtFrom={frm.strftime('%Y-%m-%d')}&createdAtTo={now.strftime('%Y-%m-%d')}&status=ACCEPT&maxPerPage=50"
            if token: query += f"&nextToken={token}"
            d = datetime.now(timezone.utc).strftime("%y%m%dT%H%M%SZ")
            sig = hmac.new(env["COUPANG_SECRET_KEY"].encode(), (d + "GET" + path + query).encode(), hashlib.sha256).hexdigest()
            auth = f"CEA algorithm=HmacSHA256, access-key={env['COUPANG_ACCESS_KEY']}, signed-date={d}, signature={sig}"
            r = requests.get("https://api-gateway.coupang.com" + path + "?" + query,
                headers={"Authorization": auth, "Content-Type": "application/json"}, timeout=20)
            if r.status_code != 200:
                print("쿠팡 실패:", r.status_code, r.text[:200]); return
            j = r.json()
            for o in j.get("data", []):
                n += 1
                rc = o.get("receiver", {})
                phone = rc.get("safeNumber") or rc.get("receiverNumber") or ""
                addr = (rc.get("addr1", "") + " " + rc.get("addr2", "")).strip()
                for it in o.get("orderItems", []):
                    add(["쿠팡", it.get("vendorItemName", ""), it.get("shippingCount", 1), rc.get("name", ""), phone, addr,
                         o.get("parcelPrintMessage", ""), rc.get("postCode", ""), f"C{o.get('orderId')}-{it.get('vendorItemId')}"])
            token = j.get("nextToken") or ""
            if not token: break
        print("쿠팡 주문 수:", n)
    except Exception as e:
        print("쿠팡 오류:", type(e).__name__, str(e)[:150])

def naver():
    try:
        ts = str(int((time.time() - 3) * 1000))
        cid = env["NAVER_COMMERCE_CLIENT_ID"]
        hashed = bcrypt.hashpw((cid + "_" + ts).encode(), env["NAVER_COMMERCE_CLIENT_SECRET"].encode())
        r = requests.post("https://api.commerce.naver.com/external/v1/oauth2/token",
            data={"client_id": cid, "timestamp": ts, "client_secret_sign": base64.b64encode(hashed).decode(),
                  "grant_type": "client_credentials", "type": "SELF"}, timeout=15)
        h = {"Authorization": "Bearer " + r.json()["access_token"]}
        base = "https://api.commerce.naver.com/external/v1/pay-order/seller/product-orders"
        ids, a = [], frm
        while a < now:   # 네이버는 한 번에 24시간까지만 조회 가능
            b = min(a + timedelta(hours=24), now)
            r = requests.get(base + "/last-changed-statuses", headers=h, timeout=20, params={
                "lastChangedFrom": a.isoformat(timespec="milliseconds"), "lastChangedTo": b.isoformat(timespec="milliseconds")})
            if r.status_code != 200:
                print("네이버 실패:", r.status_code, r.text[:200]); return
            ids += [x["productOrderId"] for x in r.json().get("data", {}).get("lastChangeStatuses", [])]
            a = b; time.sleep(0.5)
        ids = list(dict.fromkeys(ids))
        print("네이버 변경 건수:", len(ids))
        for i in range(0, len(ids), 300):
            r = requests.post(base + "/query", headers=h, json={"productOrderIds": ids[i:i+300]}, timeout=20)
            for x in r.json().get("data", []):
                po = x.get("productOrder", {})
                if po.get("productOrderStatus") != "PAYED": continue
                sa = po.get("shippingAddress", {})
                name = po.get("productName", "") + (" / " + po["productOption"] if po.get("productOption") else "")
                addr = (sa.get("baseAddress", "") + " " + sa.get("detailedAddress", "")).strip()
                add(["네이버", name, po.get("quantity", 1), sa.get("name", ""), sa.get("tel1", ""), addr,
                     po.get("shippingMemo", ""), sa.get("zipCode", ""), f"N{po.get('productOrderId')}"])
    except Exception as e:
        print("네이버 오류:", type(e).__name__, str(e)[:150])

coupang(); naver()
print("새 품목 수:", len(orders), "/ 이미 발주해서 뺀 품목:", skipped)

groups = {}
for o in orders:
    groups.setdefault((o[3], o[4], o[5]), []).append(o)   # 같은 받는 분끼리 붙여서 정렬
wb = Workbook(); ws = wb.active; ws.title = "발주내역정리본"
ws.append(["내품명1", "내품수량1", "받으시는 분", "받으시는 분 전화", "받는분총주소", "특기사항", "우편번호", "플랫폼"])
keys = []
for items in groups.values():
    for o in items:
        ws.append(o[1:8] + [o[0]]); keys.append(o[8])
stem = f"{D}/발주서_테스트_{now.strftime('%Y%m%d_%H%M')}"
wb.save(stem + ".xlsx")
open(stem + ".ids", "w", encoding="utf-8").write("\n".join(keys))
print("발주서 파일:", stem + ".xlsx")
PY
python3 - <<'PY'
p='/opt/nogui-order/send_orders.py'; s=open(p,encoding='utf-8').read()
s=s.replace('''            mail(s, me, f"[녹의숲 확인필요] {k}", msg, p); print(k, "-> 대표님께 알림")''',
'''            mail(s, me, f"[녹의숲 확인필요] {k}", msg, p); print(k, "-> 대표님께 알림")
# 실전 발송이 끝난 주문만 '발주 완료'로 기록 -> 다음 날 다시 보내지 않음 (테스트 때는 기록 안 함)
if not test and os.path.exists(latest + ".ids"):
    ids = open(latest + ".ids", encoding="utf-8").read().split()
    open("/opt/nogui-order/sent_ids.txt", "a", encoding="utf-8").write("".join(i + "\\n" for i in ids))
    print("발주 완료 기록:", len(ids), "건")''')
open(p,'w',encoding='utf-8').write(s)
PY
tail -6 send_orders.py
echo '0 7 * * 1-5 root /opt/nogui-order/run_orders.sh >> /opt/nogui-order/run.log 2>&1' > /etc/cron.d/nogui-order
echo "== 자동 실행(평일 07:00)"; cat /etc/cron.d/nogui-order
echo "== 수집 테스트(메일 없음)"
./venv/bin/python collect_orders.py && ./venv/bin/python split_suppliers.py
