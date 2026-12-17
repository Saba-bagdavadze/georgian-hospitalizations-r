# Georgian hospitalizations: length of stay and in-hospital mortality

Analysis in R of 1,000 de-identified hospital admissions from Georgia.

**Course project, 2023 (Biostatistics, TMA). Code rebuilt and published December 2026.**
Originally done for the Biostatistics & Scientific Reporting course at Tbilisi Medical Academy.

**Full report on RPubs:** https://rpubs.com/SabaBagdavadze/georgian-hospitalizations-los-mortality

## Questions
1. How long do patients stay, and how does it differ by case type and diagnosis?
2. Among emergency admissions, which factors are linked to in-hospital death?

## Data
`data/raw/Hospitalization_en.csv`: one row per admission with age, sex, region,
length of stay, admission type, case type, outcome and main ICD-10 code. The data
is de-identified (no names, ID numbers, dates or addresses) and was translated from
Georgian into English. Sex was coded 1/2; all pregnancy (ICD-10 chapter O) codes are 2,
which confirms 2 = Female.

The raw data file is not included in this repository. It is available from the author on request.

## Methods
- **Cleaning:** renamed and recoded variables, grouped ICD-10 codes into chapters.
- **Quality checks:** missing values, duplicate IDs, value ranges, sex coding.
  Stays over 365 days, or over 60 days outside psychiatry, are flagged and kept;
  the length-of-stay test is repeated without them.
- **Length of stay:** medians and IQR by group; Wilcoxon rank-sum test, emergency vs planned.
- **Mortality:** no planned admission died (complete separation), so the logistic
  regression (age per 10 years, sex, ambulance arrival) is fitted in emergency admissions only.

## Key results
- Emergency patients stayed longer than planned patients (median 5 vs 1 days,
  Wilcoxon p < 0.001). Removing the flagged long stays did not change this.
- All 35 deaths were emergency admissions.
- Among emergency admissions, the odds of death rose with age
  (OR 1.86 per 10 years, 95% CI 1.48 to 2.42) and were higher after ambulance arrival
  (OR 2.96, 95% CI 1.31 to 7.59). Sex showed no clear association
  (OR 1.27, 95% CI 0.61 to 2.75).

![Length of stay by ICD-10 chapter](output/los_by_icd_chapter.png)
![Odds ratios for in-hospital death](output/mortality_or.png)

## Limitations
- Only 35 deaths, so the model has few predictors and wide confidence intervals.
- No information on severity, comorbidities or dates, so ambulance arrival
  likely stands in for how sick the patient was.

## Repository layout
| File | What it does |
|---|---|
| `01_clean_and_check.R` | Load, recode and run data-quality checks; saves `output/hosp_clean.rds` |
| `02_describe_and_los.R` | Table 1 and length-of-stay summaries and tests |
| `03_model_and_figures.R` | Logistic regression and figures |
| `run_all.R` | Runs the three scripts in order |
| `hospitalization_report.Rmd` | The R Markdown report published on RPubs |
| `output/` | Tables (CSV, HTML) and figures (PNG) |

## How to run
Open `georgian-hospitalizations-r.Rproj` in RStudio and run `source("run_all.R")`,
or run the scripts in order. To rebuild the report, knit `hospitalization_report.Rmd`.

Requires: tidyverse, here, gtsummary, gt, broom.
