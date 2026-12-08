# Raw data

This folder is where the raw Mexico World Bank Enterprise Surveys (WBES) panel file goes.
It is **not tracked in this repository** (see `.gitignore`) — the file itself needs to be
obtained directly from the WB Enterprise Surveys website.

## How to get the file

1. Go to the World Bank Enterprise Surveys portal: https://www.enterprisesurveys.org. Create an account if you have not.
2. Use the survey data/microdata download tool to request the **Mexico** panel file
   covering the **2010 and 2023** survey rounds.
3. Download the Stata (`.dta`) version and place it here as:

   ```
   data/raw/Mexico_2010_2023.dta
   ```

4. Update the file path at the top of each script in `R/` to point to wherever you saved it.

## A note on encoding

This file was originally created in Stata on Windows, and some of its value labels
(e.g., "Don't know") contain typographic characters stored in Windows-1252 encoding
rather than UTF-8. If you read it with the default `haven::read_dta()`, you may hit
an "invalid multibyte string" error from RStudio's `View()`/data viewer. Read it with
the encoding specified explicitly to avoid this:

```r
wbesmex <- read_dta("data/raw/Mexico_2010_2023.dta", encoding = "windows-1252")
```

## Citation

World Bank Group, *Enterprise Surveys*, Mexico (2010, 2023). https://www.enterprisesurveys.org
