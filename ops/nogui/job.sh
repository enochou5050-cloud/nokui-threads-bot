# 59회차 같은 손님 여러 줄을 거래처가 상품별 박스로 나눈 경우 상품명으로 매칭 + 김** 송장 3건 입력 + 12/18 손익 (2026-12-18 23:00)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp tracking.py backup_20261212/tracking.py.59
curl -fsSL "$R/tracking.py?t=$(date +%s)" -o tracking.py.new
./venv/bin/python -c "import ast;ast.parse(open('tracking.py.new').read())"; mv tracking.py.new tracking.py
# 원진 12/16 아스파라거스: 쿠팡 이미 배송완료라 송장 입력 불가 → 매일 다시 시도하지 않게
grep -qx 464027243002 tracking_done.txt || echo 464027243002 >> tracking_done.txt
./venv/bin/python tracking.py --apply | tail -14
echo "===== 12/18 손익"
./venv/bin/python settle.py --date 20261218
