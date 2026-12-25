# 66회차 봄담은꽃 12/24분 9건 12/28 새벽 발주에 다시 붙이기 예약 (2026-12-26 01:30)
set -e
cd /opt/nogui-order
B=$(ls 발주서_테스트_20261224_*_봄담은꽃.xlsx | head -1 | sed 's/_봄담은꽃\.xlsx$//')
echo "원래 발주서: $B"
[ -f resend.txt ] && { echo "기존 resend.txt 있음:"; cat resend.txt; }
printf "%s\t봄담은꽃\t천냥금\n%s\t봄담은꽃\t하트호야\n%s\t봄담은꽃\t사막의장미\n" "$B" "$B" "$B" > resend.txt
cat resend.txt
echo "===== 원래 줄 확인"
./venv/bin/python - <<PY
import json
o=json.load(open("$B"+"_봄담은꽃.rows.json",encoding="utf-8"))
n=0
for g in o:
  for x in g:
    n+=1; print("-", x.get("platform"), str(x.get("product"))[:28], x.get("qty"))
print("합계", n, "건")
PY
ls skip_* holidays.txt 2>/dev/null; grep -c 20261228 holidays.txt || echo "12/28 휴일 아님"
