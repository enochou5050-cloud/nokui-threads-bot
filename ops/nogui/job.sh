# 2회차 서버 점검 (2026-12-09 01:40)
echo "== 메일 보고 1회차 결과 파일"; [ -f /opt/nogui-agent/last_report.txt ] && echo "(1회차는 메일 계정을 못 찾아 파일로만 저장됨)"
echo "== 시간"; date
echo "== OS"; . /etc/os-release; echo "$PRETTY_NAME"
echo "== /opt"; ls -la /opt
for d in /opt/nogui /opt/nokui /root; do [ -d "$d" ] && { echo "== $d"; ls -la "$d"; find "$d" -maxdepth 3 -type f \( -name '*.py' -o -name '*.sh' -o -name '*.env' -o -name '.env' -o -name '*.xlsx' -o -name '*.json' \) -not -path '*/venv/*' -not -path '*/.cache/*' | head -80; }; done
echo "== .env 키 이름(값은 안 보임)"; find /opt /root /home -maxdepth 4 \( -name '.env' -o -name '*.env' \) -not -path '*/venv/*' 2>/dev/null | while read -r f; do echo "$f"; cut -d= -f1 "$f"; done
echo "== smtp 쓰는 파일"; grep -rl --include='*.py' -i 'smtp' /opt /root 2>/dev/null | grep -v venv | head
echo "== 예약 실행"; ls /etc/cron.d; for f in /etc/cron.d/*; do echo "-- $f"; grep -v '^#' "$f"; done; crontab -l 2>/dev/null
echo "== 실행 중 프로세스"; ps aux | grep -i -E 'python|node' | grep -v grep | head
echo "== 최근 로그"; find /opt /root -name '*.log' -mmin -1440 -not -path '*/nogui-agent/*' 2>/dev/null | while read -r l; do echo "-- $l"; tail -n 30 "$l"; done
echo "== 디스크"; df -h / | tail -1
