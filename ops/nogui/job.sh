# 53회차 12/17 송장 미입력 2건 원인 확인 (원진 쿠팡 거절, 봄담 주문 못 찾음) (2026-12-17 21:50)
cd /opt/nogui-order
echo "== 저녁 로그에서 쿠팡 응답"
grep -n "464027243002\|쿠팡 송장\|resultCode\|reason\|실패" evening.log | tail -15
cat > /tmp/c.py <<'PY'
import json, re, glob, openpyxl, hmac, hashlib, requests
from datetime import datetime, timezone
D="/opt/nogui-order"
env=dict(l.strip().split("=",1) for l in open(D+"/.env",encoding="utf-8") if "=" in l and not l.startswith("#"))
def digits(s): return re.sub(r"\D","",str(s or ""))
# 봄담은꽃·원진농원 최근 발주 (이름 첫 글자, 전화 끝4, 상품, 출고 여부)
shipped={json.loads(l)["key"] for l in open(D+"/shipped.jsonl",encoding="utf-8")}
for sup in ("봄담은꽃","원진농원"):
    for f in sorted(glob.glob(f"{D}/발주서_테스트_2026121[5-7]_*_{sup}.xlsx")):
        rows=list(openpyxl.load_workbook(f).active.iter_rows(min_row=2,values_only=True))
        rj=json.load(open(f[:-5]+".rows.json"))
        for r,os_ in zip(rows,rj):
            for o in os_:
                print(f.split("_테스트_")[1][:13], sup, "|", str(r[2])[:1]+"**", "| 끝4", digits(r[3])[-4:], "|", o["product"][:22], "|", o["key"][:6]+"…", o["ack"], "| 출고" if o["key"] in shipped else "| 미출고")
# 원진 아스파라거스 쿠팡 상태
vid=env["COUPANG_VENDOR_ID"]
for f in sorted(glob.glob(f"{D}/발주서_테스트_2026121[45]_*_원진농원.rows.json")):
    for row in json.load(open(f)):
        for o in row:
            if "아스파라거스" in o["product"]:
                b=o["ack"][1:]; path=f"/v2/providers/openapi/apis/api/v4/vendors/{vid}/ordersheets/{b}"
                d=datetime.now(timezone.utc).strftime("%y%m%dT%H%M%SZ")
                sig=hmac.new(env["COUPANG_SECRET_KEY"].encode(),(d+"GET"+path).encode(),hashlib.sha256).hexdigest()
                j=requests.get("https://api-gateway.coupang.com"+path,timeout=20,headers={"Authorization":f"CEA algorithm=HmacSHA256, access-key={env['COUPANG_ACCESS_KEY']}, signed-date={d}, signature={sig}","Content-Type":"application/json;charset=UTF-8"}).json()
                x=j.get("data") or {}; x=x[0] if isinstance(x,list) and x else x
                print("쿠팡 아스파라거스 박스", b, "상태:", x.get("status"), "| 송장:", x.get("invoiceNumber"), x.get("deliveryCompanyName"), "| 출고일:", x.get("inTrasitDateTime") or x.get("deliveredDate"))
PY
./venv/bin/python /tmp/c.py; rm -f /tmp/c.py
