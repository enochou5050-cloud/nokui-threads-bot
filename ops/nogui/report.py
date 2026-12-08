"""작업 결과를 대표 Gmail로 보냄. 메일 계정은 서버 .env의 네이버 메일 값을 씀(값은 출력하지 않음)."""
import os, re, sys, smtplib, ssl
from email.message import EmailMessage

TO = "enochou5050@gmail.com"
env = {}
for f in ("/opt/nogui/.env", "/opt/nokui/.env", "/opt/nogui-agent/.env"):
    try:
        for line in open(f, encoding="utf-8"):
            line = line.strip()
            if "=" in line and not line.startswith("#"):
                k, v = line.split("=", 1)
                env.setdefault(k.strip(), v.strip().strip('"').strip("'"))
    except OSError:
        pass

def pick(pats):
    for k, v in env.items():
        if v and all(re.search(p, k, re.I) for p in pats):
            return v
    return None

user = env.get("NAVER_MAIL_ADDRESS") or pick(["MAIL", "ADDR|USER|ID"]) or pick(["SMTP", "USER|ID"])
pw = env.get("NAVER_MAIL_APP_PASSWORD") or pick(["MAIL", "PASS|APP"]) or pick(["SMTP", "PASS"])
title = sys.argv[1] if len(sys.argv) > 1 else "작업"
body = open(sys.argv[2], encoding="utf-8", errors="replace").read()[-60000:] if len(sys.argv) > 2 else ""
for v in env.values():  # 비밀값이 출력에 섞였으면 가림
    if v and len(v) >= 8:
        body = body.replace(v, "***")
if user and "@" not in user:
    user += "@naver.com"
if not (user and pw):
    open("/opt/nogui-agent/last_report.txt", "w").write(body)
    print("메일 계정을 못 찾아 결과를 last_report.txt에 저장")
    sys.exit(0)
msg = EmailMessage()
msg["Subject"] = f"[녹의숲 서버] {title}"
msg["From"] = user
msg["To"] = TO
msg.set_content(body or "(출력 없음)")
with smtplib.SMTP_SSL("smtp.naver.com", 465, context=ssl.create_default_context()) as s:
    s.login(user, pw)
    s.send_message(msg)
print("결과 메일 보냄")
