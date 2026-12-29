# 70회차 쿠팡 취소된 수국 1건 송장 입력 제외 (2026-12-29 16:08)
set -e
cd /opt/nogui-order
echo "== cancelled.txt 형식"; tail -3 cancelled.txt 2>/dev/null || echo "(없음)"
grep -q "^464111241016$" tracking_done.txt || echo 464111241016 >> tracking_done.txt
grep -q "768244570685455" cancelled.txt 2>/dev/null || echo 768244570685455 >> cancelled.txt
echo "== 추가 후"; tail -2 tracking_done.txt; tail -2 cancelled.txt
grep -rl "768244570685455" 발주서_테스트_202612*.ids 2>/dev/null | head -3
grep -h "768244570685455" 발주서_테스트_202612*.ids 2>/dev/null | head -3
