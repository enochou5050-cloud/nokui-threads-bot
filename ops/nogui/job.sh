# 31회차 카톡 송장 전달 메일 읽기 추가 + 봄담은꽃 12/11 매칭 확인(입력 안 함) (2026-12-11 23:15)
set -e
cd /opt/nogui-order
cp tracking.py tracking.py.bak31
curl -fsSL "https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src/tracking.py?t=$(date +%s)" -o tracking.py
./venv/bin/python -c "import ast;ast.parse(open('tracking.py').read());print('문법 OK')"
./venv/bin/python tracking.py
