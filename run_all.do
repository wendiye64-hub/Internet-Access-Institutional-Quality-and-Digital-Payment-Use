version 18
clear all
set more off

capture confirm file "data/findex_raw_2025.csv"
if _rc {
 display as error "Open Stata in the repository root, then run: do run_all.do"
 exit 601
}

do "multiwave_analysis.do"
do "paper_support.do"

display as result "FIN445 REPLICATION COMPLETE"
