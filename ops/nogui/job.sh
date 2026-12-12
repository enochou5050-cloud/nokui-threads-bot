# 35회차 새 원가표(쿠팡·네이버 시트) + 묶음 발주 + 네이버 배송비 매출 반영 / 테스트 (2026-12-12 11:10)
set -e
cd /opt/nogui-order
B=backup_20261212; mkdir -p $B
cp pricelist.py fetch_pricelist.py split_suppliers.py tracking.py settle.py send_orders.py config.json $B/
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
for f in pricelist.py fetch_pricelist.py split_suppliers.py tracking.py settle.py patch_send_orders.py; do
  curl -fsSL "$R/$f?t=$(date +%s)" -o $f.new
  ./venv/bin/python -c "import ast,sys;ast.parse(open(sys.argv[1]).read())" $f.new
  mv $f.new $f
done
./venv/bin/python patch_send_orders.py
./venv/bin/python -c "import ast;ast.parse(open('send_orders.py').read());print('send_orders 문법 OK')"
echo "===== 1) 새 원가표 읽기"
./venv/bin/python fetch_pricelist.py
./venv/bin/python -c "
import json;from collections import Counter
c=json.load(open('config.json'))
print('source:',c['source']);print(Counter((i.get('platform'),i.get('fee')) for i in c['items']));print('거래처:',list(c['emails']))
print([ (i['name'],i['cost'],i['ship']) for i in c['items'] if i.get('platform')=='네이버'])"
echo "===== 2) 묶음 발주 테스트 (12/11 실제 주문 파일 사본, 거래처에 안 보냄)"
T=/tmp/splittest; rm -rf /tmp/splittest; mkdir -p $T
L=$(ls 발주서_테스트_*_*.xlsx | grep -E '_[0-9]{8}_[0-9]{4}\.xlsx$' | sort | tail -1); echo "원본: $L"
cp "$L" "${L%.xlsx}.ids" config.json $T/
sed "s#D = \"/opt/nogui-order\"#D = \"$T\"#" split_suppliers.py > $T/split.py
./venv/bin/python $T/split.py
./venv/bin/python -c "
import json,glob
for f in sorted(glob.glob('$T/*.rows.json')):
  rows=json.load(open(f)); print(f.split('_')[-1], len(rows),'줄')
  for r in rows:
    if len(r)>1: print('  묶음:', ' + '.join(o['product'][:20]+' '+str(o['qty'])+'개' for o in r))"
echo "===== 3) 손익 재계산 테스트 (메일·기존 파일 안 건드림)"
for d in 20261209 20261210 20261211; do
  ./venv/bin/python settle.py --date $d --nomail --out /tmp/settletest > /tmp/settletest_$d.txt
  ./venv/bin/python -c "
import json
o=json.load(open('settle/정산손익_$d.json'));n=json.load(open('/tmp/settletest/정산손익_$d.json'))
f=lambda t:'매출 %(sale)s 원가 %(goods)s 배송 %(ship)s 박스 %(box)s 정산 %(settle)s 수수료 %(fee)s 이익 %(profit)s'%{k:int(t[k]) for k in t if k!='margin'}
print('$d 전:',f(o['total']));print('$d 후:',f(n['total']))
for l in n['lines']:
  if l['platform']=='네이버': print('   네이버:',l['product'][:20],l['q'],'개 매출',l['sale'],'원가',l['cost_unit'],'품목',l['item'])
print('   경고:',n['warn'])"
done
echo "===== 4) 송장 매칭 (입력 안 함)"
./venv/bin/python tracking.py | head -20
