#!/usr/bin/env bash
# 1분마다: 새 작업(job.sh)이 올라왔으면 한 번 실행하고 결과를 대표 Gmail로 보냄
A=/opt/nogui-agent
B=https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui
T=$(date +%s)
cd "$A" || exit 0
curl -fsSL -H 'Cache-Control: no-cache' "$B/job.sh?t=$T" -o job.new || exit 0
[ -s job.new ] || exit 0
if [ -f job.done ] && cmp -s job.new job.done; then exit 0; fi
cp job.new job.done
curl -fsSL "$B/report.py?t=$T" -o report.py.new && mv report.py.new report.py
TITLE=$(head -1 job.new | sed 's/^# *//')
timeout 1500 bash job.new > job.out 2>&1
echo "(종료 코드 $?)" >> job.out
python3 report.py "$TITLE" job.out
