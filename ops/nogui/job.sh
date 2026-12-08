# 10회차 실전 전환 + 쿠팡·네이버 발주확인 자동 처리 (2026-12-09)
set -e
D=/opt/nogui-order; cd $D
for f in collect_orders.py split_suppliers.py send_orders.py .env; do cp $f $f.bak10; done
python3 - <<'PY'
p='/opt/nogui-order/collect_orders.py'; s=open(p,encoding='utf-8').read()
a=s.count("f\"C{o.get('orderId')}-{it.get('vendorItemId')}\"])")
s=s.replace("f\"C{o.get('orderId')}-{it.get('vendorItemId')}\"])","f\"C{o.get('orderId')}-{it.get('vendorItemId')}\", f\"C{o.get('shipmentBoxId')}\"])")
b=s.count("f\"N{po.get('productOrderId')}\"])")
s=s.replace("f\"N{po.get('productOrderId')}\"])","f\"N{po.get('productOrderId')}\", f\"N{po.get('productOrderId')}\"])")
c=s.count("keys.append(o[8])")
s=s.replace("keys.append(o[8])",'keys.append(o[8] + "\\t" + o[9])')
assert a==1 and b==1 and c==1, (a,b,c)
open(p,'w',encoding='utf-8').write(s)
PY
cat > split_suppliers.py <<'PY'
import openpyxl, glob, os, re
from openpyxl import Workbook

# 원가표_20261208 기준. 공백 무시하고 상품명에 들어있으면 그 거래처로 분류
SOLDOUT = ["남천", "꽃치자"]   # 원가표 '품절' -> 발주하지 않고 대표님께 알림
MAP = {
 "소현정식품": ["김치", "와사바나"],
 "한웅큼": ["와사비", "고추냉이", "상추", "쌈채소", "딸기", "참외", "수국"],
 "봄담은꽃": ["홍콩야자", "테이블야자", "몬스테라", "고사리", "천냥금", "아이비", "스킨답서스",
   "알로카시아", "커피나무", "핑크트리안", "사막의장미", "아데니움", "율마", "호프셀렘", "꽃기린",
   "호야", "페페", "산세베리아", "문샤인", "콩고", "로즈마리", "아스파라거스", "틸란드시아",
   "이오난사", "제라늄", "스파티필름", "피쉬본", "싱고니움", "나비란", "버킨", "3종세트"],
}
src = sorted(f for f in glob.glob("/opt/nogui-order/발주서_테스트_*.xlsx") if re.search(r"_\d{8}_\d{4}\.xlsx$", f))[-1]
base = src[:-5]
ws = openpyxl.load_workbook(src).active
head = [c.value for c in ws[1]]
ids = open(base + ".ids", encoding="utf-8").read().splitlines() if os.path.exists(base + ".ids") else []
out = {}
for n, r in enumerate(ws.iter_rows(min_row=2, values_only=True)):
    name = re.sub(r"\s", "", str(r[0] or ""))
    sup = "미분류"
    if any(k in name for k in SOLDOUT):
        sup = "품절확인"
    else:
        for s, kws in MAP.items():
            if any(k in name for k in kws):
                sup = s; break
    out.setdefault(sup, []).append((r, ids[n] if n < len(ids) else ""))
for s, rs in out.items():
    wb = Workbook(); w = wb.active; w.append(head)
    for r, _ in rs: w.append(list(r))
    p = f"{base}_{s}.xlsx"; wb.save(p)
    open(f"{base}_{s}.ids", "w", encoding="utf-8").write("\n".join(i for _, i in rs))
    print(s, len(rs), "줄 ->", os.path.basename(p))
PY
cat > send_orders.py <<'PY'
import smtplib, glob, os, re, time, hmac, hashlib, base64, requests, bcrypt
from datetime import datetime, timezone
from email.message import EmailMessage

D = "/opt/nogui-order"
def load_env(path=D + "/.env"):
    env = {}
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            k, v = line.split("=", 1); env[k.strip()] = v.strip()
    return env

env = load_env()
test = env.get("TEST_MODE", "1") != "0"
me = env["NAVER_MAIL_ID"] + "@naver.com"
# 원가표 '거래처별 Email 정보' (한웅큼은 담당자 메일)
SUP = {"봄담은꽃": "seo910411@gmail.com", "한웅큼": "cyc7027@naver.com", "소현정식품": "9987shj@naver.com"}
BOSS_ONLY = {"품절확인": "품절 상품 주문이 들어왔어요. 발주하지 않았고 발주확인도 누르지 않았어요. 확인해 주세요.",
             "미분류": "거래처를 못 찾은 상품이 있어요. 발주하지 않았어요. 원가표에 없는 상품인지 확인해 주세요."}

bases = sorted(f[:-5] for f in glob.glob(D + "/발주서_테스트_*.xlsx") if re.search(r"_\d{8}_\d{4}\.xlsx$", f))
latest = bases[-1]
stamp = latest.rsplit("_", 2)[-2]
def mail(s, to, subject, body, path, fname):
    m = EmailMessage(); m["From"] = me; m["To"] = to; m["Subject"] = subject; m.set_content(body)
    m.add_attachment(open(path, "rb").read(), maintype="application",
        subtype="vnd.openxmlformats-officedocument.spreadsheetml.sheet", filename=fname)
    s.send_message(m)

acks, done = [], 0
with smtplib.SMTP_SSL("smtp.naver.com", 465) as s:
    s.login(me, env["NAVER_MAIL_APP_PW"])
    for sup, addr in SUP.items():
        p = f"{latest}_{sup}.xlsx"
        if not os.path.exists(p): continue
        to = me if test else addr
        mail(s, to, ("[테스트] " if test else "") + f"녹의숲 발주서 - {sup} ({stamp})",
             "안녕하세요, 녹의숲입니다.\n오늘 발주서 보내드립니다. 첨부 확인 부탁드립니다.\n감사합니다." + (f"\n\n(테스트 - 실전 수신처: {addr})" if test else ""),
             p, f"녹의숲_발주서_{sup}_{stamp}.xlsx")
        print(sup, "->", "대표님 메일(테스트)" if test else addr, "발송")
        if not test and os.path.exists(f"{latest}_{sup}.ids"):
            lines = [l for l in open(f"{latest}_{sup}.ids", encoding="utf-8").read().splitlines() if l.strip()]
            open(D + "/sent_ids.txt", "a", encoding="utf-8").write("".join(l.split("\t")[0] + "\n" for l in lines))
            acks += [l.split("\t")[1] for l in lines if "\t" in l]; done += len(lines)
    for k, msg in BOSS_ONLY.items():
        p = f"{latest}_{k}.xlsx"
        if os.path.exists(p):
            mail(s, me, f"[녹의숲 확인필요] {k}", msg, p, f"녹의숲_{k}_{stamp}.xlsx"); print(k, "-> 대표님께 알림")
if test:
    print("테스트 모드: 발주 완료 기록·발주확인 안 함"); raise SystemExit
print("발주 완료 기록:", done, "건")

# 거래처로 보낸 주문만 판매처에서 '발주확인' 처리
cbox = sorted({int(a[1:]) for a in acks if a.startswith("C") and a[1:].isdigit()})
npo = sorted({a[1:] for a in acks if a.startswith("N")})
if cbox:
    vid = env["COUPANG_VENDOR_ID"]
    path = f"/v2/providers/openapi/apis/api/v4/vendors/{vid}/ordersheets/acknowledgement"
    for i in range(0, len(cbox), 50):
        d = datetime.now(timezone.utc).strftime("%y%m%dT%H%M%SZ")
        sig = hmac.new(env["COUPANG_SECRET_KEY"].encode(), (d + "PUT" + path).encode(), hashlib.sha256).hexdigest()
        auth = f"CEA algorithm=HmacSHA256, access-key={env['COUPANG_ACCESS_KEY']}, signed-date={d}, signature={sig}"
        r = requests.put("https://api-gateway.coupang.com" + path, json={"vendorId": vid, "shipmentBoxIds": cbox[i:i+50]},
            headers={"Authorization": auth, "Content-Type": "application/json;charset=UTF-8"}, timeout=20)
        print("쿠팡 발주확인:", len(cbox[i:i+50]), "건 ->", r.status_code, r.text[:300])
if npo:
    ts = str(int((time.time() - 3) * 1000)); cid = env["NAVER_COMMERCE_CLIENT_ID"]
    hashed = bcrypt.hashpw((cid + "_" + ts).encode(), env["NAVER_COMMERCE_CLIENT_SECRET"].encode())
    tok = requests.post("https://api.commerce.naver.com/external/v1/oauth2/token",
        data={"client_id": cid, "timestamp": ts, "client_secret_sign": base64.b64encode(hashed).decode(),
              "grant_type": "client_credentials", "type": "SELF"}, timeout=15).json()["access_token"]
    r = requests.post("https://api.commerce.naver.com/external/v1/pay-order/seller/product-orders/confirm",
        headers={"Authorization": "Bearer " + tok}, json={"productOrderIds": npo}, timeout=20)
    print("네이버 발주확인:", len(npo), "건 ->", r.status_code, r.text[:300])
PY
sed -i 's/^TEST_MODE=.*/TEST_MODE=0/' .env
echo "== 모드"; grep -c '^TEST_MODE=0$' .env >/dev/null && echo "실전 모드(TEST_MODE=0)"
echo "== 자동 실행"; cat /etc/cron.d/nogui-order
echo "== 점검(메일·발주확인 없이 수집·분리만)"
./venv/bin/python collect_orders.py && ./venv/bin/python split_suppliers.py
ls 발주서_테스트_*_봄담은꽃.ids | tail -1 | xargs head -2 | cut -c1-40
./venv/bin/python -c "import ast;[ast.parse(open(f).read()) for f in ['collect_orders.py','split_suppliers.py','send_orders.py']];print('문법 OK')"
