# 40회차 원진농원 메일(cjo3305) 송장 양식 확인 — 머리글만, 고객정보 출력 안 함 (2026-12-12 23:15)
cd /opt/nogui-order
cat > /tmp/wj.py <<'PY'
import imaplib, email, re, sys, io
sys.argv = ["tracking.py"]
from email.header import decode_header
import openpyxl
D="/opt/nogui-order"
env=dict(l.strip().split("=",1) for l in open(D+"/.env",encoding="utf-8") if "=" in l and not l.startswith("#"))
def dec(s): return "".join(b.decode(cs or "utf-8","replace") if isinstance(b,bytes) else b for b,cs in decode_header(s or ""))
# tracking.py의 엑셀 읽기·해석 함수만 가져오기
src=open(D+"/tracking.py",encoding="utf-8").read()
ns={}; exec(src[src.index("def load_xlsx"):src.index("# 3) 네이버 메일에서")], {**globals(), "re":re, "io":io, "openpyxl":openpyxl, "digits":lambda s: re.sub(r"\D","",str(s or "")), "nm":lambda s: re.sub(r"\s","",str(s or ""))}, ns)
M=imaplib.IMAP4_SSL("imap.naver.com",993); M.login(env["NAVER_MAIL_ID"],env["NAVER_MAIL_APP_PW"])
for box in ["INBOX"]:
    M.select(box, readonly=True)
    _,data=M.search(None,'(FROM "cjo3305@naver.com")')
    ids=data[0].split(); print(box,"원진농원 메일",len(ids),"통")
    for num in ids[-15:]:
        _,m=M.fetch(num,"(RFC822)"); msg=email.message_from_bytes(m[0][1])
        print("\n---",msg.get("Date"),"|",dec(msg.get("Subject"))[:60])
        for part in msg.walk():
            fn=dec(part.get_filename() or "")
            if not fn: continue
            print("  첨부:",fn)
            if not fn.lower().endswith((".xlsx",".xlsm",".xls")): continue
            try:
                wb=ns["load_xlsx"](part.get_payload(decode=True))
            except Exception as e:
                print("   읽기 실패:",type(e).__name__,str(e)[:80]); continue
            for ws in wb:
                rows=[[("" if c is None else str(c).strip()) for c in r] for r in ws.iter_rows(values_only=True)]
                print("   시트",ws.title,"행",len(rows))
                for i,r in enumerate(rows[:8]):
                    if any(k in " ".join(r) for k in ("운송장","송장","받는","수하인","품명","연락처","주소")):
                        print("    머리글행",i+1,":",[c for c in r if c][:25])
                        if i+1<len(rows): print("    다음행(숫자 없는 칸만):",[c for c in rows[i+1] if c and not re.search(r"\d",c)][:25])
                        print("    데이터행 수(대략):",sum(1 for x in rows[i+1:] if any(re.fullmatch(r"\d{10,14}",re.sub(r"\D","",c)) for c in x)))
                        break
                got=ns["parse_sheet"](ws)
                print("   → 지금 코드로 읽은 송장 줄:",len(got),"| 이름칸 있음" if got and got[0]["name"] else "", "| 전화칸 있음" if got and got[0]["phones"] else "", "| 품명 있음" if got and got[0]["product"] else "")
M.logout()
PY
./venv/bin/python /tmp/wj.py
rm -f /tmp/wj.py
