# 71회차 취소 수국 키 형식 바로잡기 (2026-12-29 16:13)
set -e
cd /opt/nogui-order
sed -i '/^768244570685455$/d' cancelled.txt
grep -q "^C28105128898226-95890814817$" cancelled.txt || echo C28105128898226-95890814817 >> cancelled.txt
tail -3 cancelled.txt
