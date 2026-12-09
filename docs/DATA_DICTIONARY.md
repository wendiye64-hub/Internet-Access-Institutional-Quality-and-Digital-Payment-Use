# Data Dictionary

The locked estimation files are `results/main_panel.dta` and `results/main_panel.csv`. Each row is one economy and actual observation year.

| Variable | Meaning |
|---|---|
| `iso3` | Three-letter economy code |
| `findex_country` | Economy name in the Findex file |
| `year` | Actual observation year; 2022 remains 2022 |
| `wave` | Survey-round label; 2022 is grouped into the 2021/22 round (`wave = 2021`) |
| `g20_any` | Original Findex share making or receiving a digital payment |
| `payment` | `100 × g20_any`, in percentage points |
| `rule_law` | WGI Rule of Law governance estimate |
| `internet` | Internet users, percent of total population |
| `urban` | Urban population, percent of total population |
| `gdp_ppp` | GDP per capita, PPP, constant 2021 international dollars |
| `gdp_real` | GDP per capita, constant 2015 US dollars; robustness measure |
| `ln_ppp` | Natural log of `gdp_ppp` |
| `ln_real` | Natural log of `gdp_real` |
| `law_c` | Rule of law centered at the main-sample mean |
| `net_c` | Internet divided by 10 and centered at the main-sample mean |
| `complete_waves` | Number of complete survey rounds for the economy |
| `main_sample` | Indicator for the locked main sample |
| `balanced4` | Indicator for economies observed in all four survey rounds |
| `income_group` | World Bank income group from the archived country metadata |

Variables retained for provenance but not used to select or estimate the main models include account ownership and nominal GDP fields.
