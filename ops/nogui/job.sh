# 63회차 12/22 한웅큼 원가 459,500원 원인 확인 (줄별 상품·수량·단가) (2026-12-22 22:40)
cd /opt/nogui-order
./venv/bin/python - <<'PY'
import json
d=json.load(open('/opt/nogui-order/settle/정산손익_20261222.json'))
for l in d['lines']:
    if l['sup']=='한웅큼': print(l['platform'], '|', l['product'][:30], '| 원가표품목:', l['item'], '| 수량', l['q'], '| 매출', l['sale'], '| 원가단가', l['cost_unit'], '| 배송', l['ship_unit'])
print('경고:', d['warn'])
PY
echo "== 수동 발주 기록"; tail -5 manual_orders.jsonl 2>/dev/null | ./venv/bin/python -c "import sys,json;[print({k:v for k,v in json.loads(l).items() if k in ('sup','product','qty','price','date')}) for l in sys.stdin]"
echo "== 원가표 변경 기록"; grep -h "변경\|추가\|삭제" run.log | tail -15
