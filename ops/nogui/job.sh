# 68회차 한웅큼 늦게 온 송장 입력 + 손익 (2026-12-29 01:28)
set -e
cd /opt/nogui-order
./venv/bin/python tracking.py --apply | tail -30
echo "===== 12/29 기록분 손익"
./venv/bin/python settle.py --date 20261229
