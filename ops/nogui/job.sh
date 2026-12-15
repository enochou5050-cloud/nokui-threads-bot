# 51회차 결재용 품목표(거래처별 품목·수량·단가) 추가 + 12/15 품목표 뽑기 (2026-12-15 23:00)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp settle.py backup_20261212/settle.py.51
curl -fsSL "$R/settle.py?t=$(date +%s)" -o settle.py.new
./venv/bin/python -c "import ast;ast.parse(open('settle.py.new').read())"; mv settle.py.new settle.py
./venv/bin/python settle.py --date 20261215 --nomail --out /tmp/st51 > /dev/null
./venv/bin/python -c "
import json
d=json.load(open('/tmp/st51/정산손익_20261215.json'))
print(json.dumps({k:{f:v.get(f) for f in ('settle','goods','ship','n_boxes','sup_total','diff','items','ship_unit')} for k,v in d['suppliers'].items()},ensure_ascii=False))"
cp /tmp/st51/정산손익_20261215.json settle/정산손익_20261215.json
