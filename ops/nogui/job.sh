# 11회차 실전 발주 즉시 실행 (2026-12-09 02:30)
cd /opt/nogui-order
grep -q '^TEST_MODE=0$' .env && echo "실전 모드" || echo "테스트 모드"
./run_orders.sh
echo "== 발주 완료 기록 수"; wc -l < sent_ids.txt 2>/dev/null || echo 0
