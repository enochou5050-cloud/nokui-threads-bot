# 15회차 자동 실행 시각 평일 02:00으로 변경 (2026-12-09)
echo '0 2 * * 1-5 root /opt/nogui-order/run_orders.sh >> /opt/nogui-order/run.log 2>&1' > /etc/cron.d/nogui-order
echo "== 자동 실행(월~금 02:00, 토·일 쉼)"; cat /etc/cron.d/nogui-order
