"""원가표를 읽어 품목→거래처, 품절, 원가, 거래처 이메일을 만든다.
새 양식(녹의숲 원가표.xlsx): 시트 '쿠팡'·'네이버'(시트 이름 = 판매처), 시트마다 '수수료율' 칸, 시트 '거래처'(메일).
예전 양식(시트 하나)은 판매처 '공통'으로 읽는다."""
import re, json, openpyxl

STOP = {"소품", "랜덤", "모종", "씨앗", "소형", "중형", "대형", "세트", "화분", "생화"}
def short(sup):  # '한웅큼 농업법인' -> '한웅큼'
    s = re.sub(r"(농업회사법인|농업법인|영농조합법인|주식회사|\(주\)|㈜)", "", str(sup or ""))
    return re.sub(r"\s+", " ", s).strip()
def norm(s):
    return re.sub(r"[\s\[\]\(\)/,._\-·:]+", "", str(s or "")).lower()
def tokens(name):
    n = str(name or "").split("_")[0]
    n = re.sub(r"\d+(\.\d+)?\s*(ea|개|립|g|kg|cm|주|포트)\b", " ", n, flags=re.I)
    toks = [t for t in re.split(r"[\s,()\[\]/]+", n) if t and t not in STOP and not t.isdigit()]
    return [norm(t) for t in toks if norm(t)]

def num(v):
    t = re.sub(r"[^\d.\-]", "", str(v or ""))
    try: return float(t) if t not in ("", "-", ".") else 0.0
    except ValueError: return 0.0

PLATFORMS = ("쿠팡", "네이버")
def sheet_platform(title):
    if "개인" in str(title) or "수동" in str(title): return "수동"   # 개인거래 시트: 대표 직접 주문 전용(쿠팡·네이버 계산에 안 끼어듦)
    return next((p for p in PLATFORMS if p in str(title)), "공통")
def sheet_fee(rows):
    for r in rows[:5]:
        for j, c in enumerate(r):
            if c is not None and "수수료율" in str(c):
                for v in r[j + 1:]:
                    if v is None or str(v).strip() == "": continue
                    f = num(v)
                    return f / 100 if f > 1 else f
    return None

def parse(path):
    wb = openpyxl.load_workbook(path, data_only=True)
    items, emails = [], {}
    for ws in wb:
        rows = list(ws.iter_rows(values_only=True))
        plat, fee = sheet_platform(ws.title), sheet_fee(rows)
        for i, r in enumerate(rows):
            cells = [str(c).strip() if c is not None else "" for c in r]
            if "품명" in cells and "거래처명" in cells:
                ci = {k: cells.index(k) for k in cells if k}
                for r2 in rows[i + 1:]:
                    c2 = [str(c).strip() if c is not None else "" for c in r2]
                    name = c2[ci["품명"]] if ci["품명"] < len(c2) else ""
                    sup = c2[ci["거래처명"]] if ci["거래처명"] < len(c2) else ""
                    if not name or (not sup and plat != "수동"): continue
                    note = c2[ci["비고"]] if "비고" in ci and ci["비고"] < len(c2) else ""
                    kw = c2[ci["검색어"]] if "검색어" in ci and ci["검색어"] < len(c2) else ""
                    alts = [tokens(a) for a in kw.split(",")] if kw else [tokens(name)]
                    alts = [a for a in alts if a]
                    if alts:
                        g = lambda k: num(r2[ci[k]]) if k in ci and ci[k] < len(r2) else 0.0
                        items.append({"name": name, "supplier": short(sup), "soldout": "품절" in note, "alts": alts,
                                      "cost": g("원가"), "ship": g("배송비"), "box": g("박스 개당 원가"),
                                      "price": g("판매금액"), "platform": plat, "fee": fee if fee is not None else 0.10})
            elif "거래처명" in cells and any("mail" in c.lower() for c in cells):
                ni = cells.index("거래처명"); ei = next(k for k, c in enumerate(cells) if "mail" in c.lower())
                for r2 in rows[i + 1:]:
                    c2 = [str(c).strip() if c is not None else "" for c in r2]
                    if len(c2) > max(ni, ei) and c2[ni] and "@" in c2[ei]:
                        emails[short(c2[ni])] = c2[ei]
    return {"items": items, "emails": emails}

def candidates(cfg, platform=None):
    """주문 판매처 시트의 품목만. 그 판매처 시트가 아예 없으면(예전 원가표) 전체."""
    its = cfg["items"]
    if platform in PLATFORMS and any(i.get("platform") == platform for i in its):
        return [i for i in its if i.get("platform") in (platform, "공통", None)]
    return its

def _best(items, p):
    best, score = None, 0
    for it in items:
        for alt in it["alts"]:
            if all(t in p for t in alt):
                sc = sum(len(t) for t in alt)
                if sc > score: best, score = it, sc
    return best

def find(cfg, product, platform=None):
    """주문 판매처 시트에서 먼저 찾고, 없으면 다른 시트에서 찾음(발주가 멈추지 않게).
    다른 시트에서 찾은 경우 item['_fallback'] = True"""
    p = norm(product)
    own = candidates(cfg, platform)
    it = _best(own, p)
    if it: return it
    if own is not cfg["items"]:
        it = _best(cfg["items"], p)
        if it: return {**it, "_fallback": True}
    return None

def match(cfg, product, platform=None):
    it = find(cfg, product, platform)
    if not it: return "미분류", None
    return ("품절확인" if it["soldout"] else it["supplier"]), it["name"]
