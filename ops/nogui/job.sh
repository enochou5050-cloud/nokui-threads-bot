# 21회차 엑셀 읽기 보완 2 + 원인 확인 + 매칭(입력 안 함) (2026-12-09 15:30)
cd /opt/nogui-order
curl -fsSL "https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src/tracking.py?t=$(date +%s)" -o tracking.py
./venv/bin/python - <<'PY'
import imaplib, email, io, re, traceback, zipfile
from email.header import decode_header
src = open("tracking.py", encoding="utf-8").read()
ns = {}; exec("import io, re, openpyxl\n" + src[src.index("def load_xlsx"):src.index("# 2)")], ns)
env = dict(l.strip().split("=",1) for l in open(".env",encoding="utf-8") if "=" in l and not l.startswith("#"))
dec = lambda s: "".join(b.decode(c or "utf-8","replace") if isinstance(b,bytes) else b for b,c in decode_header(s or ""))
M = imaplib.IMAP4_SSL("imap.naver.com", 993); M.login(env["NAVER_MAIL_ID"], env["NAVER_MAIL_APP_PW"]); M.select("INBOX", readonly=True)
_, d = M.search(None, '(FROM "seo910411@gmail.com" SINCE 08-Dec-2026)')
for num in d[0].split():
    _, m = M.fetch(num, "(RFC822)"); msg = email.message_from_bytes(m[0][1])
    for part in msg.walk():
        fn = dec(part.get_filename() or "")
        if not fn: continue
        data = part.get_payload(decode=True)
        z = zipfile.ZipFile(io.BytesIO(data)); print("==", fn, [n for n in z.namelist() if n.startswith("xl/")][:12])
        sh = [n for n in z.namelist() if n.startswith("xl/worksheets/") and n.endswith(".xml")]
        if sh: print("   시트 XML 앞부분:", re.sub(rb"<v>[^<]*</v>|<t[^>]*>[^<]*</t>", b"", z.read(sh[0])[:600]).decode("utf-8","replace")[:500])
        try:
            wb = ns["load_xlsx"](data); ws = wb.worksheets[0]
            print("   읽기 성공:", ws.title, ws.max_row, "x", ws.max_column)
            for r in ws.iter_rows(max_row=2, values_only=True): print("   머리글:", [str(c)[:12] if c is not None else "" for c in r][:16])
        except Exception:
            print(traceback.format_exc()[-600:])
M.logout()
PY
echo "== 매칭(입력 안 함)"
./venv/bin/python tracking.py
