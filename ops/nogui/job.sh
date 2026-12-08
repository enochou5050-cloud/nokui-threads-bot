# 13회차 발주서 사본을 대표 Gmail로 (드라이브 저장용) (2026-12-09)
set -e
D=/opt/nogui-order; cd $D
cp send_orders.py send_orders.py.bak13
python3 - <<'PY'
p='/opt/nogui-order/send_orders.py'; s=open(p,encoding='utf-8').read()
old='''m = EmailMessage(); m["From"] = me; m["To"] = me
m["Subject"] = f"[녹의숲 발주 완료] {stamp} " + ("확인필요" if (cbad or nbad) else "정상")
m.set_content("\\n".join(lines))'''
new='''m = EmailMessage(); m["From"] = me; m["To"] = "enochou5050@gmail.com"
m["Subject"] = f"[녹의숲 발주 완료] {stamp} " + ("확인필요" if (cbad or nbad) else "정상")
m.set_content("\\n".join(lines) + "\\n\\n첨부: 거래처별 발주서 (구글 드라이브에 자동 저장됨)")
for sup in SUP:   # 거래처별 발주서 사본 첨부 -> 드라이브 저장용
    p = f"{latest}_{sup}.xlsx"
    if os.path.exists(p):
        m.add_attachment(open(p, "rb").read(), maintype="application",
            subtype="vnd.openxmlformats-officedocument.spreadsheetml.sheet", filename=f"녹의숲_발주서_{sup}_{stamp}.xlsx")'''
assert s.count(old)==1
s=s.replace(old,new); open(p,'w',encoding='utf-8').write(s)
PY
./venv/bin/python -c "import ast;ast.parse(open('send_orders.py').read());print('문법 OK')"
# 오늘 02:34 발송분 사본 보내기
./venv/bin/python - <<'PY'
import smtplib, os
from email.message import EmailMessage
env = dict(l.strip().split("=",1) for l in open("/opt/nogui-order/.env", encoding="utf-8") if "=" in l and not l.startswith("#"))
me = env["NAVER_MAIL_ID"] + "@naver.com"
m = EmailMessage(); m["From"] = me; m["To"] = "enochou5050@gmail.com"
m["Subject"] = "[녹의숲 발주 완료] 20261209 정상"
m.set_content("발주 메일: 16줄 발송 (02:34)\n쿠팡 발주확인: 12건 / 네이버 발주확인: 4건\n\n첨부: 거래처별 발주서")
for sup in ["봄담은꽃", "한웅큼", "소현정식품"]:
    p = f"/opt/nogui-order/발주서_테스트_20261209_0234_{sup}.xlsx"
    if os.path.exists(p):
        m.add_attachment(open(p, "rb").read(), maintype="application",
            subtype="vnd.openxmlformats-officedocument.spreadsheetml.sheet", filename=f"녹의숲_발주서_{sup}_20261209.xlsx")
        print("첨부:", sup)
with smtplib.SMTP_SSL("smtp.naver.com", 465) as s:
    s.login(me, env["NAVER_MAIL_APP_PW"]); s.send_message(m)
print("오늘 발주서 사본 발송")
PY
