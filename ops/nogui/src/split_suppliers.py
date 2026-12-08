import openpyxl, glob, os, re, json, sys
from openpyxl import Workbook
sys.path.insert(0, "/opt/nogui-order")
import pricelist as P

D = "/opt/nogui-order"
cfg = json.load(open(D + "/config.json", encoding="utf-8")) if os.path.exists(D + "/config.json") else None
# 원가표 설정이 아직 없을 때만 쓰는 기본 분류표
SOLDOUT = ["남천", "꽃치자"]
MAP = {"소현정식품": ["김치", "와사바나"], "한웅큼": ["와사비", "고추냉이", "상추", "쌈채소", "딸기", "참외", "수국"],
 "봄담은꽃": ["홍콩야자", "테이블야자", "몬스테라", "고사리", "천냥금", "아이비", "스킨답서스", "알로카시아", "커피나무",
   "핑크트리안", "사막의장미", "아데니움", "율마", "호프셀렘", "꽃기린", "호야", "페페", "산세베리아", "문샤인", "콩고",
   "로즈마리", "아스파라거스", "틸란드시아", "이오난사", "제라늄", "스파티필름", "피쉬본", "싱고니움", "나비란", "버킨", "3종세트"]}
def classify(product):
    if cfg: return P.match(cfg, product)[0]
    name = re.sub(r"\s", "", str(product or ""))
    if any(k in name for k in SOLDOUT): return "품절확인"
    for s, kws in MAP.items():
        if any(k in name for k in kws): return s
    return "미분류"

src = sorted(f for f in glob.glob(D + "/발주서_테스트_*.xlsx") if re.search(r"_\d{8}_\d{4}\.xlsx$", f))[-1]
base = src[:-5]
ws = openpyxl.load_workbook(src).active
head = [c.value for c in ws[1]]
ids = open(base + ".ids", encoding="utf-8").read().splitlines() if os.path.exists(base + ".ids") else []
out = {}
for n, r in enumerate(ws.iter_rows(min_row=2, values_only=True)):
    out.setdefault(classify(r[0]), []).append((r, ids[n] if n < len(ids) else ""))
print("분류 기준:", cfg["source"] if cfg else "기본 분류표")
for s, rs in out.items():
    wb = Workbook(); w = wb.active; w.append(head)
    for r, _ in rs: w.append(list(r))
    wb.save(f"{base}_{s}.xlsx")
    open(f"{base}_{s}.ids", "w", encoding="utf-8").write("\n".join(i for _, i in rs))
    print(s, len(rs), "줄")
