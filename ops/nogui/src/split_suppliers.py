"""최신 발주서를 거래처별로 나누고, 같은 사람 주문을 한 박스로 묶는다.
분류: 주문 판매처(쿠팡/네이버) 시트의 원가표 품목으로 거래처를 찾음.
묶음: 같은 판매처 + 같은 거래처 + 같은 받는 분 이름 + (같은 전화번호 또는 같은 주소)면 2품목까지 한 줄.
      내품명1 = '상품 N개, 상품 N개', 내품수량1 = 1(박스). 3품목 이상은 2개씩 다음 박스.
결과: <발주서>_<거래처>.xlsx(거래처에 보낼 파일), .ids(주문 1건당 한 줄: 주문키\\t확인키),
      .rows.json(엑셀 줄마다 들어 있는 주문 목록 — 송장 입력·정산용, 개인정보 없음)"""
import openpyxl, glob, os, re, json, sys
from openpyxl import Workbook
sys.path.insert(0, "/opt/nogui-order")
import pricelist as P

D = "/opt/nogui-order"
MAX_PER_BOX = 2
cfg = json.load(open(D + "/config.json", encoding="utf-8")) if os.path.exists(D + "/config.json") else None
# 원가표 설정이 아직 없을 때만 쓰는 기본 분류표
SOLDOUT = ["남천", "꽃치자"]
MAP = {"소현정식품": ["김치", "와사바나"], "한웅큼": ["와사비", "고추냉이", "상추", "쌈채소", "딸기", "참외", "수국"],
 "봄담은꽃": ["홍콩야자", "테이블야자", "몬스테라", "고사리", "천냥금", "아이비", "스킨답서스", "알로카시아", "커피나무",
   "핑크트리안", "사막의장미", "아데니움", "율마", "호프셀렘", "꽃기린", "호야", "페페", "산세베리아", "문샤인", "콩고",
   "로즈마리", "아스파라거스", "틸란드시아", "이오난사", "제라늄", "스파티필름", "피쉬본", "싱고니움", "나비란", "버킨", "3종세트"]}
def classify(product, platform):
    if cfg: return P.match(cfg, product, platform)[0]
    name = re.sub(r"\s", "", str(product or ""))
    if any(k in name for k in SOLDOUT): return "품절확인"
    for s, kws in MAP.items():
        if any(k in name for k in kws): return s
    return "미분류"

MANUAL_SUP = {}   # ERP 수동 발주: 주문키 → 거래처
if os.path.exists(D + "/manual_orders.jsonl"):
    for _l in open(D + "/manual_orders.jsonl", encoding="utf-8"):
        try: _o = json.loads(_l); MANUAL_SUP[_o["key"]] = _o["sup"]
        except Exception: pass

def digits(s): return re.sub(r"\D", "", str(s or ""))
def nm(s): return re.sub(r"\s", "", str(s or ""))

def qty(v):
    try: return int(float(v or 1))
    except (TypeError, ValueError): return 1

def merge(rows):
    """rows: [(엑셀행, (주문키, 확인키))] -> [(엑셀행, [주문 정보...])]"""
    groups = []   # [{plat, name, phones, addrs, items:[(row, ids)]}]
    for r, ids in rows:
        plat, name, ph, ad = str(r[7] or ""), nm(r[2]), digits(r[3]), nm(r[4])
        g = next((g for g in groups if g["plat"] == plat and g["name"] == name and name
                  and ((ph and ph in g["phones"]) or (ad and ad in g["addrs"]))), None)
        if not g:
            g = {"plat": plat, "name": name, "phones": set(), "addrs": set(), "items": []}; groups.append(g)
        g["phones"].add(ph); g["addrs"].add(ad); g["items"].append((r, ids))
    out = []
    for g in groups:
        its = g["items"]
        for i in range(0, len(its), MAX_PER_BOX):
            box = its[i:i + MAX_PER_BOX]
            orders = [{"key": k, "ack": a, "product": str(r[0] or ""), "qty": qty(r[1]), "platform": str(r[7] or "")} for r, (k, a) in box]
            first = list(box[0][0])
            if len(box) > 1:
                first[0] = ", ".join(f"{o['product']} {o['qty']}개" for o in orders)
                first[1] = 1
                memos = [str(r[5]).strip() for r, _ in box if r[5] and str(r[5]).strip()]
                first[5] = " / ".join(dict.fromkeys(memos))
            out.append((first, orders))
    return out

src = sorted(f for f in glob.glob(D + "/발주서_테스트_*.xlsx") if re.search(r"_\d{8}_\d{4}\.xlsx$", f))[-1]
base = src[:-5]
ws = openpyxl.load_workbook(src).active
head = [c.value for c in ws[1]]
ids = open(base + ".ids", encoding="utf-8").read().splitlines() if os.path.exists(base + ".ids") else []
out = {}
for n, r in enumerate(ws.iter_rows(min_row=2, values_only=True)):
    k, a = (ids[n].split("\t") + [""])[:2] if n < len(ids) else ("", "")
    plat = r[7] if len(r) > 7 else ""
    sup = MANUAL_SUP.get(k) if k.startswith("M") else None
    out.setdefault(sup or classify(r[0], plat), []).append((r, (k, a)))
print("분류 기준:", cfg["source"] if cfg else "기본 분류표")
for s, rs in out.items():
    boxes = merge(rs)
    boxes.sort(key=lambda b: (str(b[0][0] or ""), str(b[0][2] or "")))   # 상품명 오름차순(같으면 받는 분 이름순) — 거래처가 보기 편하게
    wb = Workbook(); w = wb.active; w.append(head)
    for row, _ in boxes: w.append(list(row))
    wb.save(f"{base}_{s}.xlsx")
    open(f"{base}_{s}.ids", "w", encoding="utf-8").write("\n".join(f"{o['key']}\t{o['ack']}" for _, os_ in boxes for o in os_ if o["key"]))
    json.dump([os_ for _, os_ in boxes], open(f"{base}_{s}.rows.json", "w", encoding="utf-8"), ensure_ascii=False)
    nb = sum(1 for _, os_ in boxes if len(os_) > 1)
    print(s, len(rs), "건 ->", len(boxes), "줄" + (f" (묶음 {nb}줄)" if nb else ""))
