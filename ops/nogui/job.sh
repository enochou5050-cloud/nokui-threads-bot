# 33회차 12/11 손익 재계산 (카톡 전달분 4건 포함) (2026-12-12 00:15)
cd /opt/nogui-order
echo "== shipped 20261211 건수"
grep -c '"date": *"20261211"' shipped.jsonl
grep '"date": *"20261211"' shipped.jsonl | python3 -c "
import sys,json
from collections import Counter
c=Counter()
for l in sys.stdin:
  r=json.loads(l); c[(r['sup'],r['key'][0])]+=1
print(dict(c))"
./venv/bin/python settle.py --date 20261211
echo "== json"
cat settle/정산손익_20261211.json | head -c 6000
