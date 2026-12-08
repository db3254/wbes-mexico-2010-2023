# Variable Selection — Mexico WBES 2010–2023: Business Obstacles & Firm Performance

**Research question:** How have Mexican firms' perceptions of business-environment obstacles
(crime, corruption, informality, finance, regulation, etc.) changed between 2010 and 2023,
and does that evolution relate to firm-level employment/sales growth — overall and for the
434 firms interviewed in both waves?

All variables below are **common to both waves** (no `_2010_`/`_2023_` prefix) unless noted,
which is what makes a 2010-vs-2023 comparison possible at all.

## A. Identifiers & panel structure
| Variable | Label | Notes |
|---|---|---|
| `idstd` | Web std firm ID | unique row ID |
| `panelid` | Cross-wave panel ID | links the same firm across 2010/2023 |
| `id2010`, `id2023` | Wave-specific survey IDs | |
| `year` | Survey year (2010/2023) | |
| `panel` | Which wave(s) this firm appears in | "2010", "2023", or "2010,2023" |
| `eligibility2023` | Panel attrition/eligibility reason | firms that exited the panel (bankrupt, moved, refused) — relevant if attrition is non-random w.r.t. obstacles |

## B. Sample design / stratification / weights
| Variable | Label | Notes |
|---|---|---|
| `a4a` | Sector (8 cat.) | Food, Textiles, Garments, Other Mfg, Construction, Retail, Hotels, Other Services |
| `a6a` | Size (4 cat.) | Small/Medium/Large/Extra Large |
| `a3a` | Region (5 cat.) | North, Central North, Central, Mexico City, South |
| `a3` | Locality size (4 cat.) | urban/rural proxy |
| `strata` | Sampling stratum | |
| `_2023_wstrict/wmedian/wweak` | 2023 sampling weights | for representative 2023 cross-section estimates |
| `_2010_w_weak_panadj`, `w_median_panadj`, `w_strict_panadj` | 2010 weights adjusted for panel eligibility | for panel-only estimates |

## C. Firm characteristics (controls)
| Variable | Label | Notes |
|---|---|---|
| `b1` | Legal status | sole proprietorship vs. corporation etc. |
| `a7` | Part of multi-establishment firm? | |
| `b2a`–`b2d` | Ownership shares (domestic/foreign/govt/other %) | |
| `b4`, `b4a` | Any female owners? / % female-owned | 2023 only has `_2023_b4a`; `b4` is common |
| `b7`, `b7a` | Top manager's sector experience (yrs) / is manager female? | |
| `b5` | Year establishment began operations | → firm age |
| `b8` | Has internationally recognized quality certification? | formalization/upgrading proxy |

## D. Outcome variables (performance)
| Variable | Label | Notes |
|---|---|---|
| `l1` | Full-time employees, end of last FY | **primary growth outcome** — compare 2010 vs 2023 value for panel firms |
| `l2` | Full-time employees, 3 FYs ago | within-wave growth check |
| `d2` | Total annual sales (nominal, local currency) | needs CPI deflation before any 2010↔2023 comparison (peso inflation ~90%+ over the period) — flag for cleaning stage |
| `n2a` | Total labor cost, last FY | |
| `l10` | Formal training programs offered? | secondary outcome (firm upgrading) |

## E. Core obstacle-perception variables (0–4 Likert: No → Very severe obstacle)
The heart of the analysis — all directly comparable 2010 vs 2023:

| Variable | Obstacle |
|---|---|
| `c30a` | Electricity |
| `d30a` | Transport |
| `d30b` | Customs and trade regulations |
| `e30` | Practices of competitors in the informal sector |
| `g30a` | Access to land |
| `h30` | Courts |
| `i30` | **Crime, theft and disorder** |
| `j30a` | Tax rates |
| `j30b` | Tax administration |
| `j30c` | Business licensing and permits |
| `j30e` | Political instability |
| `j30f` | **Corruption** |
| `k30` | Access to finance |
| `l30a` | Labor regulations |
| `l30b` | Inadequately educated workforce |
| `m1a` | **Single biggest obstacle** (categorical, 15 options) — headline "what matters most" indicator |

## F. Supporting / mechanism variables
| Variable | Label | Notes |
|---|---|---|
| `e11` | Competes against unregistered/informal firms? (Y/N) | complements `e30` |
| `j3` | Inspected by tax officials in last 12 months? (Y/N) | |
| `j7a`, `j7b` | Informal payments (% of sales / amount) | corruption intensity, heavy missingness expected |
| `k21` | Financial statements externally audited? (Y/N) | formality proxy |
| `d3b`, `d3c` | % sales from indirect / direct exports | optional — nearshoring/trade-exposure angle |
| `d12a`, `d12b` | % inputs domestic / foreign origin | optional — supply-chain angle |

## Excluded for now (candidates for a later extension)
- 2023-only modules: e-payments (`_2023_k33`–`k40`), extreme-weather damage (`_2023_ge3`, `ge3a`), SOE competition (`_2023_e34`, `e35`) — no 2010 counterpart, so no before/after story; could support a standalone "2023 snapshot" piece later.
- 2010-only crime-cost variables (`_2010_i1`–`i4b`: security spending, theft losses) — not comparable to 2023, but useful as a robustness check validating that `i30` perceptions track actual costs in the 2010 cross-section.

## Analytic samples
- **Full repeated cross-section** (1,480 obs in 2010 + 1,322 in 2023, weighted): obstacle-perception trends overall and by sector/size/region.
- **Panel subsample** (434 firms, 868 obs): firm-level before/after — does a firm's obstacle rating and performance move together over the 2010→2023 window.
