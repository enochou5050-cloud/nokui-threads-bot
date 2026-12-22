# 64회차 수동 발주 원가는 원가표 품명이 똑같은 품목으로 + 12/22 손익 다시 계산 (2026-12-22 22:50)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp settle.py backup_20261212/settle.py.64
curl -fsSL "$R/settle.py?t=$(date +%s)" -o settle.py.new
./venv/bin/python -c "import ast;ast.parse(open('settle.py.new').read())"; mv settle.py.new settle.py
./venv/bin/python settle.py --date 20261222
./venv/bin/python -c "
import json
d=json.load(open('/opt/nogui-order/settle/정산손익_20261222.json'))
for l in d['lines']:
  if l['platform']=='수동': print('수동:', l['product'], '→', l['item'], l['q'], '개 원가', l['cost_unit'], '배송', l['ship_unit'])
print(json.dumps({k:{f:v.get(f) for f in ('settle','goods','ship','n_boxes','sup_total','diff','items','ship_unit','sale','profit','fee','box','purchase')} for k,v in d['suppliers'].items()},ensure_ascii=False))"
