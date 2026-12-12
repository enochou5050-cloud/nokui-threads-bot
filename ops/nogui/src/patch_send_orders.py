"""send_orders.py 패치(2026-12-12): 묶음 발주 반영
- 요약 메일의 거래처별 줄 수를 '주문 N건 (발주서 M줄)'로
- 요약 메일에 품목 목록 json(개인정보 없음) 첨부 -> 드라이브 저장 직원이 이걸로 품목 기록"""
p = "/opt/nogui-order/send_orders.py"
s = open(p, encoding="utf-8").read()
if "rows.json" in s:
    print("이미 패치됨"); raise SystemExit
a = '''        _n = len([l for l in open(_f, encoding="utf-8").read().splitlines() if l.strip()])
        if _n: persup.append(f"- {_sup}: {_n}줄")'''
b = '''        _n = len([l for l in open(_f, encoding="utf-8").read().splitlines() if l.strip()])
        _rj = f"{latest}_{_sup}.rows.json"
        _rows = len(json.load(open(_rj, encoding="utf-8"))) if os.path.exists(_rj) else _n
        if _n: persup.append(f"- {_sup}: 주문 {_n}건 (발주서 {_rows}줄" + (f", 묶음 {_n - _rows}건 합침)" if _rows < _n else ")"))'''
assert a in s; s = s.replace(a, b)
a2 = '''with smtplib.SMTP_SSL("smtp.naver.com", 465) as s2:
    s2.login(me, env["NAVER_MAIL_APP_PW"]); s2.send_message(m)'''
b2 = '''_items = {}
for _sup in SUP:
    _rj = f"{latest}_{_sup}.rows.json"
    if os.path.exists(_rj):
        _items[_sup] = [{"product": o["product"], "qty": o["qty"], "platform": o.get("platform", "")} for row in json.load(open(_rj, encoding="utf-8")) for o in row]
if _items:
    m.add_attachment(json.dumps(_items, ensure_ascii=False, indent=1).encode("utf-8"), maintype="application", subtype="json",
                     filename=f"녹의숲_발주품목_{stamp}.json")
with smtplib.SMTP_SSL("smtp.naver.com", 465) as s2:
    s2.login(me, env["NAVER_MAIL_APP_PW"]); s2.send_message(m)'''
assert s.count(a2) == 1; s = s.replace(a2, b2)
s = s.replace("import smtplib, glob, os, re, time,", "import json, smtplib, glob, os, re, time,", 1)
open(p, "w", encoding="utf-8").write(s)
print("send_orders.py 패치 완료")
