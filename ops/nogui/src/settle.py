"""그날 출고(송장 입력 완료) 기준 거래처 정산 + 손익.
정산액(거래처에 송금) = 상품 원가 x 수량 + 배송비(송장번호 1개당 1번)        * 박스비 제외
매입(우리 손익)       = 정산액 + 박스비(송장번호 1개당, 원가표에 있는 거래처만)
매출 = 쿠팡: 판매가 - 판매자 즉시할인 / 네이버: 상품 결제금액 + 손님이 낸 배송비
원가·배송비·박스비·수수료율 = 주문 판매처(쿠팡/네이버) 시트의 원가표 품목  /  이익 = 매출 - 매입 - 수수료
사용: settle.py [--date YYYYMMDD] [--nomail] [--out 폴더]
결과: /opt/nogui-order/settle/정산손익_YYYYMMDD.xlsx, .json  + 대표 Gmail '[녹의숲 손익] YYYYMMDD'"""
import glob, json, os, re, sys, time, hmac, hashlib, base64, smtplib
from datetime import datetime, timezone, timedelta
from email.message import EmailMessage
import requests, bcrypt
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
sys.path.insert(0, "/opt/nogui-order")
import pricelist as P

args = sys.argv[1:]
D = "/opt/nogui-order"; KST = timezone(timedelta(hours=9))
OUT = args[args.index("--out") + 1] if "--out" in args else D + "/settle"; os.makedirs(OUT, exist_ok=True)
FEE = 0.10   # 원가표에 수수료율이 없을 때
day = args[args.index("--date") + 1] if "--date" in args else datetime.now(KST).strftime("%Y%m%d")
env = dict(l.strip().split("=", 1) for l in open(D + "/.env", encoding="utf-8") if "=" in l and not l.startswith("#"))
cfg = json.load(open(D + "/config.json", encoding="utf-8"))

rows = []
if os.path.exists(D + "/shipped.jsonl"):
    for l in open(D + "/shipped.jsonl", encoding="utf-8"):
        try:
            r = json.loads(l)
            if r["date"] == day: rows.append(r)
        except Exception: pass

# --- 실결제금액 조회 ---
def units(v):
    if isinstance(v, dict): return float(v.get("units", 0) or 0) + float(v.get("nanos", 0) or 0) / 1e9
    try: return float(v or 0)
    except Exception: return 0.0
sale_note = []
cp_boxes = sorted({r["ack"][1:] for r in rows if r["key"].startswith("C")})
cp_price = {}
if cp_boxes:
    vid = env["COUPANG_VENDOR_ID"]
    for b in cp_boxes:
        path = f"/v2/providers/openapi/apis/api/v4/vendors/{vid}/ordersheets/{b}"
        d = datetime.now(timezone.utc).strftime("%y%m%dT%H%M%SZ")
        sig = hmac.new(env["COUPANG_SECRET_KEY"].encode(), (d + "GET" + path).encode(), hashlib.sha256).hexdigest()
        try:
            j = requests.get("https://api-gateway.coupang.com" + path, timeout=20, headers={
                "Authorization": f"CEA algorithm=HmacSHA256, access-key={env['COUPANG_ACCESS_KEY']}, signed-date={d}, signature={sig}",
                "Content-Type": "application/json;charset=UTF-8"}).json()
            data = j.get("data") or {}
            if isinstance(data, list): data = data[0] if data else {}
            for it in data.get("orderItems", []):
                # 판매자가 받는 금액 기준: 주문금액 - 판매자 부담 즉시할인
                op = units(it.get("orderPrice")); disc = units(it.get("instantCouponDiscount"))
                cp_price[f"C{data.get('orderId')}-{it.get('vendorItemId')}"] = max(op - disc, 0)
        except Exception as e:
            sale_note.append(f"쿠팡 금액 조회 실패({b}): {type(e).__name__}")
        time.sleep(0.2)
nv_ids = [r["key"][1:] for r in rows if r["key"].startswith("N")]
nv_price = {}
if nv_ids:
    try:
        ts = str(int((time.time() - 3) * 1000)); cid = env["NAVER_COMMERCE_CLIENT_ID"]
        hashed = bcrypt.hashpw((cid + "_" + ts).encode(), env["NAVER_COMMERCE_CLIENT_SECRET"].encode())
        tok = requests.post("https://api.commerce.naver.com/external/v1/oauth2/token", data={"client_id": cid, "timestamp": ts,
            "client_secret_sign": base64.b64encode(hashed).decode(), "grant_type": "client_credentials", "type": "SELF"}, timeout=15).json()["access_token"]
        j = requests.post("https://api.commerce.naver.com/external/v1/pay-order/seller/product-orders/query",
            headers={"Authorization": "Bearer " + tok}, json={"productOrderIds": nv_ids}, timeout=20).json()
        for x in j.get("data", []):
            po = x.get("productOrder", {})
            # 손님이 낸 돈 = 상품 결제금액 + 배송비(네이버가 주문별로 나눠 줌)
            nv_price["N" + str(po.get("productOrderId"))] = units(po.get("totalPaymentAmount")) + units(po.get("deliveryFeeAmount"))
    except Exception as e:
        sale_note.append(f"네이버 금액 조회 실패: {type(e).__name__}")

MANUAL_PRICE, MANUAL_SUP_S = {}, {}
if os.path.exists(D + "/manual_orders.jsonl"):
    for _l in open(D + "/manual_orders.jsonl", encoding="utf-8"):
        try: _o = json.loads(_l); MANUAL_PRICE[_o["key"]] = float(_o.get("price") or 0); MANUAL_SUP_S[_o["key"]] = _o.get("sup")
        except Exception: pass
# --- 줄별 계산 ---
lines, warn = [], []
for r in rows:
    plat = r.get("platform") or ("쿠팡" if r["key"].startswith("C") else "수동" if r["key"].startswith("M") else "네이버")
    item = None
    if r["key"].startswith("M"):   # 수동 발주는 ERP에서 원가표 품명을 그대로 골라 넣음 → 이름이 똑같은 품목 우선(네이버·쿠팡 시트 중 거래처가 같은 것)
        msup = MANUAL_SUP_S.get(r["key"])
        same = [i for i in cfg["items"] if i["name"].strip() == str(r["product"]).strip()]
        item = next((i for i in same if not msup or i["supplier"] == msup), same[0] if same else None)
    if item is None: item = P.find(cfg, r["product"], plat)
    iname = item["name"] if item else None
    if not item: warn.append(f"원가표({plat})에서 못 찾음: {r['product'][:30]} (원가 0으로 계산)")
    elif item["cost"] == 0: warn.append(f"원가가 0원: [{plat}] {iname}")
    if item and item.get("_fallback"): warn.append(f"{plat} 시트에 없어 {item.get('platform')} 시트 원가로 계산: {iname} — 원가표 {plat} 시트에 추가 필요")
    q = int(r.get("qty") or 1)
    if r["key"].startswith("M"):    # ERP 수동 발주(전화 주문 등): 적어 둔 판매금액, 판매처 수수료 없음
        sale = MANUAL_PRICE.get(r["key"], 0); fee_rate = 0
        if not sale: warn.append(f"수동 발주 판매금액 없음: {r['product'][:30]}")
    else:
        sale = cp_price.get(r["key"]) if r["key"].startswith("C") else nv_price.get(r["key"])
        if sale is None: warn.append(f"결제금액 못 가져옴: {r['product'][:30]}"); sale = 0
        fee_rate = item.get("fee", FEE) if item else FEE
    lines.append({**r, "platform": plat, "item": iname or "", "q": q, "sale": sale, "fee_rate": fee_rate, "fee": round(sale * fee_rate),
                  "cost_unit": item["cost"] if item else 0, "ship_unit": item["ship"] if item else 0, "box_unit": item["box"] if item else 0})

# --- 거래처별: 배송비·박스비는 송장번호(박스) 1개당 1번 ---
sups = {}
for l in lines:
    s = sups.setdefault(l["sup"], {"goods": 0, "ship": 0, "box": 0, "sale": 0, "fee": 0, "boxes": {}, "lines": 0, "qty": 0, "sup_file": {}})
    s["goods"] += l["cost_unit"] * l["q"]; s["sale"] += l["sale"]; s["fee"] += l["fee"]; s["lines"] += 1; s["qty"] += l["q"]
    b = s["boxes"].setdefault(l["track"], {"ship": 0, "box": 0})
    b["ship"] = max(b["ship"], l["ship_unit"]); b["box"] = max(b["box"], l["box_unit"])
    if l.get("sup_amount_track") is not None: s["sup_file"][l["track"]] = l["sup_amount_track"]
# 추가 박스: 수량 2개 이상 주문을 거래처가 여러 박스로 나눠 보낸 송장 → 배송비·박스비만 더함
extra_n = 0
if os.path.exists(D + "/extra_boxes.jsonl"):
    for l in open(D + "/extra_boxes.jsonl", encoding="utf-8"):
        try: e = json.loads(l)
        except Exception: continue
        if e.get("date") != day: continue
        plat = e.get("platform") or ("쿠팡" if e["key"].startswith("C") else "네이버")
        it = P.find(cfg, e["product"], plat)
        s = sups.setdefault(e["sup"], {"goods": 0, "ship": 0, "box": 0, "sale": 0, "fee": 0, "boxes": {}, "lines": 0, "qty": 0, "sup_file": {}})
        s["boxes"][e["track"]] = {"ship": it["ship"] if it else 0, "box": it["box"] if it else 0}
        if e.get("amount") is not None: s["sup_file"][e["track"]] = e["amount"]
        extra_n += 1
if extra_n: sale_note.append(f"추가 박스 {extra_n}개 포함(수량 2개 이상 주문을 거래처가 나눠 보냄, 배송비·박스비만 추가)")
# 결재용 품목표: 거래처별로 원가표 품목·판매처마다 수량·단가·원가 합계
for l in lines:
    s = sups[l["sup"]]; its = s.setdefault("items_map", {})
    k = (l["item"] or str(l["product"])[:30], l["platform"], l["cost_unit"])
    it = its.setdefault(k, {"item": k[0], "platform": k[1], "unit": k[2], "qty": 0, "orders": 0, "goods": 0})
    it["qty"] += l["q"]; it["orders"] += 1; it["goods"] += l["cost_unit"] * l["q"]
for name, s in sups.items():
    s["items"] = sorted(s.pop("items_map", {}).values(), key=lambda x: (x["item"], x["platform"]))
    s["ship_unit"] = sorted({b["ship"] for b in s["boxes"].values()})
for name, s in sups.items():
    s["ship"] = sum(b["ship"] for b in s["boxes"].values()); s["box"] = sum(b["box"] for b in s["boxes"].values())
    s["settle"] = s["goods"] + s["ship"]                 # 거래처에 보낼 돈
    s["purchase"] = s["settle"] + s["box"]              # 우리 매입
    s["profit"] = s["sale"] - s["purchase"] - s["fee"]
    s["n_boxes"] = len(s["boxes"])
    s["sup_total"] = sum(s["sup_file"].values()) if s["sup_file"] else None
    s["diff"] = (s["sup_total"] - s["settle"]) if s["sup_total"] is not None else None
    if s["diff"]: warn.append(f"{name}: 거래처 파일 금액 {s['sup_total']:,.0f}원 vs 우리 계산 {s['settle']:,.0f}원 (차이 {s['diff']:+,.0f}원) — 확인 필요")
    del s["boxes"], s["sup_file"]

tot = {k: sum(s[k] for s in sups.values()) for k in ("sale", "goods", "ship", "box", "settle", "purchase", "fee", "profit", "lines", "n_boxes")}
tot["margin"] = round(tot["profit"] / tot["sale"] * 100, 1) if tot["sale"] else 0

# --- 미출고: 발주 후 2일 지났는데 출고 기록 없는 품목 ---
shipped_keys = set()
if os.path.exists(D + "/cancelled.txt"):   # 취소된 주문은 미출고 알림에서 뺌
    shipped_keys |= set(open(D + "/cancelled.txt", encoding="utf-8").read().split())
if os.path.exists(D + "/shipped.jsonl"):
    for l in open(D + "/shipped.jsonl", encoding="utf-8"):
        try: shipped_keys.add(json.loads(l)["key"])
        except Exception: pass
cut = datetime.strptime(day, "%Y%m%d") - timedelta(days=2)
unshipped = {}
import openpyxl
for f in glob.glob(D + "/발주서_테스트_*_*.ids"):
    m = re.search(r"_(\d{8})_\d{4}_(.+)\.ids$", f)
    if not m or m.group(2) not in cfg["emails"]: continue
    od = datetime.strptime(m.group(1), "%Y%m%d")
    if od > cut or od < cut - timedelta(days=14): continue
    rj = f[:-4] + ".rows.json"
    if os.path.exists(rj):
        pairs = [(o["key"], o["product"]) for row in json.load(open(rj, encoding="utf-8")) for o in row if o.get("key")]
    else:
        try: prods = [r[0] for r in openpyxl.load_workbook(f[:-4] + ".xlsx").active.iter_rows(min_row=2, values_only=True)]
        except Exception: prods = []
        pairs = [(l.split("\t")[0], prods[i] if i < len(prods) else "") for i, l in enumerate(open(f, encoding="utf-8").read().splitlines())]
    for k, prod in pairs:
        if k and k not in shipped_keys:
            unshipped.setdefault(k, {"sup": m.group(2), "ordered": m.group(1), "product": str(prod)[:40]})
unshipped = list(unshipped.values())

result = {"date": day, "total": tot, "suppliers": sups, "warn": warn + sale_note, "unshipped": unshipped,
          "lines": [{k: l[k] for k in ("sup", "platform", "product", "item", "q", "track", "sale", "fee_rate", "fee", "cost_unit", "ship_unit", "box_unit")} for l in lines],
          "pricelist": cfg.get("source", ""), "made_at": datetime.now(KST).isoformat(timespec="seconds")}
jpath = f"{OUT}/정산손익_{day}.json"; json.dump(result, open(jpath, "w", encoding="utf-8"), ensure_ascii=False, indent=1)

# --- 엑셀 ---
wb = Workbook(); H = Font(bold=True, color="FFFFFF"); F = PatternFill("solid", fgColor="2E7D32")
def head(ws, cols):
    ws.append(cols)
    for c in ws[ws.max_row]: c.font = H; c.fill = F; c.alignment = Alignment(horizontal="center")
ws = wb.active; ws.title = "요약"
ws.append([f"녹의숲 일일 손익 · 출고일 {day[:4]}-{day[4:6]}-{day[6:]}"]); ws["A1"].font = Font(bold=True, size=14)
ws.append([f"기준: 송장 입력 완료(출고 확정) 주문 / 원가표 {cfg.get('source','')} / 수수료는 판매처 시트의 수수료율"]); ws.append([])
head(ws, ["항목", "금액(원)"])
for k, lab in [("sale", "매출(실결제)"), ("goods", "상품 원가"), ("ship", "배송비"), ("box", "박스비"), ("purchase", "매입 합계"), ("fee", "수수료"), ("profit", "이익")]:
    ws.append([lab, tot[k]])
ws.append(["이익률(%)", tot["margin"]]); ws.append(["출고 박스 수", tot["n_boxes"]]); ws.append(["미출고 품목(2일 경과)", len(unshipped)])
ws2 = wb.create_sheet("거래처정산")
head(ws2, ["거래처", "품목 줄", "박스(송장)", "상품 원가", "배송비", "정산액(송금)", "거래처 파일 금액", "차이", "박스비(우리 부담)", "매출", "이익"])
for n, s in sups.items():
    ws2.append([n, s["lines"], s["n_boxes"], s["goods"], s["ship"], s["settle"], s["sup_total"] if s["sup_total"] is not None else "-",
                s["diff"] if s["diff"] is not None else "-", s["box"], s["sale"], s["profit"]])
ws2.append(["합계", tot["lines"], tot["n_boxes"], tot["goods"], tot["ship"], tot["settle"], "", "", tot["box"], tot["sale"], tot["profit"]])
ws3 = wb.create_sheet("출고내역")
head(ws3, ["거래처", "판매처", "상품", "원가표 품목", "수량", "송장번호", "결제금액", "수수료", "원가(개당)", "배송비(박스당)", "박스비(박스당)"])
for l in result["lines"]:
    ws3.append([l["sup"], l["platform"], l["product"], l["item"], l["q"], l["track"], l["sale"], l["fee"], l["cost_unit"], l["ship_unit"], l["box_unit"]])
if unshipped:
    ws4 = wb.create_sheet("미출고")
    head(ws4, ["거래처", "발주일", "상품"])
    for u in unshipped: ws4.append([u["sup"], u["ordered"], u["product"]])
for w in wb.worksheets:
    for col in w.columns:
        w.column_dimensions[col[0].column_letter].width = min(max(len(str(c.value or "")) for c in col) * 1.6 + 2, 50)
    for row in w.iter_rows():
        for c in row:
            if isinstance(c.value, (int, float)) and not isinstance(c.value, bool): c.number_format = "#,##0"
xpath = f"{OUT}/정산손익_{day}.xlsx"; wb.save(xpath)

# --- 보고 ---
L = [f"출고일 {day} · 원가표 {cfg.get('source','')}",
     f"매출 {tot['sale']:,.0f} / 매입 {tot['purchase']:,.0f} (박스비 {tot['box']:,.0f} 포함) / 수수료 {tot['fee']:,.0f} / 이익 {tot['profit']:,.0f} ({tot['margin']}%)", "",
     "[거래처 정산 — 송금할 금액]"]
for n, s in sups.items():
    L.append(f"- {n}: {s['settle']:,.0f}원 (원가 {s['goods']:,.0f} + 배송비 {s['ship']:,.0f}, {s['n_boxes']}박스 {s['lines']}줄)"
             + (f" / 거래처 파일 {s['sup_total']:,.0f}원 {'일치' if not s['diff'] else '차이 ' + format(s['diff'], '+,.0f')}" if s["sup_total"] is not None else ""))
if unshipped: L += ["", f"[미출고 {len(unshipped)}건 — 발주 후 2일 경과]"] + [f"- {u['sup']} {u['ordered']} {u['product']}" for u in unshipped[:20]]
if result["warn"]: L += ["", "[확인 필요]"] + ["- " + w for w in result["warn"]]
print("\n".join(L))
if "--nomail" not in args:
    me = env["NAVER_MAIL_ID"] + "@naver.com"
    m = EmailMessage(); m["From"] = me; m["To"] = "enochou5050@gmail.com"
    m["Subject"] = f"[녹의숲 손익] {day} 매출 {tot['sale']:,.0f} 이익 {tot['profit']:,.0f}" + (" - 확인필요" if result["warn"] else "")
    m.set_content("\n".join(L))
    m.add_attachment(open(xpath, "rb").read(), maintype="application", subtype="vnd.openxmlformats-officedocument.spreadsheetml.sheet", filename=os.path.basename(xpath))
    m.add_attachment(open(jpath, "rb").read(), maintype="application", subtype="json", filename=os.path.basename(jpath))
    with smtplib.SMTP_SSL("smtp.naver.com", 465) as s2: s2.login(me, env["NAVER_MAIL_APP_PW"]); s2.send_message(m)
