# 4회차 묶음 열 삭제 + 확인 주기 1분 (2026-12-09)
set -e
D=/opt/nogui-order; cd $D
cp collect_orders.py collect_orders.py.bak4; cp split_suppliers.py split_suppliers.py.bak4
python3 - <<'PY'
p='/opt/nogui-order/collect_orders.py'; s=open(p,encoding='utf-8').read()
s=s.replace('"우편번호", "묶음", "플랫폼"]','"우편번호", "플랫폼"]')
s=s.replace('ws.append([o[1], o[2], o[3], o[4], o[5], o[6], o[7], bundle, o[0]])','ws.append([o[1], o[2], o[3], o[4], o[5], o[6], o[7], o[0]])')
open(p,'w',encoding='utf-8').write(s)
p='/opt/nogui-order/split_suppliers.py'; s=open(p,encoding='utf-8').read()
s=s.replace('import openpyxl, glob, os','import openpyxl, glob, os, re')
s=s.replace('src = sorted(glob.glob("/opt/nogui-order/발주서_테스트_*.xlsx"))[-1]',
 'src = sorted(f for f in glob.glob("/opt/nogui-order/발주서_테스트_*.xlsx") if re.search(r"_\\d{8}_\\d{4}\\.xlsx$", f))[-1]')
open(p,'w',encoding='utf-8').write(s)
PY
echo "== 바뀐 부분"; diff collect_orders.py.bak4 collect_orders.py || true; diff split_suppliers.py.bak4 split_suppliers.py || true
echo "== 테스트 실행(메일 발송 안 함)"
./venv/bin/python collect_orders.py
./venv/bin/python split_suppliers.py
F=$(ls -t 발주서_테스트_*.xlsx | grep -E '_[0-9]{8}_[0-9]{4}\.xlsx$' | head -1)
./venv/bin/python -c "import openpyxl,sys;ws=openpyxl.load_workbook(sys.argv[1]).active;print('머리글:',[c.value for c in ws[1]]);print('행 수:',ws.max_row-1)" "$F"
echo "== 확인 주기 5분 -> 1분"
echo '* * * * * root /opt/nogui-agent/agent.sh >> /opt/nogui-agent/agent.log 2>&1' > /etc/cron.d/nogui-agent
cat /etc/cron.d/nogui-agent
