# 26회차 한웅큼 송장 입력 + 오늘 정산·손익 (2026-12-09 20:18)
cd /opt/nogui-order
./venv/bin/python tracking.py --apply
echo "== 정산·손익"
./venv/bin/python settle.py
