# 23회차 정산·손익 프로그램 설치 + 오늘 봄담은꽃 출고분으로 시험(메일 없음) (2026-12-09 18:40)
set -e
cd /opt/nogui-order
B=https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src; T=$(date +%s)
for f in pricelist.py tracking.py settle.py; do curl -fsSL "$B/$f?t=$T" -o $f.new && mv $f.new $f; done
./venv/bin/python -c "import ast;[ast.parse(open(f).read()) for f in ['pricelist.py','tracking.py','settle.py']];print('문법 OK')"
echo "== 원가표 다시 읽기(원가·배송비·박스비 포함)"; ./venv/bin/python fetch_pricelist.py
./venv/bin/python -c "import json;c=json.load(open('config.json'));i=[x for x in c['items'] if '천냥금' in x['name']][0];print(i['name'],i['cost'],i['ship'],i['box'])"
echo "== 오늘 입력한 송장 출고 기록 채우기"; ./venv/bin/python tracking.py --record-done
wc -l < shipped.jsonl
echo "== 정산·손익 계산(메일 없음)"; ./venv/bin/python settle.py --nomail
