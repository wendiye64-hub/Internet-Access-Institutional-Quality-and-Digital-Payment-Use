version 18
clear all
set more off
set varabbrev off
capture confirm file "results/main_panel.dta"
if _rc {
 display as error "Run this do-file from the repository root after multiwave_analysis.do."
 exit 601
}
capture log close _all
log using "results/paper_support_results.log", text replace
use "results/main_panel.dta", clear
assert _N==493
estimates use "results/interaction.ster"
tempfile tests
tempname post
postfile `post' str50 hypothesis double F p_value df1 df2 using `tests', replace
test net_c c.net_c#c.law_c
post `post' ("Internet and interaction jointly zero") (r(F)) (r(p)) (r(df)) (r(df_r))
test c.net_c#c.law_c
post `post' ("Interaction zero") (r(F)) (r(p)) (r(df)) (r(df_r))
postclose `post'
preserve
use `tests', clear
export delimited using "results/joint_tests.csv", replace
list, noobs
restore
quietly summarize rule_law
display "CENTER WGI: " %12.8f r(mean)
quietly summarize internet
display "CENTER INTERNET PERCENT: " %12.8f r(mean)

putdocx clear
putdocx begin, pagesize(A4) font("Times New Roman", 10)
putdocx table desc=(6,5)
putdocx table desc(1,1)=("Variable")
putdocx table desc(1,2)=("Mean")
putdocx table desc(1,3)=("SD")
putdocx table desc(1,4)=("Minimum")
putdocx table desc(1,5)=("Maximum")
local vars payment rule_law internet ln_ppp urban
local labels `" "Digital payment use (%)" "WGI rule of law" "Internet users (%)" "Log GDPpc (constant PPP)" "Urban population (%)" "'
forvalues k=1/5 {
 local v: word `k' of `vars'
 local label: word `k' of `labels'
 local row=`k'+1
 quietly summarize `v'
 putdocx table desc(`row',1)=("`label'")
 putdocx table desc(`row',2)=(r(mean)), nformat(%9.3f)
 putdocx table desc(`row',3)=(r(sd)), nformat(%9.3f)
 putdocx table desc(`row',4)=(r(min)), nformat(%9.3f)
 putdocx table desc(`row',5)=(r(max)), nformat(%9.3f)
}
preserve
use `tests', clear
format F %9.3f
format p_value %9.4f
putdocx table tests=data(hypothesis F p_value df1 df2), varnames
putdocx save "results/paper_support_tables_stata.docx", replace
restore

preserve
keep if balanced4
assert _N==320
collapse (mean) payment internet, by(wave)
export delimited using "results/balanced_trends.csv", replace
set scheme stcolor
graph set window fontface "Times New Roman"
twoway (connected payment wave, lcolor(navy) mcolor(navy) msymbol(O)) ///
 (connected internet wave, lcolor(maroon) mcolor(maroon) msymbol(D)), ///
 xlabel(2014 "2014" 2017 "2017" 2021 "2021/22" 2024 "2024", labsize(small)) ///
 ylabel(0(20)100, labsize(small) angle(0)) ///
 xtitle("Survey round", size(small)) ytitle("Percent", size(small)) ///
 legend(order(1 "Digital payment use" 2 "Internet use") position(6) rows(1) size(small) region(lstyle(none))) ///
 graphregion(color(white)) xsize(6.4) ysize(3.8)
graph export "figures/balanced_sample_trends.png", width(3000) replace
restore
display "PAPER SUPPORT COMPLETE"
log close
