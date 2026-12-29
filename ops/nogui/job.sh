# 73회차 원가표 갱신 + 대표 직접 주문(와사비나 4kg) 출고·정산 기록 (2026-12-29 16:28)
set -e
cd /opt/nogui-order
./venv/bin/python fetch_pricelist.py | tail -8
K=M1798529000000
grep -q "\"$K\"" manual_orders.jsonl || echo "{\"key\": \"$K\", \"sup\": \"한웅큼\", \"product\": \"와사비나 4kg\", \"qty\": 1, \"price\": 27720.0, \"date\": \"20261228\", \"memo\": \"대표 직접 발주(카톡), 직접생산\"}" >> manual_orders.jsonl
grep -q "\"$K\"" shipped.jsonl || echo "{\"date\": \"20261229\", \"sup\": \"한웅큼\", \"product\": \"와사비나 4kg\", \"qty\": 1, \"platform\": \"수동\", \"key\": \"$K\", \"ack\": \"\", \"track\": \"464111241031\", \"carrier\": \"HANJIN\", \"sup_amount_track\": null}" >> shipped.jsonl
grep -q "^464111241031$" tracking_done.txt || echo 464111241031 >> tracking_done.txt
echo "===== 12/29 기록분 손익"
./venv/bin/python settle.py --date 20261229
