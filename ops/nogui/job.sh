# 34회차 토요일 작업 준비: 코드 확보 + 네이버/쿠팡 금액 항목 확인 (2026-12-12 10:50)
cd /opt/nogui-order
for f in collect_orders.py send_orders.py run_orders.sh run_evening.sh; do echo "===== FILE $f"; cat $f; done
echo "===== diff repo vs server (pricelist/split/settle/tracking/fetch)"
for f in pricelist.py split_suppliers.py settle.py tracking.py fetch_pricelist.py; do md5sum $f; done
echo "===== config keys"; ./venv/bin/python -c "import json;c=json.load(open('config.json'));print(list(c.keys()));print(c['items'][0])"
echo "===== shipped.jsonl keys sample (no PII)"; tail -3 shipped.jsonl | ./venv/bin/python -c "import sys,json;[print(sorted(json.loads(l).keys())) for l in sys.stdin]"
cat > /tmp/probe.py <<'PY'
import json,time,hmac,hashlib,base64,requests,bcrypt
from datetime import datetime,timezone
D="/opt/nogui-order"
env=dict(l.strip().split("=",1) for l in open(D+"/.env",encoding="utf-8") if "=" in l and not l.startswith("#"))
rows=[json.loads(l) for l in open(D+"/shipped.jsonl",encoding="utf-8")]
def num(d,pre=""):
    out={}
    for k,v in (d or {}).items():
        if isinstance(v,(int,float)) and not isinstance(v,bool): out[pre+k]=v
        elif isinstance(v,dict):
            if set(v)<= {"units","nanos","currencyCode"}: out[pre+k]=v.get("units")
            else: out.update(num(v,pre+k+"."))
        elif isinstance(v,str) and k.lower().endswith(("code","type","status","method","yn")): out[pre+k]=v
    return out
nv=[r["key"][1:] for r in rows if r["key"].startswith("N")][-4:]
ts=str(int((time.time()-3)*1000));cid=env["NAVER_COMMERCE_CLIENT_ID"]
h=bcrypt.hashpw((cid+"_"+ts).encode(),env["NAVER_COMMERCE_CLIENT_SECRET"].encode())
tok=requests.post("https://api.commerce.naver.com/external/v1/oauth2/token",data={"client_id":cid,"timestamp":ts,"client_secret_sign":base64.b64encode(h).decode(),"grant_type":"client_credentials","type":"SELF"},timeout=15).json()["access_token"]
j=requests.post("https://api.commerce.naver.com/external/v1/pay-order/seller/product-orders/query",headers={"Authorization":"Bearer "+tok},json={"productOrderIds":nv},timeout=20).json()
for x in j.get("data",[]):
    print("--- NAVER", x.get("productOrder",{}).get("productName","")[:30])
    print(json.dumps({"productOrder":num(x.get("productOrder")),"order":num(x.get("order")),"delivery":num(x.get("delivery"))},ensure_ascii=False))
vid=env["COUPANG_VENDOR_ID"]
for b in sorted({r["ack"][1:] for r in rows if r["key"].startswith("C")})[-2:]:
    path=f"/v2/providers/openapi/apis/api/v4/vendors/{vid}/ordersheets/{b}"
    d=datetime.now(timezone.utc).strftime("%y%m%dT%H%M%SZ")
    sig=hmac.new(env["COUPANG_SECRET_KEY"].encode(),(d+"GET"+path).encode(),hashlib.sha256).hexdigest()
    jj=requests.get("https://api-gateway.coupang.com"+path,timeout=20,headers={"Authorization":f"CEA algorithm=HmacSHA256, access-key={env['COUPANG_ACCESS_KEY']}, signed-date={d}, signature={sig}","Content-Type":"application/json;charset=UTF-8"}).json()
    data=jj.get("data") or {}
    if isinstance(data,list): data=data[0] if data else {}
    print("--- COUPANG box",b, json.dumps(num(data),ensure_ascii=False))
    for it in data.get("orderItems",[]): print("   item",it.get("vendorItemName","")[:30],json.dumps(num(it),ensure_ascii=False))
PY
./venv/bin/python /tmp/probe.py
