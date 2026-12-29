# 69회차 한웅큼 12/28 추가 송장(전달 메일) 입력 + 손익 (2026-12-29 15:58)
set -e
cd /opt/nogui-order
sleep 20
./venv/bin/python tracking.py --apply | tail -30
echo "===== 12/29 기록분 손익"
./venv/bin/python settle.py --date 20261229
