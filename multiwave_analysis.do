* FIN445: four survey rounds, actual calendar years, fixed sample regression tables.
version 18
clear all
set more off
set varabbrev off
set linesize 160
capture confirm file "data/findex_raw_2025.csv"
if _rc {
 display as error "Run this do-file from the repository root (the folder containing data/)."
 exit 601
}
capture mkdir "results"
capture mkdir "figures"
capture log close _all
log using "results/multiwave_full.log", text replace name(main)
set scheme stcolor
graph set window fontface "Times New Roman"

capture program drop emit_regression_table
program define emit_regression_table
 args tabname modelnames
 local count: word count `modelnames'
 local cols=`count'+1
 putdocx table `tabname'=(21,`cols')
 putdocx table `tabname'(1,1)=("Dependent variable: digital payments (%)")
 local terms net_c law_c c.net_c#c.law_c c.net_c#c.net_c ln_ppp urban
 local labels `" "Internet (10 pp; centered)" "Rule of law (centered)" "Internet x rule of law" "Internet squared" "Log GDP per capita" "Urban population (%)" "'
 forvalues k=1/`count' {
  local m: word `k' of `modelnames'
  estimates restore `m'
  local col=`k'+1
  local heading "(`k') `m'"
  if "`m'"=="pooled" local heading "(`k') Pooled OLS"
  if "`m'"=="additive" local heading "(`k') FE additive"
  if "`m'"=="interaction" local heading "(`k') FE interaction"
  if "`m'"=="quadratic" local heading "(`k') FE + internet squared"
  if "`m'"=="real_gdp" local heading "(`k') Real USD GDP"
  if "`m'"=="balanced" local heading "(`k') Balanced 4 rounds"
  if "`m'"=="pre2024" local heading "(`k') Exclude 2024"
  if "`m'"=="wave_fe" local heading "(`k') Wave effects"
  putdocx table `tabname'(1,`col')=("`heading'")
  forvalues j=1/6 {
   local v: word `j' of `terms'
   local label: word `j' of `labels'
   if `j'==5 & "`m'"=="real_gdp" local v ln_real
   local row=2*`j'
   putdocx table `tabname'(`row',1)=("`label'")
   capture local bval=_b[`v']
   if !_rc {
    local seval=_se[`v']
    local pval=2*ttail(e(df_r),abs(`bval'/`seval'))
    local stars ""
    if `pval'<.10 local stars "*"
    if `pval'<.05 local stars "**"
    if `pval'<.01 local stars "***"
    local bstr=strtrim(string(`bval',"%9.3f"))+"`stars'"
    local sestr="("+strtrim(string(`seval',"%9.3f"))+")"
    putdocx table `tabname'(`row',`col')=("`bstr'")
    local row=`row'+1
    putdocx table `tabname'(`row',`col')=("`sestr'")
   }
  }
  putdocx table `tabname'(14,1)=("Interaction p-value")
  capture local pint=2*ttail(e(df_r),abs(_b[c.net_c#c.law_c]/_se[c.net_c#c.law_c]))
  if !_rc putdocx table `tabname'(14,`col')=(`pint'), nformat(%9.4f)
  putdocx table `tabname'(15,1)=("Observations")
  putdocx table `tabname'(15,`col')=(e(N)), nformat(%9.0f)
  local nc=e(N_g)
  if "`m'"=="pooled" local nc=e(N_clust)
  putdocx table `tabname'(16,1)=("Economies / clusters")
  putdocx table `tabname'(16,`col')=(`nc'), nformat(%9.0f)
  putdocx table `tabname'(17,1)=("Country fixed effects")
  local fe "Yes"
  if "`m'"=="pooled" local fe "No"
  putdocx table `tabname'(17,`col')=("`fe'")
  putdocx table `tabname'(18,1)=("Time effects")
  local te "Actual year"
  if "`m'"=="wave_fe" local te "Survey round"
  putdocx table `tabname'(18,`col')=("`te'")
  putdocx table `tabname'(19,1)=("GDP measure")
  local gd "Constant PPP"
  if "`m'"=="real_gdp" local gd "Constant USD"
  putdocx table `tabname'(19,`col')=("`gd'")
  putdocx table `tabname'(20,1)=("R-squared")
  local rs=e(r2_w)
  if "`m'"=="pooled" local rs=e(r2)
  putdocx table `tabname'(20,`col')=(`rs'), nformat(%9.3f)
  putdocx table `tabname'(21,1)=("R-squared definition")
  local rt "Within"
  if "`m'"=="pooled" local rt "Overall OLS"
  putdocx table `tabname'(21,`col')=("`rt'")
 }
end

* 0. Keep this final WGI replication package separate from earlier WJP analyses.
tempfile flow mainresults
tempname flowpost resultpost

* 1. Convert official API CSV transport files to Stata merge files.
foreach v in rule_law internet urban gdp_ppp gdp_real gdp_nominal {
 import delimited "data/`v'.csv", clear varnames(1) encoding("utf-8")
 drop if missing(iso3)
 isid iso3 year
 capture confirm numeric variable `v'
 if _rc destring `v', replace
 tempfile `v'
 save ``v''
}
import delimited "data/countries.csv", clear varnames(1) encoding("utf-8")
isid iso3
tempfile countries
save `countries'

* 2. Findex national all/all rows only. Preserve actual year=2022.
import delimited "data/findex_raw_2025.csv", clear varnames(1) encoding("utf-8")
keep countrynewwb codewb year group group2 g20_any account_t_d
keep if group=="all" & group2=="all"
keep if inlist(year,2014,2017,2021,2022,2024)
rename codewb iso3
rename countrynewwb findex_country
replace iso3=strtrim(iso3)
isid iso3 year
capture confirm numeric variable g20_any
if !_rc generate double payment=100*g20_any
else {
 assert inlist(g20_any,"NA",".","") | !missing(real(g20_any))
 generate double payment=100*real(g20_any)
}
capture confirm numeric variable account_t_d
if !_rc generate double accounts=100*account_t_d
else generate double accounts=100*real(account_t_d)
assert inrange(payment,0,100) if !missing(payment)
generate int wave=year
replace wave=2021 if year==2022
isid iso3 wave
merge m:1 iso3 using `countries', keep(master match)
generate byte national=_merge==3 & is_aggregate==0
drop _merge
preserve
keep if !national
export delimited using "results/excluded_aggregates_or_unmatched_codes.csv", replace
restore

postfile `flowpost' str75 stage double observations economies using `flow', replace
foreach stage in all_rows national payment_available covariates_complete main_sample {
 if "`stage'"=="national" keep if national
 if "`stage'"=="payment_available" {
  foreach v in rule_law internet urban gdp_ppp gdp_real gdp_nominal {
   merge 1:1 iso3 year using ``v'', keep(master match) nogen
  }
  assert inrange(internet,0,100) if !missing(internet)
  assert inrange(urban,0,100) if !missing(urban)
  generate double ln_ppp=ln(gdp_ppp) if gdp_ppp>0
  generate double ln_real=ln(gdp_real) if gdp_real>0
  generate double ln_nominal=ln(gdp_nominal) if gdp_nominal>0
  generate byte complete=!missing(payment,rule_law,internet,urban,ln_ppp)
  bysort iso3: egen byte complete_waves=total(complete)
  generate byte main_sample=complete & complete_waves>=2
  generate str244 exclusion_reason=""
  foreach v in payment rule_law internet urban ln_ppp {
   replace exclusion_reason=exclusion_reason+"missing_`v'; " if missing(`v')
  }
  replace exclusion_reason=exclusion_reason+"only_one_complete_wave; " if complete & complete_waves<2
  preserve
  keep iso3 findex_country year wave payment rule_law internet urban ln_ppp ln_real complete complete_waves main_sample exclusion_reason
  export delimited using "results/country_year_sample_audit.csv", replace
  restore
  preserve
  generate byte outcome_available=!missing(payment)
  generate byte missing_payment=missing(payment)
  generate byte missing_rule_law=missing(rule_law)
  generate byte missing_internet=missing(internet)
  generate byte missing_gdp=missing(ln_ppp)
  generate byte missing_urban=missing(urban)
  generate byte one=1
  collapse (sum) national_rows=one outcome_available complete main_sample missing_payment missing_rule_law missing_internet missing_gdp missing_urban, by(year)
  export delimited using "results/sample_coverage_by_actual_year.csv", replace
  restore
  preserve
  keep if !main_sample
  export delimited using "results/excluded_country_years.csv", replace
  restore
  keep if !missing(payment)
 }
 if "`stage'"=="covariates_complete" keep if complete
 if "`stage'"=="main_sample" keep if main_sample
 tempvar idtag
 egen byte `idtag'=tag(iso3)
 quietly count if `idtag'
 local nc=r(N)
 post `flowpost' ("`stage'") (_N) (`nc')
 drop `idtag'
}
postclose `flowpost'
preserve
use `flow', clear
export delimited using "results/sample_flow.csv", replace
list, noobs abbreviate(30)
restore
isid iso3 year
isid iso3 wave
assert inlist(year,2014,2017,2021,2022,2024)
assert !missing(payment,rule_law,internet,urban,ln_ppp)
bysort iso3: assert _N>=2
encode iso3, gen(cid)
xtset cid year
quietly summarize rule_law
scalar mean_law=r(mean)
generate double law_c=rule_law-mean_law
quietly summarize internet
scalar mean_net10=r(mean)/10
generate double net_c=internet/10-mean_net10
bysort cid: generate byte n_waves=_N
generate byte balanced4=n_waves==4
label variable payment "Digital payment use (%)"
label variable net_c "Internet (10 pp; centered)"
label variable law_c "WGI rule of law (centered)"
label variable ln_ppp "Log GDPpc, PPP constant 2021 int. $"
label variable ln_real "Log GDPpc, constant 2015 USD"
label variable urban "Urban population (%)"
save "results/main_panel.dta", replace
export delimited using "results/main_panel.csv", replace
preserve
collapse (count) waves=year (min) first_year=year (max) last_year=year, by(iso3 findex_country income_group)
export delimited using "results/main_country_list.csv", replace
restore
preserve
contract wave year, freq(observations)
export delimited using "results/main_observations_by_wave_and_year.csv", replace
restore
preserve
contract year income_group, freq(observations)
export delimited using "results/main_coverage_by_income.csv", replace
restore
xtdescribe
xtsum payment rule_law internet ln_ppp urban

* 3. Shared-sample regression sequence. No model-specific complete-case deletion is allowed.
local lockedN=_N
tempvar ctag
egen byte `ctag'=tag(cid)
quietly count if `ctag'
local lockedCountries=r(N)
drop `ctag'
postfile `resultpost' str28 model str48 term double coefficient cluster_se p_value ci_lower ci_upper n_obs n_countries r_squared using `mainresults', replace
local xvars "c.net_c c.law_c ln_ppp urban"
regress payment `xvars' i.year, vce(cluster cid)
assert e(N)==`lockedN'
estimates store pooled
xtreg payment `xvars' i.year, fe vce(cluster cid)
assert e(N)==`lockedN'
estimates store additive
xtreg payment c.net_c##c.law_c ln_ppp urban i.year, fe vce(cluster cid)
assert e(N)==`lockedN'
estimates store interaction
xtreg payment c.net_c##c.law_c c.net_c#c.net_c ln_ppp urban i.year, fe vce(cluster cid)
assert e(N)==`lockedN'
estimates store quadratic
foreach m in pooled additive interaction quadratic {
 estimates restore `m'
 estimates save "results/`m'.ster", replace
 local rs=e(r2_w)
 if "`m'"=="pooled" local rs=e(r2)
 foreach term in net_c law_c c.net_c#c.law_c c.net_c#c.net_c ln_ppp urban {
  capture scalar task_beta=_b[`term']
  if !_rc {
   scalar task_se=_se[`term']
   scalar task_crit=invttail(e(df_r),.025)
   post `resultpost' ("`m'") ("`term'") (scalar(task_beta)) (scalar(task_se)) (2*ttail(e(df_r),abs(scalar(task_beta)/scalar(task_se)))) (scalar(task_beta)-scalar(task_crit)*scalar(task_se)) (scalar(task_beta)+scalar(task_crit)*scalar(task_se)) (e(N)) (`lockedCountries') (`rs')
  }
 }
}

* 4. Planned robustness models. Sample sizes are reported explicitly for subsets.
count if missing(ln_real)
assert r(N)==0
xtreg payment c.net_c##c.law_c ln_real urban i.year, fe vce(cluster cid)
estimates store real_gdp
xtreg payment c.net_c##c.law_c ln_ppp urban i.year if balanced4, fe vce(cluster cid)
estimates store balanced
bysort cid: egen byte n_pre=total(year<2024)
xtreg payment c.net_c##c.law_c ln_ppp urban i.year if year<2024 & n_pre>=2, fe vce(cluster cid)
estimates store pre2024
xtreg payment c.net_c##c.law_c ln_ppp urban i.wave, fe vce(cluster cid)
assert e(N)==`lockedN'
estimates store wave_fe
foreach m in real_gdp balanced pre2024 wave_fe {
 estimates restore `m'
 estimates save "results/`m'.ster", replace
 foreach term in net_c law_c c.net_c#c.law_c ln_ppp ln_real urban {
  capture scalar task_beta=_b[`term']
  if !_rc {
   scalar task_se=_se[`term']
   scalar task_crit=invttail(e(df_r),.025)
   post `resultpost' ("`m'") ("`term'") (scalar(task_beta)) (scalar(task_se)) (2*ttail(e(df_r),abs(scalar(task_beta)/scalar(task_se)))) (scalar(task_beta)-scalar(task_crit)*scalar(task_se)) (scalar(task_beta)+scalar(task_crit)*scalar(task_se)) (e(N)) (e(N_g)) (e(r2_w))
  }
 }
}
postclose `resultpost'
preserve
use `mainresults', clear
export delimited using "results/regression_coefficients.csv", replace
list model coefficient cluster_se p_value n_obs n_countries if term=="c.net_c#c.law_c", noobs
restore

* 5. Marginal effects at preselected WGI percentiles; derivative is per 10 pp internet.
quietly summarize rule_law, detail
local p25=r(p25)
local p50=r(p50)
local p75=r(p75)
local c25=`p25'-mean_law
local c50=`p50'-mean_law
local c75=`p75'-mean_law
estimates restore interaction
margins, dydx(net_c) at(law_c=(`c25' `c50' `c75')) saving("results/internet_margins.dta", replace)
marginsplot, recast(scatter) recastci(rcap) yline(0, lcolor(gs10)) ///
 xlabel(`c25' "Low (P25)" `c50' "Median (P50)" `c75' "High (P75)", labsize(small)) ///
 xtitle("WGI rule-of-law level", size(small)) ///
 ytitle("Digital payment difference per 10 pp internet", size(small)) ///
 title("") xscale(range(`=`c25'-.22' `=`c75'+.22')) ///
 graphregion(color(white)) xsize(6.4) ysize(4.0)
graph export "figures/internet_marginal_effects.png", width(3000) replace
preserve
use "results/internet_margins.dta", clear
export delimited using "results/internet_margins.csv", replace
restore

* 6. Standard regression tables, produced directly in Stata.
putdocx clear
putdocx begin, pagesize(A4) font("Times New Roman", 10)
putdocx paragraph, style(Title)
putdocx text ("Institutional Quality, Internet Access and Digital Payment Use")
putdocx paragraph
putdocx text ("Four survey rounds (2014, 2017, 2021/22, 2024). Actual-calendar-year matching. Main sample: `lockedCountries' economies and `lockedN' economy-year observations. Stata 18/MP.")
putdocx paragraph, style(Heading1)
putdocx text ("Table 1. Sample construction and yearly coverage")
preserve
use `flow', clear
putdocx table flow=data(stage observations economies), varnames
import delimited "results/sample_coverage_by_actual_year.csv", clear
putdocx table coverage=data(year national_rows outcome_available complete main_sample), varnames
restore
putdocx paragraph
putdocx text ("The main sample requires only payment use, WGI rule of law, internet use, PPP GDP and urbanization, with at least two complete waves per economy. Aggregates are removed. A 2022 record remains a 2022 observation, belonging to the 2021/22 round. No missing-value imputation. Legacy WJP samples (70-country panel; 84-country cross-section) are separate archived analyses, not the new sample.")
putdocx paragraph, style(Heading1)
putdocx text ("Table 2. Main-sample descriptive statistics")
dtable payment rule_law internet ln_ppp urban, continuous(, statistics(mean sd min max))
collect style putdocx, layout(autofitcontents)
putdocx collect
putdocx paragraph
putdocx text ("Internet and institutional scores are mean-centered in the regressions; internet is divided by 10. WGI governance-estimate units differ from WJP 0-1 scores. Descriptives use the original scales. Economies are equally weighted within each observed survey year.")
putdocx pagebreak
putdocx paragraph, style(Heading1)
putdocx text ("Table 3. Main regressions on one locked sample")
emit_regression_table main "pooled additive interaction quadratic"
putdocx paragraph
putdocx text ("Country-clustered standard errors in parentheses. *** p<0.01, ** p<0.05, * p<0.10. All four columns use `lockedN' observations from `lockedCountries' economies. Intercepts and year coefficients are omitted. Main coefficients refer to the sample-mean value of the interacting variable. GDP is logged PPP at constant 2021 international dollars.")
putdocx paragraph, style(Heading1)
putdocx text ("Table 4. Internet marginal effects at WGI percentiles")
preserve
use "results/internet_margins.dta", clear
generate str16 institutional_level=""
replace institutional_level="Low (P25)" in 1
replace institutional_level="Median (P50)" in 2
replace institutional_level="High (P75)" in 3
generate double wgi_level=.
replace wgi_level=`p25' in 1
replace wgi_level=`p50' in 2
replace wgi_level=`p75' in 3
format wgi_level _margin _se_margin _ci_lb _ci_ub %9.3f
format _pvalue %9.4f
putdocx table margins=data(institutional_level wgi_level _margin _se_margin _pvalue _ci_lb _ci_ub), varnames
putdocx table margins(1,1)=("Institutional level")
putdocx table margins(1,2)=("WGI score")
putdocx table margins(1,3)=("Marginal effect")
putdocx table margins(1,4)=("Cluster SE")
putdocx table margins(1,5)=("p-value")
putdocx table margins(1,6)=("95% CI low")
putdocx table margins(1,7)=("95% CI high")
restore
putdocx paragraph
putdocx text ("Effects are digital-payment percentage points per 10-percentage-point increase in internet use, calculated from the interaction fixed-effects model. Confidence intervals use the country-clustered covariance matrix.")
putdocx paragraph, halign(center)
putdocx image "figures/internet_marginal_effects.png", width(6)
putdocx pagebreak
putdocx paragraph, style(Heading1)
putdocx text ("Table 5. Planned robustness regressions")
emit_regression_table robustness "interaction real_gdp balanced pre2024 wave_fe"
putdocx paragraph
putdocx text ("Country-clustered standard errors in parentheses. *** p<0.01, ** p<0.05, * p<0.10. Each subsample retains economies with at least two observed rounds. Subsample columns deliberately have different counts, shown in the table. GDP PPP and real-USD series may differ mainly by country constants; this is a measurement check, not independent replication.")
putdocx paragraph, style(Heading1)
putdocx text ("Sources and reproduction")
putdocx paragraph
putdocx text ("Global Findex 2025 archived country CSV: https://www.worldbank.org/en/publication/globalfindex/download-data . WGI governance estimate: GOV_WGI_RL.EST, source 3, 2026-09-25 API vintage. WDI: IT.NET.USER.ZS, SP.URB.TOTL.IN.ZS, NY.GDP.PCAP.PP.KD and NY.GDP.PCAP.KD, 2026-11-11 API vintage. The source manifest records URLs, retrieval date and SHA256 hashes. The do-file creates all audits, estimates, figures and tables in local Stata 18.")
putdocx save "Multiwave_Regression_Tables_Stata.docx", replace
display "MAIN SAMPLE: `lockedCountries' economies; `lockedN' observations"
display "MULTIWAVE ANALYSIS COMPLETE"
log close main
