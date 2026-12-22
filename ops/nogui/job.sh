# 62회차 한웅큼 늦게 온 송장 입력 + 12/22 손익 다시 계산 (2026-12-22 22:30)
set -e
cd /opt/nogui-order
./venv/bin/python tracking.py --apply | tail -20
echo "===== 12/22 손익"
./venv/bin/python settle.py --date 20261222
