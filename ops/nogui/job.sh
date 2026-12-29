# 72회차 개인거래 시트 지원 배포 + 출고기록 형식 확인 (2026-12-29 16:22)
set -e
cd /opt/nogui-order
cp pricelist.py backup_20261212/pricelist.py.$(date +%s)
curl -fsSL "https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src/pricelist.py?t=$(date +%s)" -o pricelist.py
./venv/bin/python -m py_compile pricelist.py && echo "pricelist 배포 OK"
echo "== shipped.jsonl 마지막 줄 키"; tail -1 shipped.jsonl | python3 -c "import json,sys; d=json.loads(sys.stdin.read()); print({k:(v if k not in ('name','phone','addr') else '...') for k,v in d.items()})"
echo "== manual_orders.jsonl 마지막 줄 키"; tail -1 manual_orders.jsonl | python3 -c "import json,sys; d=json.loads(sys.stdin.read()); print({k:(v if k not in ('name','phone','addr','zip') else '...') for k,v in d.items()})"
grep -n "shipped" settle.py | head -8
