#!/usr/bin/env bash
# Network smoke test: runs one safe command per skill. Exit code 0 = all passed.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; S="$ROOT/skills"; W="$(mktemp -d)"; cd "$W"
fail=0
run() { name="$1"; shift; if "$@" >/dev/null 2>"$W/err"; then echo "ok    $name"; else echo "FAIL  $name"; head -3 "$W/err"; fail=1; fi; }
run navigator-resolve  python3 "$S/artha-navigator/scripts/nav.py" resolve "UTI Nifty 50 Index"
run navigator-portfolio python3 "$S/artha-navigator/scripts/nav.py" portfolio "$S/artha-navigator/holdings.example.json" --weeks 4 --benchmark nifty500
run ticker-quote       python3 "$S/artha-ticker/scripts/prices.py" quote RELIANCE INFY
run ticker-market      python3 "$S/artha-ticker/scripts/prices.py" market
run ticker-weekly      python3 "$S/artha-ticker/scripts/prices.py" weekly "$S/artha-ticker/stocks.example.json" --weeks 4 --benchmark nifty500
run analyst            python3 "$S/artha-analyst/scripts/fund.py" INFY
if python3 "$S/artha-analyst/scripts/fund.py" INFY --json 2>/dev/null | python3 -c "import json,sys; o=json.load(sys.stdin)[0]; assert o['pe'] and 5 < o['pe'] < 80, o['pe']"; then echo "ok    analyst-currency (INFY P/E is sane)"; else echo "FAIL  analyst-currency (INFY P/E out of range: USD/INR mix-up?)"; fail=1; fi
run pulse              python3 "$S/artha-pulse/scripts/news.py" INFY --days 7
run scout              python3 "$S/artha-scout/scripts/screen.py" --symbols INFY RELIANCE ITC
run xray               python3 "$S/artha-xray/scripts/overlap.py" "$S/artha-xray/example.indmoney.json" --values "$S/artha-xray/example.values.json"
run tax-gains          python3 "$S/artha-tax/scripts/tax.py" gains "$S/artha-tax/lots.example.json" --slab 30
run tax-harvest        python3 "$S/artha-tax/scripts/tax.py" harvest "$S/artha-tax/lots.example.json"
run ledger             python3 "$S/artha-ledger/scripts/parse.py" "$S/artha-ledger/alerts.example.json"
if python3 "$S/artha-ticker/scripts/prices.py" market --date 2027-01-26T11:00 | grep -q "Republic Day"; then echo "ok    ticker-2027-holidays"; else echo "FAIL  ticker-2027-holidays"; fail=1; fi
echo '[{"asset":"Sample ELSS Fund","type":"elss","buy_date":"2023-12-31","units":1,"buy_price":10,"current_price":20}]' > "$W/lots.json"
if python3 "$S/artha-tax/scripts/tax.py" lockin "$W/lots.json" --as-of 2026-12-30 | grep -q "locked until 2026-12-31"; then echo "ok    tax-month-end-lockin"; else echo "FAIL  tax-month-end-lockin"; fail=1; fi
cat > "$W/alerts.json" <<'JSON'
[{"id":"n1","date":"2026-10-02","subject":"ICICI Bank alert","text":"Rs 900 debited from your account XX4321 to Sample Person on 02-Oct-26."},
 {"id":"n2","date":"2026-10-03","subject":"Axis Bank alert","text":"INR 700 debited from A/c no. XX9999. Info: UPI/P2A/123456789012/SAMPLE PERSON"},
 {"id":"n3","date":"2026-10-04","subject":"HDFC Bank alert","text":"Rs 250 spent on credit card ending 1111 at CAFE ONE on 04-10-26."},
 {"id":"n4","date":"2026-10-04","subject":"HDFC Bank alert","text":"Rs 250 spent on credit card ending 1111 at CAFE TWO on 04-10-26."},
 {"id":"n5","date":"2026-10-04","subject":"HDFC Bank alert","text":"Rs 250 spent on credit card ending 1111 at CAFE TWO on 04-10-26."}]
JSON
if python3 "$S/artha-ledger/scripts/parse.py" "$W/alerts.json" --json | python3 -c "import json,sys; s=sys.stdin.read(); o=json.loads(s); assert 'person' not in s.lower().replace('to a person',''), 'payee name leaked'; assert (o['total'], o['txns'], o['transfers_excluded']) == (1400, 3, 700), o"; then echo "ok    ledger-privacy-and-duplicates"; else echo "FAIL  ledger-privacy-and-duplicates"; fail=1; fi
rm -rf "$W"; exit $fail
