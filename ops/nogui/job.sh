# 46회차 수량 2개 이상 주문을 거래처가 나눠 보낸 '추가 박스' 반영 + 12/14 다시 계산 (2026-12-14 23:35)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp tracking.py backup_20261212/tracking.py.46; cp settle.py backup_20261212/settle.py.46
for f in tracking.py settle.py; do
  curl -fsSL "$R/$f?t=$(date +%s)" -o $f.new
  ./venv/bin/python -c "import ast,sys;ast.parse(open(sys.argv[1]).read())" $f.new; mv $f.new $f
done
echo "===== 송장 (추가 박스 기록)"
./venv/bin/python tracking.py --apply | tail -12
echo "===== 12/14 손익"
./venv/bin/python settle.py --date 20261214
