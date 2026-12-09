# 22회차 꽃다발 파일 제외 + 봄담은꽃 송장 실제 입력 (2026-12-09 15:28)
set -e
cd /opt/nogui-order
curl -fsSL "https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src/tracking.py?t=$(date +%s)" -o tracking.py
./venv/bin/python -c "import ast;ast.parse(open('tracking.py').read());print('문법 OK')"
./venv/bin/python tracking.py --apply
echo "== 입력 완료 기록"; wc -l < tracking_done.txt 2>/dev/null || echo 0
