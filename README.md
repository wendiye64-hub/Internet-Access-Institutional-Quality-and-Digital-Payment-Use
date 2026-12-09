# FIN445 Multiwave Replication Package

This repository reproduces the empirical analysis in **Internet Access, Institutional Quality and Digital Payment Use: Evidence from Four Global Findex Survey Rounds, 2014–2024**.

## Study design

- Global Findex rounds: 2014, 2017, 2021/22, and 2024
- Outcome: `g20_any`, converted to the percentage of adults aged 15+ who made or received a digital payment
- Institutional measure: World Bank WGI Rule of Law estimate, `GOV_WGI_RL.EST`
- Main explanatory variable: internet users as a percentage of the population, `IT.NET.USER.ZS`
- Controls: log GDP per capita at constant 2021 PPP and urban population share
- Final main sample: 142 economies and 493 economy-year observations
- Estimation: country fixed effects, actual-year effects, and country-clustered standard errors

## Reproduce in Stata 18

1. Download or clone the repository.
2. In Stata, change the working directory to the repository root.
3. Run:

```stata
do "run_all.do"
```

The run recreates the cleaned panel, audit files, regression estimates, marginal effects, formal tests, tables, figures, and text logs. It requires no fresh download.

An independent standard-library check can also be run with:

```text
python validate_replication.py
```

## Review the data and results

- [Sample construction](results/sample_flow.csv) shows how the 493 observations were selected.
- [Economy list](results/main_country_list.csv) identifies the 142 economies in the main panel. The [row-level audit](results/country_year_sample_audit.csv) records the inclusion and exclusion decisions.
- [Regression estimates](results/regression_coefficients.csv), [marginal effects](results/internet_margins.csv), and [joint tests](results/joint_tests.csv) provide the statistical outputs.
- [Experiment workflow](docs/EXPERIMENT_FLOW.md) explains the order of operations. The [data dictionary](docs/DATA_DICTIONARY.md) defines the panel variables, and the [replication audit](docs/REPLICATION_AUDIT.md) maps outputs to the analysis.

## Repository map

| Path | Purpose |
|---|---|
| `multiwave_analysis.do` | Cleaning, matching, sample construction, models, robustness checks, margins, and main tables |
| `paper_support.do` | Joint tests, descriptive statistics, and constant-composition trend figure |
| `run_all.do` | Runs both Stata scripts in order |
| `data/` | Archived input CSVs and source manifest |
| `data/raw/` | Original World Bank API JSON snapshots |
| `results/main_panel.dta` | Locked Stata estimation sample |
| `results/country_year_sample_audit.csv` | Observation-level inclusion and exclusion audit |
| `results/sample_flow.csv` | Sample construction counts |
| `results/regression_coefficients.csv` | Machine-readable coefficient export |
| `results/multiwave_full.log` | Full Stata cleaning and estimation log |
| `run_all.log` | Console transcript from the verified one-command reproduction run |
| `figures/` | Stata-generated paper figures |
| `docs/` | Experiment workflow, data dictionary, and replication audit |

## Key reproduced results

- Additive fixed-effects internet coefficient: 1.710 percentage points per 10-percentage-point increase in internet use, p = 0.016.
- Interaction-model internet coefficient at mean WGI: 1.979, p = 0.006.
- Internet × Rule of Law coefficient: 0.445, p = 0.410.
- Four-round balanced sample: 80 economies and 320 observations; internet coefficient 1.022, p = 0.256.

## Source integrity

`data/source_manifest.csv` records the source URLs, retrieval dates, API vintages, and SHA-256 hashes. The archived files in this repository were checked against those hashes before packaging. See `docs/REPLICATION_AUDIT.md` for the country and sample checks.

The shared logs retain the commands and statistical output. Local paths are redacted and the console transcript omits the startup license details.

The raw datasets remain subject to the terms and attribution requirements of their original World Bank sources. The repository records source links and does not claim ownership of those data.

