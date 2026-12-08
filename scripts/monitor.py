"""쓰레드 실시간 현황 조회 (읽기 전용, 게시하지 않음).
1) 우리 계정 최근 글의 조회·좋아요·답글·리포스트 수 (threads_manage_insights 권한 필요)
2) 키워드 인기글(TOP) 첫 줄 모음 (threads_keyword_search 권한 필요)
결과는 reference/live/ 에 저장한다. 권한이 없으면 오류 메시지를 그대로 기록한다."""
import json, os, urllib.parse, urllib.request
from datetime import datetime, timezone, timedelta

API = "https://graph.threads.net/v1.0"
TOKEN = os.environ["THREADS_TOKEN"]
KST = timezone(timedelta(hours=9))
NOW = datetime.now(KST)
OUT = "reference/live"
KEYWORDS = ["쌈채소", "삼겹살 쌈", "와사비나", "고추냉이상추", "상추", "농부 직거래", "제철 채소"]


def get(path, params):
    q = urllib.parse.urlencode({**params, "access_token": TOKEN})
    try:
        with urllib.request.urlopen(f"{API}/{path}?{q}", timeout=60) as r:
            return json.load(r), None
    except urllib.error.HTTPError as e:
        return None, f"{e.code} {e.read().decode()[:300]}"
    except Exception as e:  # 네트워크 등
        return None, str(e)[:300]


def first_line(t):
    t = (t or "").strip()
    return t.split("\n")[0][:80] if t else "(텍스트 없음)"


def our_posts():
    rows, errors = [], []
    data, err = get("me/threads", {"fields": "id,text,timestamp,permalink,media_type", "limit": 30})
    if err:
        return rows, [f"내 글 목록: {err}"]
    for p in data.get("data", []):
        ins, err = get(f"{p['id']}/insights", {"metric": "views,likes,replies,reposts,quotes,shares"})
        m = {}
        if err:
            errors.append(f"인사이트 {p['id']}: {err}")
        else:
            for x in ins.get("data", []):
                v = x.get("values", [{}])[0].get("value") if x.get("values") else x.get("total_value", {}).get("value")
                m[x["name"]] = v
        rows.append({"id": p["id"], "at": p.get("timestamp"), "first_line": first_line(p.get("text")),
                     "text": (p.get("text") or "")[:400], "permalink": p.get("permalink"), "media_type": p.get("media_type"), **m})
    return rows, errors[:3]


def account():
    data, err = get("me/threads_insights", {"metric": "views,likes,replies,reposts,followers_count"})
    if err:
        return {}, f"계정 인사이트: {err}"
    out = {}
    for x in data.get("data", []):
        if x.get("total_value"):
            out[x["name"]] = x["total_value"].get("value")
        elif x.get("values"):
            out[x["name"]] = sum(v.get("value", 0) for v in x["values"])
    return out, None


def search():
    res, errors = {}, []
    for k in KEYWORDS:
        data, err = get("keyword_search", {"q": k, "search_type": "TOP",
                                            "fields": "id,text,media_type,permalink,timestamp,username"})
        if err:
            errors.append(f"검색 '{k}': {err}")
            continue
        res[k] = [{"user": p.get("username"), "at": p.get("timestamp"), "first_line": first_line(p.get("text")),
                   "media_type": p.get("media_type"), "permalink": p.get("permalink")} for p in data.get("data", [])[:15]]
    return res, errors


def main():
    os.makedirs(OUT, exist_ok=True)
    posts, perr = our_posts()
    acc, aerr = account()
    found, serr = search()
    stamp = NOW.strftime("%Y-%m-%d %H:%M KST")
    json.dump({"at": stamp, "account": acc, "posts": posts, "search": found,
               "errors": perr + ([aerr] if aerr else []) + serr},
              open(f"{OUT}/latest.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)

    L = [f"# 쓰레드 실시간 현황 ({stamp})", "", "자동 조회 결과 (scripts/monitor.py). 게시는 하지 않음.", ""]
    L += ["## 우리 계정 최근 7일", ""]
    L += [f"{k}: {v}" for k, v in acc.items()] or ["(조회 불가)"]
    L += ["", "## 우리 글 반응 (최근 30개, 조회수 순)", "", "| 게시 | 첫 줄 | 조회 | 좋아요 | 답글 | 리포스트 |", "|---|---|---|---|---|---|"]
    for r in sorted(posts, key=lambda r: -(r.get("views") or 0)):
        L.append(f"| {(r.get('at') or '')[:16]} | {r['first_line'].replace('|', '/')} | {r.get('views', '')} | "
                 f"{r.get('likes', '')} | {r.get('replies', '')} | {r.get('reposts', '')} |")
    L += ["", "## 키워드 인기글 첫 줄 (TOP 검색)", ""]
    for k, rows in found.items():
        L.append(f"### {k}")
        L += [f"{i}. @{r['user']} {r['first_line']} ({(r['at'] or '')[:10]}) {r['permalink']}" for i, r in enumerate(rows, 1)] or ["(결과 없음)"]
        L.append("")
    errs = perr + ([aerr] if aerr else []) + serr
    if errs:
        L += ["## 조회 오류 (권한 부족 등)", ""] + [f"{i}. {e}" for i, e in enumerate(errs, 1)]
    open(f"{OUT}/latest.md", "w", encoding="utf-8").write("\n".join(L) + "\n")
    print("\n".join(L[:12]))
    print("errors:", errs)


if __name__ == "__main__":
    main()
