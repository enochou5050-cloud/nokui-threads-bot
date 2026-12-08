# 17회차 송장 자동입력 프로그램 설치 + 매칭만 시험 (2026-12-09)
set -e
cd /opt/nogui-order
curl -fsSL "https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src/tracking.py?t=$(date +%s)" -o tracking.py
./venv/bin/python -c "import ast;ast.parse(open('tracking.py').read());print('문법 OK')"
echo "== 매칭만 시험(입력 안 함)"
./venv/bin/python tracking.py
