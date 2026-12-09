# Mexico WBES 2010/2023: Business Obstacles & Firm Performance

A data analysis project examining how Mexican firms' perceptions of business-environment
obstacles — crime, corruption, informality, finance, regulation — evolved between 2010 and
2023, and whether that evolution explains which firms grew and which didn't. Built in R
using the World Bank's Enterprise Surveys (WBES) panel data for Mexico.

**Research question:** How has Mexico's business environment evolved for firms between
2010 and 2023, and does it explain which firms grew and which didn't?

View full analysis report: https://db3254.github.io/wbes-mexico-2010-2023/analysis_unweighted.html
(Work in progress - as of Dec 09,2026 4:45pm)
## Status

- ✅ **Unweighted analysis** (`R/01_unweighted_analysis.R`) — complete
- 🚧 **Survey-weighted analysis** (`R/02_weighted_analysis.R`) — in progress

The project is deliberately split into two parallel analyses on the same data: one treating
every observation equally, and one using the survey's sampling weights and stratification
(via the `survey`/`srvyr` packages) to produce nationally-representative estimates. Comparing
the two is itself part of the exercise.

## Key findings so far

- Perceived severity of **corruption** and **crime, theft & disorder** rose sharply between
  2010 and 2023 — and did so **uniformly across every sector and region**, converging to a
  similarly high level everywhere by 2023. This looks like a broad, economy-wide shift in the
  business environment rather than something concentrated in particular industries or places.
- Corruption is the single most frequently cited "biggest obstacle" in 2023 (up from a much
  smaller share in 2010); crime is a close second. Informal-sector competition, by contrast,
  fell sharply as a top complaint over the same period.
- Among the ~430 firms interviewed in **both** waves, there's **no statistically robust
  relationship** between a firm's 2010 obstacle ratings and its subsequent employment growth,
  once sector and firm size are controlled for.
- Testing whether obstacles instead predict firm **exit/attrition** (rather than growth among
  survivors) also comes up empty once the data is handled carefully (small-sample separation
  issues in the unweighted logit, and no significant effect once survey weights are applied).
- The one robust, consistent finding across every specification: **firm size** predicts both
  growth and survival — smaller firms grow faster and are less likely to exit, a well-known
  regularity in firm-dynamics research, independent of obstacle perceptions.

## Repository structure

```
.
├── R/
│   └── 01_unweighted_analysis.R   # full analysis, unweighted
│   └── 02_weighted_analysis.R     # (coming) survey-weighted version
├── data/
│   ├── raw/        # not tracked in git -- see data/raw/README.md to obtain the source file
│   └── processed/  # cleaned/derived data saved here, if any
├── docs/
│   └── variable_selection.md   # the ~45 variables used, grouped by role, with rationale
├── output/
│   └── figures/     # exported charts
└── README.md
```

## Data

This project uses the World Bank Enterprise Surveys (WBES) Mexico panel, covering firms
interviewed in both the 2010 and 2023 survey rounds (2,802 firm-wave observations total).
The raw file is **not included** in this repository — see [`data/raw/README.md`](data/raw/README.md)
for how to obtain it directly from the World Bank and where to place it.

## Reproducing the analysis

1. Clone this repo.
2. Obtain the raw data file per `data/raw/README.md`.
3. Install the required R packages:
   ```r
   install.packages(c("tidyverse", "haven", "survey", "srvyr", "janitor", "skimr", "gtsummary", "labelled"))
   ```
4. Run `R/01_unweighted_analysis.R` top to bottom from the project root.

## License

Code is released under the MIT License (see `LICENSE`). The underlying survey data belongs
to the World Bank Group and is subject to its own terms of use.
