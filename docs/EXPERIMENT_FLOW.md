# Complete Experiment Flow

## 1. Freeze the source inputs

The repository includes the archived Global Findex country CSV and World Bank API snapshots used for the paper. `data/source_manifest.csv` records the URLs, retrieval dates, source vintages, and hashes. Reproduction uses these archived files and does not call the internet.


## 2. Convert API transport files

`multiwave_analysis.do` imports the archived CSV versions of:

- country metadata;
- WGI Rule of Law;
- internet use;
- urban population;
- PPP, real, and nominal GDP per capita.

Each source is checked for a unique `iso3`–`year` key before merging.

## 3. Select the Findex records

The script keeps national all-adult (`group == "all"`, `group2 == "all"`) records in 2014, 2017, 2021, 2022, and 2024. The outcome is `payment = 100 × g20_any`. A 2022 record remains dated 2022 but receives `wave = 2021` for the combined 2021/22 survey-round label.

The script asserts one record per economy-year and one record per economy-round.

## 4. Remove aggregates and unmatched codes

Findex codes are matched to archived official World Bank country metadata. Only rows with a metadata match and `is_aggregate == 0` are eligible. Excluded aggregate and unmatched records are exported before any further filtering.

## 5. Merge yearly covariates

Covariates are merged by exact `iso3` and actual year. Thus a Findex record dated 2022 receives 2022 WGI, internet, GDP, and urbanization values, not 2021 values.

The script creates log GDP variables only for positive GDP values and checks that internet and urban shares lie within 0–100.

## 6. Lock the main sample

A complete observation must contain payment use, WGI Rule of Law, internet use, log PPP GDP, and urbanization. An economy must contribute at least two complete rounds. No value is imputed.

The resulting locked sample is asserted to have unique economy-year and economy-round keys, no missing required fields, at least two observations per economy, 493 rows, and 142 economies. The locked sample is saved as both Stata and CSV files.

## 7. Scale and center regressors

- `net_c = internet / 10 − mean(internet / 10)`; one unit is a 10-percentage-point increase.
- `law_c = rule_law − mean(rule_law)`.

Centering changes coefficient reference points but not fitted values or model fit.

## 8. Estimate the main models on one shared sample

1. Pooled OLS with actual-year indicators and country-clustered standard errors.
2. Country fixed effects, additive internet and WGI terms.
3. Country fixed effects with the internet × WGI interaction.
4. The interaction model plus squared centered internet.

All four models use the same 493 observations. Coefficients, clustered standard errors, p-values, confidence intervals, sample sizes, and R-squared values are exported.

## 9. Run planned robustness checks

- Replace PPP GDP with constant-2015-US-dollar GDP.
- Restrict to 80 economies observed in all four rounds.
- Exclude 2024 while retaining economies with at least two earlier rounds.
- Replace actual-year effects with survey-round effects.

The script reports the changed sample sizes instead of silently comparing different samples.

## 10. Estimate marginal effects and formal tests

The internet marginal effect is calculated at the main-sample WGI 25th percentile, median, and 75th percentile. `paper_support.do` separately tests:

- the joint null that the internet main effect and interaction are both zero;
- the null that the interaction alone is zero.

The second test is the paper's moderation test.

## 11. Produce tables, figures, and audit evidence

Stata writes:

- observation-level inclusion/exclusion reasons;
- sample-flow and yearly-coverage tables;
- the locked panel and exact economy list;
- coefficient, margins, and joint-test CSVs;
- saved Stata estimates;
- the two paper figures;
- complete text logs;
- native Stata `putdocx` tables.

## 12. One-command execution order

From the repository root:

```stata
do "run_all.do"
```

`run_all.do` first executes `multiwave_analysis.do`, then `paper_support.do`, and finishes with `FIN445 REPLICATION COMPLETE` if both scripts succeed.
