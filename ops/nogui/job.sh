# 6회차 한웅큼 담당자 메일 변경 (2026-12-09)
set -e
cd /opt/nogui-order
sed -i 's/"한웅큼": "enoch5050@naver.com"/"한웅큼": "cyc7027@naver.com"/' send_orders.py
grep -n 'SUP = ' send_orders.py
