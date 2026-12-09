# 19회차 봄담은꽃 송장 파일 구조 확인(개인정보 가림) (2026-12-09 15:11)
cd /opt/nogui-order
./venv/bin/python - <<'PY'
import imaplib, email, io, json, re, traceback, datetime
from email.header import decode_header
import openpyxl
env = dict(l.strip().split("=",1) for l in open(".env",encoding="utf-8") if "=" in l and not l.startswith("#"))
dec = lambda s: "".join(b.decode(c or "utf-8","replace") if isinstance(b,bytes) else b for b,c in decode_header(s or ""))
def mask(v):
    s = "" if v is None else str(v)
    if re.search(r"\d{2,4}-?\d{3,4}-?\d{4}", s) and not re.match(r"^60\d\d-", s): return "[전화]"
    if re.search(r"(시|군|구|동|읍|면|로|길)\s*\d", s) and len(s) > 8: return "[주소]"
    if re.fullmatch(r"[가-힣]{2,4}", s): return s[0] + "**"
    return s[:40]
M = imaplib.IMAP4_SSL("imap.naver.com", 993); M.login(env["NAVER_MAIL_ID"], env["NAVER_MAIL_APP_PW"]); M.select("INBOX", readonly=True)
_, d = M.search(None, '(FROM "seo910411@gmail.com" SINCE 08-Dec-2026)')
for num in d[0].split():
    _, m = M.fetch(num, "(RFC822)"); msg = email.message_from_bytes(m[0][1])
    print("=== 메일:", dec(msg.get("Subject")), msg.get("Date"))
    for part in msg.walk():
        if part.get_content_type() == "text/plain":
            print("본문:", mask((part.get_payload(decode=True) or b"").decode("utf-8","replace")[:200]))
        fn = dec(part.get_filename() or "")
        if not fn: continue
        print("-- 첨부:", fn, part.get_content_type())
        data = part.get_payload(decode=True)
        try:
            wb = openpyxl.load_workbook(io.BytesIO(data), data_only=True)
            for ws in wb:
                print("   시트:", ws.title, ws.max_row, "x", ws.max_column)
                for i, r in enumerate(ws.iter_rows(max_row=4, values_only=True)):
                    print("   ", i+1, [mask(c) for c in r][:16])
        except Exception:
            print(traceback.format_exc()[-800:])
M.logout()
PY
