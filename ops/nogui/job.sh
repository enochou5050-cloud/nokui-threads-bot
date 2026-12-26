# 67회차 쓰레드 비로그인 접속 가능 여부 확인 (읽기만) (2026-12-26 19:42)
cd /tmp
UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36"
echo "===== robots.txt"; curl -s -A "$UA" https://www.threads.com/robots.txt | head -40
for u in "https://www.threads.com/@masigguma__" "https://www.threads.com/search?q=%EC%8C%88%EC%B1%84%EC%86%8C&serp_type=default"; do
  echo "===== $u"
  curl -s -L -A "$UA" -o p.html -w "HTTP %{http_code} / %{size_download} bytes / 최종 %{url_effective}\n" "$u"
  python3 - <<'PY'
import re
s=open("p.html",encoding="utf-8",errors="ignore").read()
print("로그인 문구:", len(re.findall(r"Log in|로그인", s)))
print("like_count 수:", len(re.findall(r'"like_count":\d+', s)), "/ text 필드 수:", len(re.findall(r'"text":"', s)))
print("샘플 like:", re.findall(r'"like_count":\d+', s)[:5])
PY
done
