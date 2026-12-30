libname d '';

/***** Data Preparation *****/

data mortgage;
set d.mortgage2;
run;

proc means mean median mode std p1 p99 min max maxdec=4; 
var  mat_time balance_time LTV_time interest_rate_time balance_orig_time interest_rate_orig_time FICO_orig_time LTV_orig_time;
run;

data mortgage2;
set mortgage;
if balance_orig_time>0;
if balance_time > 975000 then balance_time = 975000;
if LTV_time > 137.568 then LTV_time = 137.568;
if interest_rate_time > 12 then interest_rate_time = 12;
if balance_orig_time > 1000000 then balance_orig_time = 1000000;
if LTV_orig_time > 100 then LTV_orig_time = 100;

run;

data d.mortgage2;
set mortgage2;
run;

ods graphics on;
proc univariate data=mortgage2;
	var mat_time balance_time LTV_time interest_rate_time balance_orig_time interest_rate_orig_time FICO_orig_time LTV_orig_time;
	histogram mat_time balance_time LTV_time interest_rate_time balance_orig_time interest_rate_orig_time FICO_orig_time LTV_orig_time;
run;
ods graphics off;

proc freq data=mortgage2;
	tables REtype_CO_orig_time;
	tables REtype_PU_orig_time;
	tables REtype_SF_orig_time;
	tables investor_orig_time;
run;
