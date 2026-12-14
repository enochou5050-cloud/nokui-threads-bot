# 47회차 원진농원 당귀·아스파라거스 내일(12/15) 발주에 다시 넣기 + 방아 배초향 취소 처리 (2026-12-14 23:45)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp settle.py backup_20261212/settle.py.47; cp send_orders.py backup_20261212/send_orders.py.47; cp run_orders.sh backup_20261212/run_orders.sh.47
for f in add_resend.py settle.py; do
  curl -fsSL "$R/$f?t=$(date +%s)" -o $f.new
  ./venv/bin/python -c "import ast,sys;ast.parse(open(sys.argv[1]).read())" $f.new; mv $f.new $f
done
# send_orders: 다시 보내는 주문은 발주확인 다시 안 누름
./venv/bin/python - <<'PY'
p="/opt/nogui-order/send_orders.py"; s=open(p,encoding="utf-8").read()
a='''            acks += [l.split("\\t")[1] for l in lines if "\\t" in l]; done += len(lines)'''
b='''            _noack = set(open(D + "/resend_noack.txt", encoding="utf-8").read().split()) if os.path.exists(D + "/resend_noack.txt") else set()
            acks += [l.split("\\t")[1] for l in lines if "\\t" in l and l.split("\\t")[1] not in _noack]; done += len(lines)'''
if "resend_noack" not in s:
    assert a in s, "패턴 없음"; s=s.replace(a,b); open(p,"w",encoding="utf-8").write(s); print("send_orders 패치 완료")
PY
./venv/bin/python -c "import ast;ast.parse(open('send_orders.py').read());print('send_orders 문법 OK')"
# run_orders: 주문 수집 뒤 다시 보낼 주문 붙이기
grep -q add_resend run_orders.sh || sed -i 's#./venv/bin/python collect_orders.py && ./venv/bin/python split_suppliers.py#./venv/bin/python collect_orders.py \&\& ./venv/bin/python add_resend.py \&\& ./venv/bin/python split_suppliers.py#' run_orders.sh
grep -n "collect_orders" run_orders.sh
# 다시 보낼 주문 / 취소 주문
printf '발주서_테스트_20261214_0200\t원진농원\t당귀\n발주서_테스트_20261214_0200\t원진농원\t아스파라거스\n' > resend.txt
./venv/bin/python - <<'PY'
import json
rows=json.load(open("/opt/nogui-order/발주서_테스트_20261214_0200_원진농원.rows.json"))
for r in rows:
    for o in r:
        print(" 12/14 원진농원:", o["product"][:30], o["qty"], o["key"][:4]+"…")
        if "방아" in o["product"]:
            open("/opt/nogui-order/cancelled.txt","a").write(o["key"]+"\n"); print("   → 취소 처리(미출고 알림 제외)")
PY
echo "== resend.txt"; cat resend.txt
