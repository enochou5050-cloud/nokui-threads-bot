# 58회차 12/18 봄담 김** 송장 3건 '후보 2건' 원인 확인 (이름 첫 글자·전화 끝4만) (2026-12-18 22:50)
cd /opt/nogui-order
cat > /tmp/c.py <<'PY'
import json, re, glob, openpyxl, imaplib, email, io
D="/opt/nogui-order"
env=dict(l.strip().split("=",1) for l in open(D+"/.env",encoding="utf-8") if "=" in l and not l.startswith("#"))
dg=lambda s: re.sub(r"\D","",str(s or ""))
shipped={json.loads(l)["key"] for l in open(D+"/shipped.jsonl",encoding="utf-8")}
for f in sorted(glob.glob(f"{D}/발주서_테스트_2026121[5-8]_*_봄담은꽃.xlsx")):
    rows=list(openpyxl.load_workbook(f).active.iter_rows(min_row=2,values_only=True)); rj=json.load(open(f[:-5]+".rows.json"))
    for n,(r,os_) in enumerate(zip(rows,rj)):
        if str(r[2]).startswith("김"):
            print("우리 발주", f.split("_테스트_")[1][:13], "줄", n, "|", "이름길이", len(str(r[2])), "| 전화", dg(r[3])[:3]+"…"+dg(r[3])[-4:], "|", [(o["product"][:18], o["qty"], "출고" if o["key"] in shipped else "미출고") for o in os_])
src=open(D+"/tracking.py",encoding="utf-8").read(); ns={}
exec(src[src.index("def load_xlsx"):src.index("# 3) 네이버 메일에서")], {**globals(),"re":re,"io":io,"openpyxl":openpyxl,"digits":dg,"nm":lambda s: re.sub(r"\s","",str(s or ""))}, ns)
M=imaplib.IMAP4_SSL("imap.naver.com",993); M.login(env["NAVER_MAIL_ID"],env["NAVER_MAIL_APP_PW"]); M.select("INBOX",readonly=True)
_,data=M.search(None,'(FROM "seo910411@gmail.com" SINCE 18-Dec-2026)')
for num in data[0].split():
    _,m=M.fetch(num,"(RFC822)"); msg=email.message_from_bytes(m[0][1])
    for part in msg.walk():
        if not part.get_filename(): continue
        try: wb=ns["load_xlsx"](part.get_payload(decode=True))
        except Exception: continue
        for ws in wb:
            for t in ns["parse_sheet"](ws):
                if t["name"].startswith("김"): print("거래처 송장", t["track"], "| 이름길이", len(t["name"]), "| 전화앞", t["phones"], "|", str(t["product"])[:25], "| 금액", t.get("amount"))
PY
./venv/bin/python /tmp/c.py; rm -f /tmp/c.py
