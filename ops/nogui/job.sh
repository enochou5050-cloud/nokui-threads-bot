# 52회차 공휴일 발주 쉬기 (2026-12-17 14:05)
set -e
cd /opt/nogui-order
cp run_orders.sh backup_20261212/run_orders.sh.52
cat > holidays.txt <<'H'
# 평일 공휴일 — 이 날은 새벽 02시 발주를 쉼 (한 줄에 YYYYMMDD, 우주항공청 2027 월력요항 기준)
20261225
20270101
20270208
20270209
20270301
20270503
20270505
20270513
20270719
20270816
20270914
20270915
20270916
20271004
20271011
20271227
H
grep -q holidays.txt run_orders.sh || sed -i 's#^if \[ -f "skip_\$(date +%Y%m%d)" \]; then echo "오늘은 건너뜀"; exit 0; fi#&\nif grep -qx "$(date +%Y%m%d)" holidays.txt 2>/dev/null; then echo "공휴일이라 발주 쉼"; exit 0; fi#' run_orders.sh
cat run_orders.sh
echo "== 오늘 날짜로 확인: $(date +%Y%m%d) → $(grep -qx "$(date +%Y%m%d)" holidays.txt && echo 공휴일 || echo 평일)"
echo "== 12/25로 시험: $(grep -qx 20261225 holidays.txt && echo 쉼 || echo 발주)"
