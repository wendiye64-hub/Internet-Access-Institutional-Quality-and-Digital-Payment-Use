# Replication Audit

## Version-identification rule

The final paper itself defines the canonical analysis: four Findex rounds, WGI Rule of Law, 142 economies, 493 observations, actual-year matching, and GDP/urbanization controls. Files from older WJP, two-wave, cross-sectional, or alternative-control projects were excluded from this package.

## Independent checks completed before packaging

- 493 rows and 142 unique economy codes.
- Observation years are 2014, 2017, 2021, 2022, and 2024.
- No duplicate economy-year rows.
- Every included code is a three-letter code found in the archived World Bank country metadata.
- No included row is marked as a regional, income-group, or world aggregate.
- Every economy has at least two complete observations.
- No missing values in payment use, rule of law, internet use, log PPP GDP, or urbanization.
- Payment, internet, and urban percentages are all within 0–100.
- All nine archived source-file hashes match `data/source_manifest.csv`.

## Clean-directory reproduction check

The portable package was rerun from its new directory with local Stata 18/MP by executing `do "run_all.do"`. The run reached all three completion markers and reproduced the 142-economy, 493-observation sample. The sample-flow, yearly-coverage, country-list, locked-panel, regression-coefficient, marginal-effect, and joint-test CSVs are byte-for-byte identical to the canonical final files. The balanced-trend CSV differs only in the final floating-point digits of two means (less than `3 × 10^-14`), with no displayed or substantive change.

## Sample flow

| Stage | Observations | Codes/economies |
|---|---:|---:|
| Selected Findex records, including aggregates | 616 | 171 |
| Matched national economies | 564 | 158 |
| Digital-payment outcome available | 522 | 158 |
| All required covariates complete | 504 | 153 |
| At least two complete rounds: main sample | 493 | 142 |

## Excluded non-national or unmatched codes

Twelve regional/income/world aggregate codes are excluded: `EAP`, `ECA`, `HIC`, `LAC`, `LIC`, `LMC`, `LMY`, `MNA`, `SAS`, `SSA`, `UMC`, and `WLD`. `TWN` is recorded separately as unmatched to the official country metadata. The underlying excluded records remain visible in `results/excluded_aggregates_or_unmatched_codes.csv`.

## Paper-to-output crosswalk

| Paper item | Reproduction file |
|---|---|
| Table 1a sample construction | `results/sample_flow.csv` |
| Table 1b yearly coverage | `results/sample_coverage_by_actual_year.csv` |
| Table 2 descriptives | `paper_support.do` and `results/paper_support_results.log` |
| Table 3 main regressions | `results/regression_coefficients.csv` and saved `.ster` files |
| Table 4 marginal effects | `results/internet_margins.csv` |
| Table 5 robustness models | `results/regression_coefficients.csv` and saved `.ster` files |
| Figure 1 balanced trends | `results/balanced_trends.csv` and `figures/balanced_sample_trends.png` |
| Figure 2 marginal effects | `results/internet_margins.dta` and `figures/internet_marginal_effects.png` |
| Appendix joint tests | `results/joint_tests.csv` |

## Important interpretation safeguard

Positive marginal effects at low, median, and high WGI levels do not prove that the effects differ across institutional levels. The moderation test is the interaction coefficient, whose p-value is 0.410 in the main specification.
