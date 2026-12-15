# 50회차 원가표(와사비나 모종 5개 추가) 반영 + 12/15 손익 다시 계산 (2026-12-15 22:50)
set -e
cd /opt/nogui-order
sleep 30
./venv/bin/python fetch_pricelist.py
echo "===== 12/15 손익"
./venv/bin/python settle.py --date 20261215
