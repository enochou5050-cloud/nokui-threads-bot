# 48회차 거래처 발주서를 상품명 오름차순으로 (2026-12-15 00:00)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp split_suppliers.py backup_20261212/split_suppliers.py.48
curl -fsSL "$R/split_suppliers.py?t=$(date +%s)" -o split_suppliers.py.new
./venv/bin/python -c "import ast;ast.parse(open('split_suppliers.py.new').read())"; mv split_suppliers.py.new split_suppliers.py
grep -n "오름차순" split_suppliers.py
