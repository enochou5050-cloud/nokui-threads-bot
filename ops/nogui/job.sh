# 27회차 발주 완료 메일에 거래처별 줄 수 표시 (2026-12-10)
set -e
cd /opt/nogui-order
cp send_orders.py send_orders.py.bak27
python3 - <<'PY'
p='/opt/nogui-order/send_orders.py'; s=open(p,encoding='utf-8').read()
old='''lines = ([chg, ""] if chg else []) + [f"발주 메일: {done}줄 발송",'''
new='''persup = []
for _sup in SUP:
    _f = f"{latest}_{_sup}.ids"
    if os.path.exists(_f):
        _n = len([l for l in open(_f, encoding="utf-8").read().splitlines() if l.strip()])
        if _n: persup.append(f"- {_sup}: {_n}줄")
lines = ([chg, ""] if chg else []) + persup + [f"발주 메일: {done}줄 발송",'''
assert s.count(old)==1; s=s.replace(old,new); open(p,'w',encoding='utf-8').write(s)
PY
./venv/bin/python -c "import ast;ast.parse(open('send_orders.py').read());print('문법 OK')"
