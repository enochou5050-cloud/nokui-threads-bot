# 61회차 ERP 수동 발주(전화 주문 등) → 새벽 발주에 같이 보내기 (2026-12-21 20:15)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
for f in split_suppliers.py tracking.py settle.py; do cp $f backup_20261212/$f.61; done
cp run_orders.sh backup_20261212/run_orders.sh.61
for f in manual_orders.py split_suppliers.py tracking.py settle.py; do
  curl -fsSL "$R/$f?t=$(date +%s)" -o $f.new
  ./venv/bin/python -c "import ast,sys;ast.parse(open(sys.argv[1]).read())" $f.new; mv $f.new $f
done
grep -q manual_orders.py run_orders.sh || sed -i 's#./venv/bin/python collect_orders.py \&\& ./venv/bin/python add_resend.py#./venv/bin/python collect_orders.py \&\& ./venv/bin/python manual_orders.py \&\& ./venv/bin/python add_resend.py#' run_orders.sh
grep -n "collect_orders" run_orders.sh
echo "== 수동 발주 메일 확인(붙이지 않고 읽기만)"
./venv/bin/python - <<'PY'
import re
s=open('/opt/nogui-order/manual_orders.py',encoding='utf-8').read()
s=s[:s.index('new = []')]+'print("읽은 수동 발주:", len(orders), "건 / 이미 처리:", len(done))'
exec(compile(s,'m','exec'))
PY
