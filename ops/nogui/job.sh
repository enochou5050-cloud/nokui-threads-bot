# 20회차 깨진 엑셀 읽기 보완 + 송장 매칭 확인(입력 안 함) (2026-12-09 15:20)
set -e
cd /opt/nogui-order
curl -fsSL "https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src/tracking.py?t=$(date +%s)" -o tracking.py
./venv/bin/python -c "import ast;ast.parse(open('tracking.py').read());print('문법 OK')"
./venv/bin/python tracking.py
