# 37회차 재테스트(36회차 테스트 파일 오류 수정) (2026-12-12 11:35)
set -e
cd /opt/nogui-order
R="https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src"
for f in pricelist.py settle.py; do
  curl -fsSL "$R/$f?t=$(date +%s)" -o $f.new
  ./venv/bin/python -c "import ast,sys;ast.parse(open(sys.argv[1]).read())" $f.new
  mv $f.new $f
done
echo "===== 묶음·분류 테스트 (12/9, 12/10, 12/11 실제 주문 파일 사본)"
for L in $(ls 발주서_테스트_*_*.xlsx | grep -E '_2026121[01]_[0-9]{4}\.xlsx$|_20261209_[0-9]{4}\.xlsx$' | sort); do
  [ -f "${L%.xlsx}.ids" ] || continue
  T=/tmp/splittest; rm -rf /tmp/splittest; mkdir -p $T
  cp "$L" "${L%.xlsx}.ids" config.json $T/
  sed "s#D = \"/opt/nogui-order\"#D = \"$T\"#" split_suppliers.py > $T/split.py
  echo "--- $L"; ./venv/bin/python $T/split.py
  ./venv/bin/python -c "
import json,glob
for f in sorted(glob.glob('$T/*.rows.json')):
  rows=json.load(open(f)); s=f.rsplit('_',1)[-1].replace('.rows.json','')
  for r in rows:
    if len(r)>1: print('  묶음',s,':', ' + '.join(o['platform']+' '+o['product'][:18]+' '+str(o['qty'])+'개' for o in r))
    if s in ('미분류','품절확인'): print('  ',s,':',r[0]['platform'],r[0]['product'][:40])"
done
echo "===== 손익 재계산 테스트"
for d in 20261209 20261210 20261211; do
  ./venv/bin/python settle.py --date $d --nomail --out /tmp/settletest > /dev/null
  ./venv/bin/python -c "
import json
o=json.load(open('settle/정산손익_$d.json'));n=json.load(open('/tmp/settletest/정산손익_$d.json'))
f=lambda t:'매출 %(sale)s 정산 %(settle)s 박스 %(box)s 수수료 %(fee)s 이익 %(profit)s'%{k:int(t[k]) for k in t if k!='margin'}
print('$d 전:',f(o['total']));print('$d 후:',f(n['total']))
for k,v in n['suppliers'].items(): print('   ',k,'정산',int(v['settle']),'거래처파일',v['sup_total'],'차이',v['diff'])
print('   경고:',n['warn'])"
done
