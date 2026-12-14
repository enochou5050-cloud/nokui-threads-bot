# 45회차 이미 출고된 주문은 송장 후보에서 제외 + 보류된 송장 입력 + 12/14 손익 다시 계산 (2026-12-14 23:00)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp tracking.py backup_20261212/tracking.py.45
curl -fsSL "$R/tracking.py?t=$(date +%s)" -o tracking.py.new
./venv/bin/python -c "import ast;ast.parse(open('tracking.py.new').read())"; mv tracking.py.new tracking.py
echo "===== 송장 입력"
./venv/bin/python tracking.py --apply
echo "===== 12/14 손익 다시 계산"
./venv/bin/python settle.py --date 20261214
echo "===== 오늘 새벽 발주확인 기록"
grep -n "발주확인\|쿠팡 실패\|쿠팡 오류" run.log | tail -8
