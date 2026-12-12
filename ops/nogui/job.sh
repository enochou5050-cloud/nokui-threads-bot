# 43회차 원진농원 송장(받는분담당자 칸) 읽기 + 확인 — 이름·전화·주소 출력 안 함 (2026-12-12 23:40)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
curl -fsSL "$R/tracking.py?t=$(date +%s)" -o tracking.py.new
./venv/bin/python -c "import ast;ast.parse(open('tracking.py.new').read())"; mv tracking.py.new tracking.py
cat > /tmp/wj.py <<'PY'
import imaplib, email, re, sys, io
from email.header import decode_header
import openpyxl
D="/opt/nogui-order"
env=dict(l.strip().split("=",1) for l in open(D+"/.env",encoding="utf-8") if "=" in l and not l.startswith("#"))
def dec(s): return "".join(b.decode(cs or "utf-8","replace") if isinstance(b,bytes) else b for b,cs in decode_header(s or ""))
src=open(D+"/tracking.py",encoding="utf-8").read()
ns={}; exec(src[src.index("def load_xlsx"):src.index("# 3) 네이버 메일에서")], {**globals(), "re":re, "io":io, "openpyxl":openpyxl, "digits":lambda s: re.sub(r"\D","",str(s or "")), "nm":lambda s: re.sub(r"\s","",str(s or ""))}, ns)
M=imaplib.IMAP4_SSL("imap.naver.com",993); M.login(env["NAVER_MAIL_ID"],env["NAVER_MAIL_APP_PW"]); M.select("INBOX",readonly=True)
_,data=M.search(None,'(FROM "cjo3305@naver.com")')
for num in data[0].split()[-5:]:
    _,m=M.fetch(num,"(RFC822)"); msg=email.message_from_bytes(m[0][1])
    for part in msg.walk():
        fn=dec(part.get_filename() or "")
        if not fn.lower().endswith((".xlsx",".xlsm")): continue
        got=[r for ws in ns["load_xlsx"](part.get_payload(decode=True)) for r in ns["parse_sheet"](ws)]
        print(msg.get("Date")[:16], "| 읽은 송장", len(got), "줄 | 송장 자릿수·앞2:", sorted({(len(g["track"]), g["track"][:2]) for g in got}),
              "| 전화 있음", bool(got) and all(g["phones"] for g in got), "| 품명 있음", bool(got) and all(g["product"] for g in got))
M.logout()
PY
./venv/bin/python /tmp/wj.py; rm -f /tmp/wj.py
