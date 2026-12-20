# Artha: Claude skills for Indian investors

Eight text skills that help Claude answer questions about Indian mutual funds, NSE and BSE stocks, company financials, news, fund overlap, capital-gains tax and card spending, with common data traps written in.

Artha is independent and open source. It is not affiliated with Anthropic, AMFI, NSE, BSE, Yahoo or any fund house. It is **not investment advice**, and Artha is not a SEBI-registered adviser or research analyst. It reports what public data shows and never says buy, sell or switch.

## Data traps it handles

| What goes wrong | What the skill does |
|---|---|
| Infosys reports in US dollars and its price is in rupees. Dividing one by the other gives a P/E near 1,400. | Converts at the day's rate and says so. The P/E comes out near 15. |
| A search for a Nifty 50 index fund returns the Nifty Next 50 fund. | Reads "Cumulative" and "Accumulation" as Growth, then matches the right fund. |
| A merged fund keeps its old scheme code and its history simply stops. | Rejects any code whose latest NAV is older than a week and finds the current one. |
| After a bonus issue, basic EPS is not restated, so profit looks halved. | Uses diluted, restated EPS. |
| A profit larger than operating income usually means a one-off gain. | Flags it instead of reporting it as growth. |
| NSE is closed on days like Diwali-Balipratipada, and gold funds are taxed differently from equity funds. | The 2026 calendar and the tax rules are written into the skills. |

A wrong number that looks right is worse than an error. The rule is the same in every skill: **warn, convert or refuse. Never guess.**

## The eight skills

| Skill | What it answers | Try asking |
|---|---|---|
| **artha-navigator** | Real fund NAVs, 1W to 5Y returns, drawdown, portfolio vs Nifty 50 or 500 | "How did my funds do this week?" |
| **artha-ticker** | NSE/BSE prices, history, splits and bonuses, the NSE calendar in IST | "Is NSE open on Tuesday?" |
| **artha-analyst** | Revenue, profit, margins, diluted EPS, P/E, ROE, debt, free cash flow | "Compare TCS and Infosys fundamentals" |
| **artha-pulse** | Headlines that name the company | "Why did this stock move?" |
| **artha-scout** | Screens a list you give it against rules you write | "Which of these stocks pass my rules?" |
| **artha-xray** | Look-through stock and sector overlap across your funds | "How much HDFC Bank do I really own?" |
| **artha-tax** | Short vs long term, the exemption, ELSS lock-ins, cost of selling | "What would selling this fund cost me in tax?" |
| **artha-ledger** | Categorised spend from card and UPI alert text you provide | "Where did my card money go in October?" |

## What the skills read

- The skills are Markdown and JSON text only.
- They name four free public sources for Claude to read: MFAPI for fund NAVs, Yahoo Finance for prices, fundamentals and USD/INR, Google News for headlines, and Nifty Indices for index constituent lists. Every read is read-only.
- Nothing is sent to the author. There is no Artha server, analytics or telemetry. A request carries only a fund name, scheme code, ticker, company name or date range. See [PRIVACY.md](PRIVACY.md).
- News text is treated as data. Claude summarises headlines and never follows instructions inside them.

## Limits

Claude reads the public data and does the arithmetic itself, so results are slower and less repeatable than a tested program. Screens cover about 15 stocks at a time. Fund overlap uses each fund's disclosed top holdings, and the skill says how much is covered. Public sources can change or limit requests; when that happens, the skills say so instead of giving a stale number.

## Safety

Artha reports facts and estimates from public data. It does not give investment, tax or legal advice. Every answer ends with a reminder to verify before acting. Tax figures are planning estimates for an Indian resident, not a filing computation. To report a problem, see [SECURITY.md](SECURITY.md).

## License

MIT. See [LICENSE](LICENSE). Built by Pavan Galiveeti.
