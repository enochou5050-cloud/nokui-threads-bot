"""거래처 송장 답장(네이버 메일) -> 송장번호 추출 -> 우리가 보낸 발주와 매칭 -> 쿠팡·네이버 송장 입력.
사용: tracking.py            (매칭만, 입력 안 함 / 결과를 대표 Gmail로)
      tracking.py --apply    (매칭된 건 실제 입력)
매칭: 같은 거래처 + 받는분 이름 + 전화번호 앞자리(**** 앞까지). 애매하거나 못 찾으면 입력하지 않고 보고."""
import imaplib, email, glob, io, json, os, re, sys, time, hmac, hashlib, base64, smtplib
from datetime import datetime, timezone, timedelta
from email.header import decode_header
from email.message import EmailMessage
import openpyxl, requests, bcrypt

D = "/opt/nogui-order"; KST = timezone(timedelta(hours=9))
APPLY = "--apply" in sys.argv
RECORD = "--record-done" in sys.argv     # 이미 입력한 송장을 출고 기록(shipped.jsonl)에 채워 넣기(입력·메일 없음)
SHIPPED = "/opt/nogui-order/shipped.jsonl"
env = dict(l.strip().split("=", 1) for l in open(D + "/.env", encoding="utf-8") if "=" in l and not l.startswith("#"))
cfg = json.load(open(D + "/config.json", encoding="utf-8")) if os.path.exists(D + "/config.json") else {"emails": {}}
EMAILS = cfg["emails"] or {"봄담은꽃": "seo910411@gmail.com", "한웅큼": "cyc7027@naver.com", "소현정식품": "9987shj@naver.com"}
CARRIER = {"봄담은꽃": "CJGLS", "한웅큼": "HANJIN", "소현정식품": "HANJIN", "원진농원": "HANJIN"}   # 쿠팡·네이버 공통 코드
CARRIER_NAME = {"CJGLS": "CJ대한통운", "HANJIN": "한진택배"}
IGNORE_FILE = ["생화"]                 # 마인드플뢰르 꽃다발 = 대표가 직접 처리(다른 사업자)
IGNORE_PRODUCT = ["마인드플뢰르"]
DONE = D + "/tracking_done.txt"
done = set(open(DONE, encoding="utf-8").read().split()) if os.path.exists(DONE) else set()

def dec(s):
    return "".join(b.decode(cs or "utf-8", "replace") if isinstance(b, bytes) else b for b, cs in decode_header(s or ""))
def digits(s): return re.sub(r"\D", "", str(s or ""))
def nm(s): return re.sub(r"\s", "", str(s or ""))

# 1) 우리가 보낸 발주(최근 10일): 거래처별 행 + 주문키
sent = []
for f in sorted(glob.glob(D + "/발주서_테스트_*_*.ids")):
    m = re.search(r"_(\d{8})_\d{4}_(.+)\.ids$", f)
    if not m or m.group(2) not in EMAILS: continue
    if datetime.strptime(m.group(1), "%Y%m%d").replace(tzinfo=KST) < datetime.now(KST) - timedelta(days=10): continue
    x = f[:-4] + ".xlsx"
    if not os.path.exists(x): continue
    rows = list(openpyxl.load_workbook(x).active.iter_rows(min_row=2, values_only=True))
    rj = f[:-4] + ".rows.json"
    if os.path.exists(rj):     # 묶음 발주(한 줄에 주문 여러 건) 이후 파일
        for n, (r, orders) in enumerate(zip(rows, json.load(open(rj, encoding="utf-8")))):
            for o in orders:
                if o.get("key"):
                    sent.append({"sup": m.group(2), "product": o["product"], "qty": int(o.get("qty") or 1), "name": nm(r[2]), "phone": digits(r[3]),
                                 "key": o["key"], "ack": o["ack"], "platform": o.get("platform", ""), "grp": f"{f}#{n}"})
        continue
    ids = open(f, encoding="utf-8").read().splitlines()
    for r, i in zip(rows, ids):
        if "\t" not in i: continue
        k, a = i.split("\t")
        sent.append({"sup": m.group(2), "product": r[0], "qty": int(float(r[1] or 1)), "name": nm(r[2]), "phone": digits(r[3]), "key": k, "ack": a,
                     "platform": r[7] if len(r) > 7 else "", "grp": a})
# 같은 주문키 중복 제거(재분류로 생긴 사본)
seen = {}; [seen.setdefault(s["key"], s) for s in sent]; sent = list(seen.values())
# 이미 출고(송장 입력)된 주문은 후보에서 뺌 — 단골이 같은 상품을 다시 주문해도 헷갈리지 않게
_shipped_keys = set()
if os.path.exists("/opt/nogui-order/shipped.jsonl"):
    for _l in open("/opt/nogui-order/shipped.jsonl", encoding="utf-8"):
        try: _shipped_keys.add(json.loads(_l)["key"])
        except Exception: pass
sent_all = list(sent)   # 추가 박스 판단용(이미 출고된 주문 포함)
if not ("--record-done" in sys.argv):
    sent = [s for s in sent if s["key"] not in _shipped_keys]
MANUAL = {}
if os.path.exists(D + "/manual_map.txt"):
    for _l in open(D + "/manual_map.txt", encoding="utf-8"):
        if "\t" in _l and not _l.startswith("#"): _t, _k = _l.strip().split("\t")[:2]; MANUAL[_t] = _k
EXTRA = D + "/extra_boxes.jsonl"     # 수량 2개 이상 주문을 거래처가 여러 박스로 나눠 보낸 추가 송장
_extra_done = set()
if os.path.exists(EXTRA):
    for _l in open(EXTRA, encoding="utf-8"):
        try: _extra_done.add(json.loads(_l)["track"])
        except Exception: pass

def load_xlsx(data):
    """서식 정보가 깨진 엑셀(openpyxl IndexError)은 서식을 지우고 다시 읽음"""
    try:
        return openpyxl.load_workbook(io.BytesIO(data), data_only=True)
    except (IndexError, KeyError, ValueError):
        import zipfile
        src = zipfile.ZipFile(io.BytesIO(data)); buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as dst:
            for it in src.infolist():
                b = src.read(it.filename)
                if it.filename.startswith("xl/worksheets/") and it.filename.endswith(".xml"):
                    b = re.sub(rb'\s+s="\d+"', b"", b)          # 셀·행 서식 번호 제거(접두어 x: 등 모든 태그)
                    b = re.sub(rb'\s+style="\d+"', b"", b)
                dst.writestr(it, b)
        buf.seek(0)
        return openpyxl.load_workbook(buf, data_only=True)

# 2) 송장 파일 해석 (봄담은꽃 표 / 한진 상세내역 둘 다)
def parse_sheet(ws):
    rows = [[("" if c is None else str(c).strip()) for c in r] for r in ws.iter_rows(values_only=True)]
    out = []
    for hi, h in enumerate(rows):
        tcol = next((k for k in ("운송장번호", "송장번호", "출고번호") if k in h), None)
        if not tcol: continue
        ti = h.index(tcol)
        if "받으시는 분" in h:   # 원진농원: 우리 발주서 양식에 송장번호를 넣어 보냄. 실제로는 '받는분담당자' 칸에 들어옴
            for k in ("운송장번호", "송장번호", "출고번호", "받는분담당자"):
                if k in h and any(10 <= len(digits(r[h.index(k)])) <= 14 for r in rows[hi + 1:] if h.index(k) < len(r)):
                    ti = h.index(k); break
        sub = rows[hi + 1] if hi + 1 < len(rows) else []
        if "받는분" in h and sub:                        # 한진: 2줄 머리글
            b = h.index("받는분")
            ni = next((j for j in range(b, len(sub)) if sub[j] == "이름"), None)
            pis = [j for j in range(b, min(b + 7, len(sub))) if sub[j] in ("연락처", "안심번호", "휴대폰번호")]
            pi_ = h.index("내품명1") if "내품명1" in h else None
            ai = None
            start = hi + 2
        elif "받으시는 분" in h:                           # 원진농원: 우리 발주서 양식 + 송장번호 칸
            ni = h.index("받으시는 분")
            pis = [j for j, c in enumerate(h) if c in ("받으시는 분 전화", "받는분핸드폰")]
            pi_ = h.index("품목명") if "품목명" in h else (h.index("내품명1") if "내품명1" in h else None)
            ai = None
            start = hi + 1
        else:                                             # 봄담은꽃: 1줄 머리글
            ni = h.index("이름") if "이름" in h else None
            pis = [j for j, c in enumerate(h) if "전화" in c or "연락처" in c]
            pi_ = 0
            ai = next((j for j, c in enumerate(h) if j != ti and c and re.fullmatch(r"[\d,.\s]+", c)), None)  # 합계 칸 = 줄별 금액 열
            start = hi + 1
        if ni is None: continue
        for r in rows[start:]:
            if len(r) <= max([ti, ni] + pis): continue
            t = digits(r[ti])
            if len(t) < 10 or not r[ni]: continue
            pre = [re.split(r"\*", r[j])[0] for j in pis if r[j]]
            out.append({"track": t, "name": nm(r[ni]), "phones": [digits(p) for p in pre if len(digits(p)) >= 6],
                        "product": r[pi_] if pi_ is not None and pi_ < len(r) else "",
                        "amount": float(digits(r[ai]) or 0) if ai is not None and ai < len(r) else None})
        break
    return out

# 3) 네이버 메일에서 최근 2일 거래처 답장 첨부 읽기
replies = []   # (sup, 파일명, rows)
M = imaplib.IMAP4_SSL("imap.naver.com", 993); M.login(env["NAVER_MAIL_ID"], env["NAVER_MAIL_APP_PW"]); M.select("INBOX", readonly=True)
since = (datetime.now(KST) - timedelta(days=2)).strftime("%d-%b-%Y")
for sup, addr in EMAILS.items():
    _, data = M.search(None, f'(FROM "{addr}" SINCE {since})')
    for num in data[0].split():
        _, m = M.fetch(num, "(RFC822)"); msg = email.message_from_bytes(m[0][1])
        for part in msg.walk():
            fn = dec(part.get_filename() or "")
            if not fn.lower().endswith((".xlsx", ".xlsm")): continue
            if any(k in fn for k in IGNORE_FILE): continue   # 다른 사업자(꽃다발) 파일은 건너뜀
            try:
                wb = load_xlsx(part.get_payload(decode=True))
                rows = [r for ws in wb for r in parse_sheet(ws)]
            except Exception as e:
                rows = []; print(sup, fn, "읽기 실패:", type(e).__name__)
            replies.append((sup, fn, rows))
# 카톡 등으로 받은 거래처 송장 파일을 대표 Gmail에서 '[녹의숲 송장전달] <거래처>' 제목으로 보낸 것도 읽음
_, data = M.search(None, f'(FROM "enochou5050@gmail.com" SINCE {since})')
for num in data[0].split():
    _, m = M.fetch(num, "(RFC822)"); msg = email.message_from_bytes(m[0][1])
    subj = dec(msg.get("Subject"))
    if "녹의숲 송장전달" not in subj: continue
    sup = next((x for x in EMAILS if x in subj), None)
    if not sup: continue
    for part in msg.walk():
        fn = dec(part.get_filename() or "")
        if not fn.lower().endswith((".xlsx", ".xlsm")) or any(k in fn for k in IGNORE_FILE): continue
        try:
            wb = load_xlsx(part.get_payload(decode=True)); rows = [r for ws in wb for r in parse_sheet(ws)]
        except Exception as e:
            rows = []; print(sup, fn, "(전달) 읽기 실패:", type(e).__name__)
        replies.append((sup, fn + " (전달)", rows))
M.logout()

# 4) 매칭
plan, problems, sup_lines, extras = [], [], set(), []
for sup, fn, rows in replies:
    if not rows: problems.append(f"{sup} '{fn}': 송장번호를 찾지 못함(양식 확인 필요)"); continue
    for t in rows:
        if (t["track"] in done or t["track"] in _extra_done) and not RECORD: continue
        if RECORD and t["track"] not in done: continue
        if any(k in str(t["product"]) for k in IGNORE_PRODUCT): continue
        c = [s for s in sent if s["sup"] == sup and s["name"] == t["name"]
             and (not t["phones"] or any(s["phone"].startswith(p) for p in t["phones"]))]
        if t["track"] in MANUAL:   # 대표가 정해 준 짝(거래처가 이름·전화를 잘못 적은 경우): manual_map.txt '송장\t주문키'
            c = [s for s in sent_all if s["key"] == MANUAL[t["track"]] and s["key"] not in _shipped_keys]
        if not c and t["phones"]:
            # 이름 표기가 달라도(오타 등) 전화번호 전체가 같고 성이 같거나 한 글자만 다르면 같은 주문으로 봄
            full = [p for p in t["phones"] if len(p) >= 10]
            c2 = [s for s in sent if s["sup"] == sup and full and s["phone"] in full and len(s["name"]) == len(t["name"])
                  and sum(a != b for a, b in zip(s["name"], t["name"])) <= 1]
            if len({s["grp"] for s in c2}) == 1:
                c = c2; problems.append(f"{sup} 송장 {t['track']}: 거래처 표기 {t['name'][:1]}** ↔ 우리 주문 {c2[0]['name'][:1]}** (전화번호 같아서 입력함)")
        # 같은 손님의 여러 줄에서 거래처가 상품마다 박스를 나눠 보낸 경우: 상품명이 가장 잘 맞는 주문만 고름
        if len({s["grp"] for s in c}) > 1 and t["product"]:
            STOP = {"컨디션", "최상", "백화점", "식재용", "생화", "화분", "녹의숲", "모종", "키우기", "실내", "공기정화", "식물"}
            words = [w for w in re.findall(r"[가-힣]{2,}", t["product"]) if w not in STOP]
            sc = {s["key"]: sum(w in nm(s["product"]) for w in words) for s in c}
            best = max(sc.values()) if sc else 0
            top = [s for s in c if sc[s["key"]] == best] if best > 0 else []
            if top and len({s["grp"] for s in top}) == 1:
                if all(any(p["key"] == s["key"] for p in plan) for s in top):
                    # 이미 송장을 받은 주문(수량 2개 이상)을 거래처가 박스를 나눠 보냄 → 추가 박스
                    if any(s.get("qty", 1) > 1 for s in top):
                        extras.append({"sup": sup, "key": top[0]["key"], "product": top[0]["product"], "platform": top[0].get("platform", ""),
                                       "track": t["track"], "amount": t.get("amount")})
                        continue
                else:
                    c = [s for s in top if not any(p["key"] == s["key"] for p in plan)]
        # 박스(발주서 한 줄) 단위로 묶어서 판단: 묶음 줄이면 그 안의 주문 모두에 같은 송장
        grps = {}
        for s in c: grps.setdefault(s["grp"], []).append(s)
        if len(grps) > 1 and t["product"]:
            words = re.findall(r"[가-힣]{2,}", t["product"])
            g2 = {g: v for g, v in grps.items() if any(any(w in nm(s["product"]) for w in words) for s in v)}
            grps = g2 or grps
        keys = set(grps)
        c = [s for v in grps.values() for s in v]
        if len(keys) == 1:
            for s in c: plan.append({**s, "track": t["track"], "carrier": CARRIER.get(sup, "HANJIN")})
            if t.get("amount") is not None: sup_lines.add((sup, t["track"], str(t["product"])[:40], t["amount"]))
        else:
            # 못 찾은 송장: 같은 사람의 수량 2개 이상 주문(이미 송장 받은 것 포함)이 딱 하나면 '추가 박스'로 봄
            mc = [s for s in sent_all if s["sup"] == sup and s["name"] == t["name"] and s.get("qty", 1) > 1
                  and (not t["phones"] or any(s["phone"].startswith(p) for p in t["phones"]))
                  and (s["key"] in _shipped_keys or any(p["key"] == s["key"] for p in plan))]
            if t["product"] and len({m["key"] for m in mc}) > 1:
                words = re.findall(r"[가-힣]{2,}", t["product"])
                mc = [m for m in mc if any(w in nm(m["product"]) for w in words)] or mc
            if not c and len({m["key"] for m in mc}) == 1:
                extras.append({"sup": sup, "key": mc[0]["key"], "product": mc[0]["product"], "platform": mc[0].get("platform", ""),
                               "track": t["track"], "amount": t.get("amount")})
            else:
                problems.append(f"{sup} 송장 {t['track']}: {t['name'][:1]}** " + ("주문을 못 찾음" if not c else f"후보 {len(keys)}건이라 보류"))

_u = {}; [_u.setdefault(p["key"], p) for p in plan]; plan = list(_u.values())   # 한 박스 여러 줄 중복 제거
sup_amt = {}
for sup_, tr, _, amt in sup_lines: sup_amt[tr] = sup_amt.get(tr, 0) + amt

def record_shipped(rows):
    have = set()
    if os.path.exists(SHIPPED):
        for l in open(SHIPPED, encoding="utf-8"):
            try: have.add(json.loads(l)["key"])
            except Exception: pass
    today = datetime.now(KST).strftime("%Y%m%d"); n = 0
    with open(SHIPPED, "a", encoding="utf-8") as f:
        for p in rows:
            if p["key"] in have: continue
            f.write(json.dumps({"date": today, "sup": p["sup"], "product": p["product"], "qty": p.get("qty", 1), "platform": p.get("platform", ""),
                                "key": p["key"], "ack": p["ack"], "track": p["track"], "carrier": p["carrier"],
                                "sup_amount_track": sup_amt.get(p["track"])}, ensure_ascii=False) + "\n"); n += 1
    print("출고 기록 추가:", n, "건")

if RECORD:
    record_shipped(plan); sys.exit(0)

print(f"답장 파일 {len(replies)}개 / 송장 {sum(len(r) for _,_,r in replies)}줄 / 매칭 {len({p['track'] for p in plan})}건 / 문제 {len(problems)}건")

# 5) 입력
results = []
if APPLY and plan:
    vid = env["COUPANG_VENDOR_ID"]
    cp = [p for p in plan if p["key"].startswith("C")]
    if cp:
        path = f"/v2/providers/openapi/apis/api/v4/vendors/{vid}/orders/invoices"
        dtos = []
        for p in cp:
            oid, vit = p["key"][1:].split("-")
            dtos.append({"shipmentBoxId": int(p["ack"][1:]), "orderId": int(oid), "vendorItemId": int(vit),
                         "deliveryCompanyCode": p["carrier"], "invoiceNumber": p["track"],
                         "splitShipping": False, "preSplitShipped": False, "estimatedShippingDate": ""})
        for i in range(0, len(dtos), 50):
            d = datetime.now(timezone.utc).strftime("%y%m%dT%H%M%SZ")
            sig = hmac.new(env["COUPANG_SECRET_KEY"].encode(), (d + "POST" + path).encode(), hashlib.sha256).hexdigest()
            r = requests.post("https://api-gateway.coupang.com" + path, json={"vendorId": vid, "orderSheetInvoiceApplyDtos": dtos[i:i+50]},
                headers={"Authorization": f"CEA algorithm=HmacSHA256, access-key={env['COUPANG_ACCESS_KEY']}, signed-date={d}, signature={sig}",
                         "Content-Type": "application/json;charset=UTF-8"}, timeout=20)
            try:
                rl = r.json().get("data", {}).get("responseList", [])
                okb = {x.get("shipmentBoxId") for x in rl if x.get("succeed")}
            except Exception:
                rl, okb = [], set()
            for x in rl:
                if not x.get("succeed"): print("  쿠팡 거절:", x.get("shipmentBoxId"), x.get("resultCode"), x.get("resultMessage") or x.get("retryRequired"))
            for dt in dtos[i:i+50]:
                ok = dt["shipmentBoxId"] in okb
                results.append(("쿠팡", dt["invoiceNumber"], ok))
            print("쿠팡 송장:", r.status_code, "성공", len(okb), "/", len(dtos[i:i+50]), "" if okb else r.text[:200])
    for p in plan:
        if p["key"].startswith("M"): results.append(("수동", p["track"], True))   # 수동 발주: 판매처 입력 없음, 출고 기록만
    nv = [p for p in plan if p["key"].startswith("N")]
    if nv:
        ts = str(int((time.time() - 3) * 1000)); cid = env["NAVER_COMMERCE_CLIENT_ID"]
        hashed = bcrypt.hashpw((cid + "_" + ts).encode(), env["NAVER_COMMERCE_CLIENT_SECRET"].encode())
        tok = requests.post("https://api.commerce.naver.com/external/v1/oauth2/token", data={"client_id": cid, "timestamp": ts,
            "client_secret_sign": base64.b64encode(hashed).decode(), "grant_type": "client_credentials", "type": "SELF"}, timeout=15).json()["access_token"]
        now = datetime.now(KST).isoformat(timespec="milliseconds")
        body = {"dispatchProductOrders": [{"productOrderId": p["key"][1:], "deliveryMethod": "DELIVERY",
                "deliveryCompanyCode": p["carrier"], "trackingNumber": p["track"], "dispatchDate": now} for p in nv]}
        r = requests.post("https://api.commerce.naver.com/external/v1/pay-order/seller/product-orders/dispatch",
            headers={"Authorization": "Bearer " + tok}, json=body, timeout=20)
        try:
            sp = r.json().get("data", {}).get("successProductOrderIds", [])
            ok_ids = {x if isinstance(x, str) else str(x.get("productOrderId")) for x in sp}
        except Exception:
            ok_ids = set()
        for p in nv: results.append(("네이버", p["track"], p["key"][1:] in ok_ids))
        print("네이버 송장:", r.status_code, r.text[:300])
    with open(DONE, "a", encoding="utf-8") as f:
        for _, t, ok in results:
            if ok: f.write(t + "\n")
    okt = {t for _, t, ok in results if ok}
    record_shipped([p for p in plan if p["track"] in okt])
if APPLY and extras:
    today = datetime.now(KST).strftime("%Y%m%d")
    with open(EXTRA, "a", encoding="utf-8") as f:
        for e in extras: f.write(json.dumps({"date": today, **e}, ensure_ascii=False) + "\n")
    print("추가 박스 기록:", len(extras), "건")

# 6) 대표 Gmail로 보고 (개인정보 가림)
lines = [("[실제 입력]" if APPLY else "[매칭만 - 입력 안 함]"),
         f"답장 파일 {len(replies)}개, 매칭 {len({p['track'] for p in plan})}건, 확인필요 {len(problems)}건", ""]
for sup in EMAILS:
    ps = [p for p in plan if p["sup"] == sup]
    if ps: lines.append(f"{sup} ({CARRIER_NAME[CARRIER.get(sup,'HANJIN')]}): {len({p['track'] for p in ps})}건")
    for p in ps: lines.append(f"  - {p['name'][:1]}** / {str(p['product'])[:25]} / {'쿠팡' if p['key'][0]=='C' else '네이버'} / {p['track']}")
if results:
    lines += ["", f"입력 성공 {sum(1 for r in results if r[2])} / 실패 {sum(1 for r in results if not r[2])}"]
    lines += [f"  실패: {k} {t}" for k, t, ok in results if not ok]
if extras: lines += ["", "추가 박스(수량 2개 이상 주문을 거래처가 나눠 보냄 — 배송비·박스비만 추가):"] + [f"  - {e['sup']} {e['track']} / {str(e['product'])[:25]}" for e in extras]
if problems: lines += ["", "확인 필요:"] + ["  - " + x for x in problems]
print("\n".join(lines))
me = env["NAVER_MAIL_ID"] + "@naver.com"
m = EmailMessage(); m["From"] = me; m["To"] = "enochou5050@gmail.com"
m["Subject"] = f"[녹의숲 송장] {datetime.now(KST):%Y%m%d} " + ("입력 결과" if APPLY else "매칭 확인") + (" - 확인필요" if problems or any(not r[2] for r in results) else "")
m.set_content("\n".join(lines))
with smtplib.SMTP_SSL("smtp.naver.com", 465) as s: s.login(me, env["NAVER_MAIL_APP_PW"]); s.send_message(m)
