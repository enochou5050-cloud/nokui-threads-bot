# 38회차 원진농원(한진) 추가 + 주문 수집 범위 7일(오래 남은 결제완료 주문도 발주) + 미리보기 (2026-12-12 23:00)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp tracking.py backup_20261212/tracking.py.38; cp collect_orders.py backup_20261212/collect_orders.py.38
curl -fsSL "$R/tracking.py?t=$(date +%s)" -o tracking.py.new
./venv/bin/python -c "import ast;ast.parse(open('tracking.py.new').read())"; mv tracking.py.new tracking.py
grep -n "원진농원" tracking.py
sed -i 's/frm = now - timedelta(hours=73) # 3일치(주말 포함)를 보고, 이미 발주한 주문은 아래에서 뺌/frm = now - timedelta(days=7) # 7일치를 보고(결제완료로 남은 주문까지), 이미 발주한 주문은 아래에서 뺌/' collect_orders.py
grep -n "frm = now" collect_orders.py
echo "===== 원가표 반영"
./venv/bin/python fetch_pricelist.py
echo "===== 월요일 발주 미리보기 (지금 결제완료 주문, 거래처에 안 보냄, 발주확인 안 누름)"
T=/tmp/ct; rm -rf /tmp/ct; mkdir -p $T
ln -s /opt/nogui-order/.env $T/.env; cp sent_ids.txt config.json $T/
sed "s#D = \"/opt/nogui-order\"#D = \"$T\"#" collect_orders.py > $T/collect.py
sed "s#D = \"/opt/nogui-order\"#D = \"$T\"#" split_suppliers.py > $T/split.py
./venv/bin/python $T/collect.py | grep -v "발주서 파일"
./venv/bin/python $T/split.py
./venv/bin/python -c "
import json,glob
for f in sorted(glob.glob('$T/*_*_*_*.rows.json')):
  s=f.rsplit('_',1)[-1].replace('.rows.json','')
  for r in json.load(open(f)):
    print(' ',s,'|',' + '.join(o['platform']+' '+o['product'][:30]+' '+str(o['qty'])+'개' for o in r))"
rm -rf /tmp/ct
