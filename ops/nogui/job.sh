# 55회차 원진 아스파라거스 쿠팡 상태 확인·발주확인 후 송장 재입력 + 봄담 602119323441 확인 (2026-12-17 22:05)
cd /opt/nogui-order
cat > /tmp/c.py <<'PY'
import json, re, glob, hmac, hashlib, requests, imaplib, email, io
from datetime import datetime, timezone, timedelta
from email.header import decode_header
D="/opt/nogui-order"
env=dict(l.strip().split("=",1) for l in open(D+"/.env",encoding="utf-8") if "=" in l and not l.startswith("#"))
vid=env["COUPANG_VENDOR_ID"]
def call(method, path, query="", body=None):
    d=datetime.now(timezone.utc).strftime("%y%m%dT%H%M%SZ")
    sig=hmac.new(env["COUPANG_SECRET_KEY"].encode(),(d+method+path+query).encode(),hashlib.sha256).hexdigest()
    h={"Authorization":f"CEA algorithm=HmacSHA256, access-key={env['COUPANG_ACCESS_KEY']}, signed-date={d}, signature={sig}","Content-Type":"application/json;charset=UTF-8"}
    url="https://api-gateway.coupang.com"+path+("?"+query if query else "")
    return requests.request(method,url,headers=h,json=body,timeout=20)
box=765078164766723
# 상태별 목록에서 이 박스 찾기
now=datetime.now(timezone(timedelta(hours=9)))
for st in ("ACCEPT","INSTRUCT","DEPARTURE","DELIVERING","FINAL_DELIVERY","NONE_TRACKING"):
    q=f"createdAtFrom={(now-timedelta(days=10)).strftime('%Y-%m-%d')}&createdAtTo={now.strftime('%Y-%m-%d')}&status={st}&maxPerPage=50"
    r=call("GET",f"/v2/providers/openapi/apis/api/v4/vendors/{vid}/ordersheets",q)
    hit=[o for o in r.json().get("data",[]) if o.get("shipmentBoxId")==box]
    if hit: print("쿠팡 상태:",st,"| 주문일",hit[0].get("orderedAt"),"| 취소요청?",[i.get("cancelCount") for i in hit[0].get("orderItems",[])]); found=st; break
else: found=None; print("쿠팡 상태: 목록에서 못 찾음(취소·반품 가능성)")
if found=="ACCEPT":
    r=call("PUT",f"/v2/providers/openapi/apis/api/v4/vendors/{vid}/ordersheets/acknowledgement",body={"vendorId":vid,"shipmentBoxIds":[box]})
    print("발주확인:",r.status_code,r.text[:200])
# 봄담 602119323441 줄 정보(마스킹)
M=imaplib.IMAP4_SSL("imap.naver.com",993); M.login(env["NAVER_MAIL_ID"],env["NAVER_MAIL_APP_PW"]); M.select("INBOX",readonly=True)
src=open(D+"/tracking.py",encoding="utf-8").read(); ns={}
exec(src[src.index("def load_xlsx"):src.index("# 3) 네이버 메일에서")], {**globals(),"re":re,"io":io,"openpyxl":__import__("openpyxl"),"digits":lambda s: re.sub(r"\D","",str(s or "")),"nm":lambda s: re.sub(r"\s","",str(s or ""))}, ns)
_,data=M.search(None,'(FROM "seo910411@gmail.com" SINCE 15-Dec-2026)')
for num in data[0].split():
    _,m=M.fetch(num,"(RFC822)"); msg=email.message_from_bytes(m[0][1])
    for part in msg.walk():
        fn=part.get_filename()
        if not fn: continue
        try: wb=ns["load_xlsx"](part.get_payload(decode=True))
        except Exception: continue
        for ws in wb:
            for t in ns["parse_sheet"](ws):
                if t["track"] in ("602119323441",) or t["name"][:1] in ("조","주"):
                    print("봄담 파일:", msg.get("Date")[:16], t["track"], t["name"][:1]+"**", "전화", [p[-4:] for p in t["phones"]], "|", str(t["product"])[:20], "| 금액", t.get("amount"))
for l in open(D+"/shipped.jsonl",encoding="utf-8"):
    r=json.loads(l)
    if r["sup"]=="봄담은꽃" and r["date"]>="20261216": print("출고기록:", r["date"], r["track"], r["product"][:20], "수량", r["qty"])
PY
./venv/bin/python /tmp/c.py; rm -f /tmp/c.py
echo "===== 송장 다시 입력"
./venv/bin/python tracking.py --apply | tail -12
