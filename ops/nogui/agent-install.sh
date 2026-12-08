#!/usr/bin/env bash
# 녹의숲 주문서버 자동 업데이트 연결 (한 번만 실행)
set -e
A=/opt/nogui-agent
B=https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui
mkdir -p "$A"
curl -fsSL "$B/agent.sh" -o "$A/agent.sh"
curl -fsSL "$B/report.py" -o "$A/report.py"
chmod 700 "$A/agent.sh"
echo '*/5 * * * * root /opt/nogui-agent/agent.sh >> /opt/nogui-agent/agent.log 2>&1' > /etc/cron.d/nogui-agent
chmod 644 /etc/cron.d/nogui-agent
"$A/agent.sh" || true
echo ""
echo "✅ 자동 업데이트 연결 완료. 이제 창을 닫으셔도 돼요."
