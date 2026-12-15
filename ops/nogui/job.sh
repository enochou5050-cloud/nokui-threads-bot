# 49회차 봄담은꽃 늦게 온 송장 입력 + 12/15 손익 다시 계산 (2026-12-15 22:35)
set -e
cd /opt/nogui-order
./venv/bin/python tracking.py --apply
echo "===== 12/15 손익"
./venv/bin/python settle.py --date 20261215
