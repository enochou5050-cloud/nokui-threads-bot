"""ERP '수동 발주'(전화 주문 등)를 오늘 새벽 발주서에 붙인다.
본부 예약 작업이 01:41에 네이버 메일로 '[녹의숲 수동발주]' 제목 + json 첨부를 보냄.
json: [{"id","sup","product","qty","name","phone","addr","zip","memo","price"}]
- 이미 붙인 id는 manual_done.txt에 적어 두 번 들어가지 않게 함
- 주문키 M<id> (쿠팡·네이버 발주확인·송장 입력 대상 아님)
- manual_orders.jsonl에 거래처·판매금액 기록 (거래처 나누기·정산용)"""
import imaplib, email, json, os, re, glob, openpyxl
from email.header import decode_header
from datetime import datetime, timedelta, timezone
D = "/opt/nogui-order"; KST = timezone(timedelta(hours=9))
env = dict(l.strip().split("=", 1) for l in open(D + "/.env", encoding="utf-8") if "=" in l and not l.startswith("#"))
def dec(s): return "".join(b.decode(cs or "utf-8", "replace") if isinstance(b, bytes) else b for b, cs in decode_header(s or ""))
done = set(open(D + "/manual_done.txt").read().split()) if os.path.exists(D + "/manual_done.txt") else set()
orders = []
M = imaplib.IMAP4_SSL("imap.naver.com", 993); M.login(env["NAVER_MAIL_ID"], env["NAVER_MAIL_APP_PW"]); M.select("INBOX", readonly=True)
since = (datetime.now(KST) - timedelta(days=7)).strftime("%d-%b-%Y")
_, data = M.search(None, f'(SINCE {since})')
for num in data[0].split():
    _, m = M.fetch(num, "(RFC822)"); msg = email.message_from_bytes(m[0][1])
    if "녹의숲 수동발주" not in dec(msg.get("Subject")): continue
    for part in msg.walk():
        if (part.get_filename() or "").lower().endswith(".json"):
            try: orders += json.loads(part.get_payload(decode=True).decode("utf-8"))
            except Exception as e: print("수동발주 json 읽기 실패:", e)
M.logout()
new = []
for o in orders:
    oid = re.sub(r"[^0-9A-Za-z_-]", "", str(o.get("id", "")))
    if not oid or oid in done or oid in [x[0] for x in new]: continue
    new.append((oid, o))
if not new: print("수동 발주: 새 주문 없음"); raise SystemExit
src = sorted(f for f in glob.glob(D + "/발주서_테스트_*.xlsx") if re.search(r"_\d{8}_\d{4}\.xlsx$", f))[-1]
base = src[:-5]
wb = openpyxl.load_workbook(src); ws = wb.active
ids = open(base + ".ids", encoding="utf-8").read().splitlines() if os.path.exists(base + ".ids") else []
today = datetime.now(KST).strftime("%Y%m%d")
with open(D + "/manual_orders.jsonl", "a", encoding="utf-8") as fj, open(D + "/manual_done.txt", "a") as fd:
    for oid, o in new:
        key = "M" + oid
        ws.append([o.get("product", ""), int(o.get("qty") or 1), o.get("name", ""), o.get("phone", ""), o.get("addr", ""),
                   o.get("memo", ""), str(o.get("zip", "") or ""), "수동"])
        ids.append(f"{key}\t{key}")
        fj.write(json.dumps({"key": key, "sup": o.get("sup", ""), "product": o.get("product", ""), "qty": int(o.get("qty") or 1),
                             "price": float(o.get("price") or 0), "date": today}, ensure_ascii=False) + "\n")
        fd.write(oid + "\n")
        print("수동 발주 붙임:", o.get("sup"), str(o.get("product"))[:30], o.get("qty"), "개")
wb.save(src); open(base + ".ids", "w", encoding="utf-8").write("\n".join(ids))
print("수동 발주:", len(new), "건")
