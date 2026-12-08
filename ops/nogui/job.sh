# 1회차 서버 점검 (2026-12-09)
echo "== 시간"; date
echo "== OS"; . /etc/os-release; echo "$PRETTY_NAME"
echo "== /opt"; ls -la /opt
for d in /opt/nogui /opt/nokui; do [ -d "$d" ] && { echo "== $d"; ls -la "$d"; find "$d" -maxdepth 3 -type f \( -name '*.py' -o -name '*.sh' -o -name '*.txt' -o -name '*.xlsx' \) -not -path '*/venv/*' | head -80; }; done
echo "== .env 키 이름(값은 안 보임)"; for f in /opt/nogui/.env /opt/nokui/.env; do [ -f "$f" ] && { echo "$f"; cut -d= -f1 "$f"; }; done
echo "== 예약 실행"; ls /etc/cron.d; for f in /etc/cron.d/*; do echo "-- $f"; grep -v '^#' "$f"; done; crontab -l 2>/dev/null
echo "== systemd 서비스"; systemctl list-units --type=service --state=running | grep -i -E 'nog|nok|order' || true
echo "== 최근 로그"; find /opt/nogui /opt/nokui -name '*.log' -mmin -1440 2>/dev/null | while read -r l; do echo "-- $l"; tail -n 30 "$l"; done
echo "== 파이썬"; python3 --version
echo "== 디스크"; df -h / | tail -1
