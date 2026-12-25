# 65회차 한웅큼 12/24분 늦게 온 송장 입력 + 손익 (2026-12-26 01:20)
set -e
cd /opt/nogui-order
./venv/bin/python tracking.py --apply | tail -25
echo "===== 12/26 기록분 손익"
./venv/bin/python settle.py --date 20261226
