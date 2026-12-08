# 7회차 전체 테스트 실행 (2026-12-09 02:09)
cd /opt/nogui-order
grep TEST_MODE .env | sed 's/=.*1$/=1 (테스트 모드)/'
./run_orders.sh
