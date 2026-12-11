# 28회차 봄담은꽃 12/10 송장 확인(입력 안 함) (2026-12-11 10:17)
cd /opt/nogui-order
./venv/bin/python - <<'PY'
import imaplib, email, re
from email.header import decode_header
env = dict(l.strip().split("=",1) for l in open(".env",encoding="utf-8") if "=" in l and not l.startswith("#"))
dec = lambda s: "".join(b.decode(c or "utf-8","replace") if isinstance(b,bytes) else b for b,c in decode_header(s or ""))
M = imaplib.IMAP4_SSL("imap.naver.com", 993); M.login(env["NAVER_MAIL_ID"], env["NAVER_MAIL_APP_PW"]); M.select("INBOX", readonly=True)
_, d = M.search(None, '(FROM "seo910411@gmail.com" SINCE 09-Dec-2026)')
for num in d[0].split():
    _, h = M.fetch(num, "(BODY.PEEK[HEADER.FIELDS (SUBJECT DATE)])"); m = email.message_from_bytes(h[0][1])
    _, b = M.fetch(num, "(BODYSTRUCTURE)")
    print("메일:", m.get("Date"), "|", dec(m.get("Subject")), "|", re.findall(r'"name" "([^"]+)"', b[0].decode("utf-8","replace"))[:4])
M.logout()
PY
echo "== 매칭(입력 안 함)"
./venv/bin/python tracking.py
