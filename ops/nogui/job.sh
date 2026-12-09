# 24회차 저녁 자동 실행(평일 21:30 송장 입력 → 정산·손익) 설치, 오늘은 수동 (2026-12-09)
set -e
cd /opt/nogui-order
cat > run_evening.sh <<'SH'
#!/usr/bin/env bash
# 거래처 송장 답장 → 쿠팡·네이버 송장 입력 → 출고 기준 정산·손익 → 대표 Gmail '[녹의숲 손익]'
cd /opt/nogui-order || exit 1
echo "===== $(date '+%F %T')"
if [ -f "skip_evening_$(date +%Y%m%d)" ]; then echo "오늘 저녁은 수동 처리"; exit 0; fi
./venv/bin/python tracking.py --apply
./venv/bin/python settle.py
SH
chmod +x run_evening.sh
touch skip_evening_20261209
echo '30 21 * * 1-5 root /opt/nogui-order/run_evening.sh >> /opt/nogui-order/evening.log 2>&1' > /etc/cron.d/nogui-evening
ls /etc/cron.d/; cat /etc/cron.d/nogui-evening /etc/cron.d/nogui-order
