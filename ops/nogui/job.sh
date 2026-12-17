# 57회차 대표 지시: 봄담 송장 602119323441 → 12/17 주** 천냥금 주문에 입력 + 12/17 손익 (2026-12-17 22:20)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
cp tracking.py backup_20261212/tracking.py.57
curl -fsSL "$R/tracking.py?t=$(date +%s)" -o tracking.py.new
./venv/bin/python -c "import ast;ast.parse(open('tracking.py.new').read())"; mv tracking.py.new tracking.py
KEY=$(./venv/bin/python -c "
import json,openpyxl,glob
f=sorted(glob.glob('/opt/nogui-order/발주서_테스트_20261217_*_봄담은꽃.xlsx'))[-1]
rows=list(openpyxl.load_workbook(f).active.iter_rows(min_row=2,values_only=True)); rj=json.load(open(f[:-5]+'.rows.json'))
k=[o['key'] for r,os_ in zip(rows,rj) for o in os_ if str(r[2]).startswith('주') and '천냥금' in o['product']]
assert len(k)==1, k; print(k[0])")
printf '602119323441\t%s\n' "$KEY" >> manual_map.txt
echo "지정: 602119323441 → ${KEY:0:6}…"
./venv/bin/python tracking.py --apply | tail -12
echo "===== 12/17 손익"
./venv/bin/python settle.py --date 20261217
