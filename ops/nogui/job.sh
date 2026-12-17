# 56회차 원진 아스파라거스(쿠팡 이미 배송완료) 출고 기록만 남기기 + 12/17 손익 다시 계산 (2026-12-17 22:15)
set -e
cd /opt/nogui-order
./venv/bin/python tracking.py --record-done | tail -6
./venv/bin/python settle.py --date 20261217
