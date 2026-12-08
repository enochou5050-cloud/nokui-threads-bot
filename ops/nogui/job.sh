# 16회차 최신 원가표 기준으로 서버 작동 (2026-12-09)
set -e
D=/opt/nogui-order; cd $D
B=https://raw.githubusercontent.com/enochou5050-cloud/nokui-threads-bot/main/ops/nogui/src
T=$(date +%s)
for f in split_suppliers.py send_orders.py run_orders.sh; do cp $f $f.bak16; done
for f in pricelist.py fetch_pricelist.py split_suppliers.py; do curl -fsSL "$B/$f?t=$T" -o $f.new && mv $f.new $f; done
python3 - <<'PY'
p='/opt/nogui-order/send_orders.py'; s=open(p,encoding='utf-8').read()
old='SUP = {"봄담은꽃": "seo910411@gmail.com", "한웅큼": "cyc7027@naver.com", "소현정식품": "9987shj@naver.com"}'
assert s.count(old)==1
s=s.replace(old, '''SUP = {"봄담은꽃": "seo910411@gmail.com", "한웅큼": "cyc7027@naver.com", "소현정식품": "9987shj@naver.com"}
if os.path.exists(D + "/config.json"):   # 최신 원가표의 '거래처별 Email 정보'
    import json; SUP = json.load(open(D + "/config.json", encoding="utf-8"))["emails"]''')
old2='''    for k, msg in BOSS_ONLY.items():'''
assert s.count(old2)==1
s=s.replace(old2,'''    for p in glob.glob(f"{latest}_*.xlsx"):   # 원가표에 메일 주소가 없는 거래처
        k = p[len(latest) + 1:-5]
        if k not in SUP and k not in BOSS_ONLY:
            mail(s, me, f"[녹의숲 확인필요] {k} 메일 주소 없음", f"원가표 '거래처별 Email 정보'에 {k} 메일 주소가 없어서 발주하지 못했어요.", p, f"녹의숲_발주서_{k}_{stamp}.xlsx")
            print(k, "-> 메일 주소 없음, 대표님께 알림")
    for k, msg in BOSS_ONLY.items():''')
old3='''lines = [f"발주 메일: {done}줄 발송",'''
assert s.count(old3)==1
s=s.replace(old3,'''chg = open(D + "/changes.txt", encoding="utf-8").read().strip() if os.path.exists(D + "/changes.txt") else ""
if chg: open(D + "/changes.txt", "w").write("")
lines = ([chg, ""] if chg else []) + [f"발주 메일: {done}줄 발송",''')
open(p,'w',encoding='utf-8').write(s)
PY
cat > run_orders.sh <<'SH'
#!/usr/bin/env bash
# 최신 원가표 반영 -> 주문 수집 -> 거래처 분리 -> 발주 메일 -> 발주확인
cd /opt/nogui-order || exit 1
echo "===== $(date '+%F %T')"
if [ -f "skip_$(date +%Y%m%d)" ]; then echo "오늘은 건너뜀"; exit 0; fi
./venv/bin/python fetch_pricelist.py
./venv/bin/python collect_orders.py && ./venv/bin/python split_suppliers.py && ./venv/bin/python send_orders.py
SH
chmod +x run_orders.sh
./venv/bin/python -c "import ast;[ast.parse(open(f).read()) for f in ['pricelist.py','fetch_pricelist.py','split_suppliers.py','send_orders.py']];print('문법 OK')"
echo "== IMAP 접속 확인 + 원가표 메일 찾기"
./venv/bin/python fetch_pricelist.py
echo "== 분류 확인(메일·발주확인 없음, 방금 발주서로)"
ls 발주서_테스트_*.xlsx | grep -E '_[0-9]{8}_[0-9]{4}\.xlsx$' | tail -1
./venv/bin/python split_suppliers.py
