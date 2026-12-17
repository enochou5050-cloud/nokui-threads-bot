# 54회차 송장: 거래처 이름 오타면 전화번호로 매칭 + 쿠팡 거절 사유 표시 + 다시 입력 (2026-12-17 22:00)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp tracking.py backup_20261212/tracking.py.54
curl -fsSL "$R/tracking.py?t=$(date +%s)" -o tracking.py.new
./venv/bin/python -c "import ast;ast.parse(open('tracking.py.new').read())"; mv tracking.py.new tracking.py
./venv/bin/python tracking.py --apply
