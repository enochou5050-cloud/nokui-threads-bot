# 5회차 거래처 이메일·품목표·품절 처리·자동 실행 (2026-12-09)
set -e
D=/opt/nogui-order; cd $D
B=https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui
cp split_suppliers.py split_suppliers.py.bak5; cp send_orders.py send_orders.py.bak5
cat > split_suppliers.py <<'PY'
import openpyxl, glob, os, re
from openpyxl import Workbook

# 원가표_20261208 기준. 공백 무시하고 상품명에 들어있으면 그 거래처로 분류
SOLDOUT = ["남천", "꽃치자"]   # 원가표 '품절' -> 발주하지 않고 대표님께 알림
MAP = {
 "소현정식품": ["김치", "와사바나"],
 "한웅큼": ["와사비", "고추냉이", "상추", "쌈채소", "딸기", "참외", "수국"],
 "봄담은꽃": ["홍콩야자", "테이블야자", "몬스테라", "고사리", "천냥금", "아이비", "스킨답서스",
   "알로카시아", "커피나무", "핑크트리안", "사막의장미", "아데니움", "율마", "호프셀렘", "꽃기린",
   "호야", "페페", "산세베리아", "문샤인", "콩고", "로즈마리", "아스파라거스", "틸란드시아",
   "이오난사", "제라늄", "스파티필름", "피쉬본", "싱고니움", "나비란", "버킨", "3종세트"],
}
src = sorted(f for f in glob.glob("/opt/nogui-order/발주서_테스트_*.xlsx") if re.search(r"_\d{8}_\d{4}\.xlsx$", f))[-1]
ws = openpyxl.load_workbook(src).active
head = [c.value for c in ws[1]]
out = {}
for r in ws.iter_rows(min_row=2, values_only=True):
    name = re.sub(r"\s", "", str(r[0] or ""))
    sup = "미분류"
    if any(k in name for k in SOLDOUT):
        sup = "품절확인"
    else:
        for s, kws in MAP.items():
            if any(k in name for k in kws):
                sup = s; break
    out.setdefault(sup, []).append(r)
base = src[:-5]
for s, rs in out.items():
    wb = Workbook(); w = wb.active; w.append(head)
    for r in rs: w.append(list(r))
    p = f"{base}_{s}.xlsx"; wb.save(p)
    print(s, len(rs), "줄 ->", os.path.basename(p))
PY
cat > send_orders.py <<'PY'
import smtplib, glob, os, re
from email.message import EmailMessage

def load_env(path="/opt/nogui-order/.env"):
    env = {}
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            k, v = line.split("=", 1); env[k.strip()] = v.strip()
    return env

env = load_env()
test = env.get("TEST_MODE", "1") != "0"
me = env["NAVER_MAIL_ID"] + "@naver.com"
# 원가표_20261208 '거래처별 Email 정보'
SUP = {"봄담은꽃": "seo910411@gmail.com", "한웅큼": "enoch5050@naver.com", "소현정식품": "9987shj@naver.com"}
BOSS_ONLY = {"품절확인": "품절 상품 주문이 들어왔어요. 발주하지 않았으니 확인해 주세요.",
             "미분류": "거래처를 못 찾은 상품이 있어요. 원가표에 없는 상품인지 확인해 주세요."}

bases = sorted(f[:-5] for f in glob.glob("/opt/nogui-order/발주서_테스트_*.xlsx") if re.search(r"_\d{8}_\d{4}\.xlsx$", f))
latest = bases[-1]
def mail(s, to, subject, body, path):
    m = EmailMessage(); m["From"] = me; m["To"] = to; m["Subject"] = subject; m.set_content(body)
    m.add_attachment(open(path, "rb").read(), maintype="application",
        subtype="vnd.openxmlformats-officedocument.spreadsheetml.sheet", filename=os.path.basename(path))
    s.send_message(m)
with smtplib.SMTP_SSL("smtp.naver.com", 465) as s:
    s.login(me, env["NAVER_MAIL_APP_PW"])
    for sup, addr in SUP.items():
        p = f"{latest}_{sup}.xlsx"
        if not os.path.exists(p): continue
        to = me if test else addr
        mail(s, to, ("[테스트] " if test else "") + f"녹의숲 발주서 - {sup}",
             "녹의숲 발주서입니다. 첨부 확인 부탁드립니다." + (f"\n(실전 수신처: {addr})" if test else ""), p)
        print(sup, "->", "대표님 메일(테스트)" if test else addr, "발송")
    for k, msg in BOSS_ONLY.items():
        p = f"{latest}_{k}.xlsx"
        if os.path.exists(p):
            mail(s, me, f"[녹의숲 확인필요] {k}", msg, p); print(k, "-> 대표님께 알림")
PY
cat > run_orders.sh <<'SH'
#!/usr/bin/env bash
# 주문 수집 -> 거래처 분리 -> 발주 메일 (TEST_MODE=1이면 대표님 메일로만)
cd /opt/nogui-order || exit 1
echo "===== $(date '+%F %T')"
./venv/bin/python collect_orders.py && ./venv/bin/python split_suppliers.py && ./venv/bin/python send_orders.py
SH
chmod +x run_orders.sh
echo '10 9,13 * * * root /opt/nogui-order/run_orders.sh >> /opt/nogui-order/run.log 2>&1' > /etc/cron.d/nogui-order
echo "== 자동 실행"; cat /etc/cron.d/nogui-order; timedatectl | grep 'Time zone' || date
echo "== 분리 다시 실행(방금 발주서로, 메일 없음)"
./venv/bin/python split_suppliers.py
echo "== 확인 프로그램 업데이트(지연 줄이기)"
curl -fsSL "$B/agent.sh?t=$(date +%s)" -o /opt/nogui-agent/agent.sh.new && chmod +x /opt/nogui-agent/agent.sh.new && mv /opt/nogui-agent/agent.sh.new /opt/nogui-agent/agent.sh && echo ok
