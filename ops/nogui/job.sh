# 14회차 오늘 건너뛰기 + 결과 요약 + 발주서 사본(드라이브용) (2026-12-09)
set -e
D=/opt/nogui-order; cd $D
cp run_orders.sh run_orders.sh.bak12; cp send_orders.py send_orders.py.bak12
cat > run_orders.sh <<'SH'
#!/usr/bin/env bash
# 주문 수집 -> 거래처 분리 -> 발주 메일 -> 발주확인 (TEST_MODE=1이면 대표님 메일로만)
cd /opt/nogui-order || exit 1
echo "===== $(date '+%F %T')"
if [ -f "skip_$(date +%Y%m%d)" ]; then echo "오늘은 건너뜀"; exit 0; fi
./venv/bin/python collect_orders.py && ./venv/bin/python split_suppliers.py && ./venv/bin/python send_orders.py
SH
chmod +x run_orders.sh
touch skip_20261209
python3 - <<'PY'
p='/opt/nogui-order/send_orders.py'; s=open(p,encoding='utf-8').read()
# 발주확인 응답을 성공/실패 건수로 요약
s=s.replace('''        print("쿠팡 발주확인:", len(cbox[i:i+50]), "건 ->", r.status_code, r.text[:300])''',
'''        try:
            rl = r.json().get("data", {}).get("responseList", [])
            ok = sum(1 for x in rl if x.get("succeed")); bad = [str(x.get("shipmentBoxId")) for x in rl if not x.get("succeed")]
        except Exception:
            ok, bad = 0, ["응답 해석 실패 " + str(r.status_code)]
        cok += ok; cbad += bad
        print("쿠팡 발주확인: 성공", ok, "/ 실패", len(bad), bad[:10])''')
s=s.replace('''    print("네이버 발주확인:", len(npo), "건 ->", r.status_code, r.text[:300])''',
'''    try:
        dj = r.json().get("data", {})
        nok = len(dj.get("successProductOrderInfos", [])); nbad = [str(x.get("productOrderId")) for x in dj.get("failProductOrderInfos", [])]
    except Exception:
        nok, nbad = 0, ["응답 해석 실패 " + str(r.status_code)]
    print("네이버 발주확인: 성공", nok, "/ 실패", len(nbad), nbad[:10])''')
s=s.replace('''if cbox:
    vid''','''cok, cbad, nok, nbad = 0, [], 0, []
if cbox:
    vid''')
s += '''
# 대표님께 오늘 결과 요약 메일
lines = [f"발주 메일: {done}줄 발송", f"쿠팡 발주확인: 성공 {cok} / 실패 {len(cbad)}", f"네이버 발주확인: 성공 {nok} / 실패 {len(nbad)}"]
if cbad or nbad: lines.append("실패 건은 판매처에서 직접 발주확인 해주세요: " + ", ".join(cbad + nbad))
m = EmailMessage(); m["From"] = me; m["To"] = me
m["Subject"] = f"[녹의숲 발주 완료] {stamp} " + ("확인필요" if (cbad or nbad) else "정상")
m.set_content("\\n".join(lines))
with smtplib.SMTP_SSL("smtp.naver.com", 465) as s2:
    s2.login(me, env["NAVER_MAIL_APP_PW"]); s2.send_message(m)
print("\\n".join(lines))
'''
open(p,'w',encoding='utf-8').write(s)
PY
./venv/bin/python -c "import ast;ast.parse(open('send_orders.py').read());print('문법 OK')"
grep -c '응답 해석 실패' send_orders.py
echo "== 건너뛰기 확인"; ./run_orders.sh
echo "== 다음 자동 실행: 12/10(목) 07:00"; cat /etc/cron.d/nogui-order

cp send_orders.py send_orders.py.bak13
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
