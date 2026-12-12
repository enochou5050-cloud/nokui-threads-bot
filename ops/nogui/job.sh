# 39회차 주문 수집 범위 7일로 (38회차에서 안 바뀐 부분 수정) (2026-12-12 23:10)
set -e
cd /opt/nogui-order
sed -i 's/frm = now - timedelta(hours=73)/frm = now - timedelta(days=7)/' collect_orders.py
./venv/bin/python -c "import ast;ast.parse(open('collect_orders.py').read());print('문법 OK')"
grep -n "frm = now" collect_orders.py
