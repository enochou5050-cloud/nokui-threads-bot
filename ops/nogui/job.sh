# 3회차 주문자동화 코드 확인 (2026-12-09)
D=/opt/nogui-order
echo "== 파일 목록"; ls -la $D; ls -la $D/* 2>/dev/null | grep -v venv | head -40
for f in $D/*.py; do echo; echo "=================== $f"; cat "$f"; done
echo "== 최근 생성 엑셀"; find $D -name '*.xlsx' -mmin -2880 | head
