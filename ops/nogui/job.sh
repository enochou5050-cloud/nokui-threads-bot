# 42회차 원진농원 송장 파일 칸 구조 확인 — 값은 숫자 자릿수 모양만 출력 (2026-12-12 23:30)
cd /opt/nogui-order
cat > /tmp/wj.py <<'PY'
import imaplib, email, re, io
from email.header import decode_header
import openpyxl
D="/opt/nogui-order"
env=dict(l.strip().split("=",1) for l in open(D+"/.env",encoding="utf-8") if "=" in l and not l.startswith("#"))
def dec(s): return "".join(b.decode(cs or "utf-8","replace") if isinstance(b,bytes) else b for b,cs in decode_header(s or ""))
def shape(v):
    s=str(v).strip()
    if not s: return ""
    d=re.sub(r"\D","",s)
    if d and len(d)>=6 and len(d)>=len(s)-3: return f"숫자{len(d)}자리({d[:2]}..)"
    if re.search(r"[가-힣]",s): return f"글자{len(s)}"
    return f"기타{len(s)}"
M=imaplib.IMAP4_SSL("imap.naver.com",993); M.login(env["NAVER_MAIL_ID"],env["NAVER_MAIL_APP_PW"]); M.select("INBOX",readonly=True)
_,data=M.search(None,'(FROM "cjo3305@naver.com")')
for num in data[0].split()[-3:]:
    _,m=M.fetch(num,"(RFC822)"); msg=email.message_from_bytes(m[0][1])
    print("\n---",msg.get("Date")[:16], "| 본문 일부:", re.sub(r"\d","#", (msg.get_payload(decode=True) or b"").decode("utf-8","replace")[:0]))
    for part in msg.walk():
        ct=part.get_content_type()
        if ct=="text/plain" and not part.get_filename():
            t=part.get_payload(decode=True).decode(part.get_content_charset() or "utf-8","replace")
            print("  본문(숫자는 #):", re.sub(r"\d","#",t.strip())[:200].replace("\n"," / "))
        fn=dec(part.get_filename() or "")
        if not fn.lower().endswith((".xlsx",".xlsm")): continue
        wb=openpyxl.load_workbook(io.BytesIO(part.get_payload(decode=True)),data_only=True)
        for ws in wb:
            rows=list(ws.iter_rows(values_only=True))
            print("  시트",ws.title,"행",len(rows),"열",ws.max_column)
            for j in range(ws.max_column):
                h=str(rows[0][j]).strip() if rows and j<len(rows[0]) and rows[0][j] is not None else "(빈 머리글)"
                vals=[shape(r[j]) for r in rows[1:] if j<len(r) and r[j] is not None]
                print(f"   열{j+1} {h}: {sorted(set(vals))[:4]}")
M.logout()
PY
./venv/bin/python /tmp/wj.py; rm -f /tmp/wj.py
