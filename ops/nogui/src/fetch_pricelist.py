"""네이버 메일(IMAP)에서 최신 '[녹의숲 원가표]' 메일의 엑셀을 받아 config.json을 갱신한다.
실패하면 기존 config.json을 그대로 쓴다. 바뀐 점은 changes.txt에 적는다."""
import imaplib, email, email.utils, json, os, re, sys, datetime
from email.header import decode_header
sys.path.insert(0, "/opt/nogui-order")
import pricelist as P

D = "/opt/nogui-order"; PL = D + "/pricelist"; os.makedirs(PL, exist_ok=True)
env = dict(l.strip().split("=", 1) for l in open(D + "/.env", encoding="utf-8") if "=" in l and not l.startswith("#"))
def dec(s):
    out = ""
    for b, cs in decode_header(s or ""):
        out += b.decode(cs or "utf-8", "replace") if isinstance(b, bytes) else b
    return out

got = None; got_date = ""
try:
    M = imaplib.IMAP4_SSL("imap.naver.com", 993)
    M.login(env["NAVER_MAIL_ID"], env["NAVER_MAIL_APP_PW"])
    M.select("INBOX", readonly=True)
    _, data = M.search(None, "ALL")
    for num in reversed(data[0].split()[-60:]):
        _, h = M.fetch(num, "(BODY.PEEK[HEADER.FIELDS (SUBJECT)])")
        if "녹의숲 원가표" not in dec(email.message_from_bytes(h[0][1]).get("Subject")):
            continue
        _, m = M.fetch(num, "(RFC822)")
        msg = email.message_from_bytes(m[0][1])
        try: got_date = email.utils.parsedate_to_datetime(msg.get("Date")).astimezone(datetime.timezone(datetime.timedelta(hours=9))).strftime("%Y-%m-%d %H:%M")
        except Exception: got_date = ""
        for part in msg.walk():
            fn = dec(part.get_filename() or "")
            if fn.endswith(".xlsx") and "원가표" in fn:
                path = f"{PL}/{os.path.basename(fn)}"
                open(path, "wb").write(part.get_payload(decode=True)); got = path; break
        if got: break
    M.logout()
except Exception as e:
    print("원가표 메일 읽기 실패(기존 설정 유지):", type(e).__name__, str(e)[:150])

if not got:
    print("새 원가표 없음 -> 기존 설정 사용" if os.path.exists(D + "/config.json") else "원가표 설정 없음 -> 기본 분류표 사용")
    sys.exit(0)

new = P.parse(got); new["source"] = os.path.basename(got) + (f" ({got_date} 받음)" if got_date else "")
old = json.load(open(D + "/config.json", encoding="utf-8")) if os.path.exists(D + "/config.json") else None
ch = []
if not new["items"] or not new["emails"]:
    print("원가표 해석 실패(품목", len(new["items"]), "/ 이메일", len(new["emails"]), ") -> 기존 설정 유지"); sys.exit(0)
if old and not any(i.get("platform") for i in old["items"]) and any(i.get("platform") for i in new["items"]):
    ch.append("원가표 양식 변경: 쿠팡·네이버 시트를 따로 읽어요 (쿠팡 %d개 / 네이버 %d개)" % (
        sum(i["platform"] == "쿠팡" for i in new["items"]), sum(i["platform"] == "네이버" for i in new["items"])))
elif old and old.get("source") != new["source"]:
    K = lambda i: f"[{i.get('platform') or '공통'}] {i['name']}"
    on = {K(i): i for i in old["items"]}; nn = {K(i): i for i in new["items"]}
    for k in sorted(nn.keys() - on.keys()): ch.append(f"품목 추가: {k} ({nn[k]['supplier']})")
    for k in sorted(on.keys() - nn.keys()): ch.append(f"품목 삭제: {k}")
    for k in sorted(nn.keys() & on.keys()):
        a, b = on[k], nn[k]
        if b["supplier"] != a["supplier"]: ch.append(f"거래처 변경: {k} {a['supplier']} -> {b['supplier']}")
        if b["soldout"] != a["soldout"]: ch.append(f"{'품절' if b['soldout'] else '재입고'}: {k}")
        for f, lab in (("cost", "원가"), ("ship", "배송비"), ("box", "박스비"), ("price", "판매금액"), ("fee", "수수료율")):
            if f in a and f in b and a[f] != b[f]: ch.append(f"{lab} 변경: {k} {a[f]:,.4g} -> {b[f]:,.4g}")
    for s in new["emails"].keys() - old["emails"].keys(): ch.append(f"거래처 추가: {s} ({new['emails'][s]})")
    for s in old["emails"].keys() - new["emails"].keys(): ch.append(f"거래처 삭제: {s}")
    for s in new["emails"].keys() & old["emails"].keys():
        if new["emails"][s] != old["emails"][s]: ch.append(f"메일 변경: {s} {old['emails'][s]} -> {new['emails'][s]}")
    pass  # 바뀐 게 없으면 알리지 않음
json.dump(new, open(D + "/config.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
hdr = f"적용 원가표: {new['source']} (품목 {len(new['items'])}개, 거래처 {len(new['emails'])}곳)"
open(D + "/changes.txt", "w", encoding="utf-8").write("\n".join([hdr] + ch) if (ch or not old) else "")
print(hdr); print("\n".join(ch))
