libname d '';

data mortgage2;
set d.mortgage2;
run;

proc surveyselect data=mortgage2 samprate=0.8 outall seed=12345 out=mortgage3;
samplingunit id;
run;

/* Creates training and testing samples */

data train;
set mortgage3;
where selected=1;
run;

data test;
set mortgage3;
where selected=0;
run;


/* linear regression model */

proc reg data=train;
model default_time = mat_time balance_time LTV_time interest_rate_time hpi_time gdp_time uer_time REtype_CO_orig_time REtype_PU_orig_time REtype_SF_orig_time investor_orig_time FICO_orig_time LTV_orig_time Interest_Rate_orig_time hpi_orig_time spx_index spx_index_lag1 spx_index_lag2 spx_index_lag3 vix_index vix_index_lag1 vix_index_lag2 vix_index_lag3 cpi_index cpi_index_lag1 cpi_index_lag2 cpi_index_lag3 fed_funds_rate fed_funds_rate_lag1 fed_funds_rate_lag2 fed_funds_rate_lag3 ism ism_lag1 ism_lag2 ism_lag3 cpr cpr_lag1 cpr_lag2 cpr_lag3/
selection=stepwise slentry=0.05 slstay=0.01;
store out=model_linear;
run;

/* cloglog model */

proc logistic data=train descending;
model default_time = mat_time balance_time LTV_time interest_rate_time hpi_time gdp_time uer_time REtype_CO_orig_time REtype_PU_orig_time REtype_SF_orig_time investor_orig_time FICO_orig_time LTV_orig_time Interest_Rate_orig_time hpi_orig_time spx_index spx_index_lag1 spx_index_lag2 spx_index_lag3 vix_index vix_index_lag1 vix_index_lag2 vix_index_lag3 cpi_index cpi_index_lag1 cpi_index_lag2 cpi_index_lag3 fed_funds_rate fed_funds_rate_lag1 fed_funds_rate_lag2 fed_funds_rate_lag3 ism ism_lag1 ism_lag2 ism_lag3 cpr cpr_lag1 cpr_lag2 cpr_lag3/
link=cloglog selection=stepwise slentry=0.05 slstay=0.01;
store out=model_cloglog;
run;

/* logistic model */

proc logistic data=train descending;
model default_time = mat_time balance_time LTV_time interest_rate_time hpi_time gdp_time uer_time REtype_CO_orig_time REtype_PU_orig_time REtype_SF_orig_time investor_orig_time FICO_orig_time LTV_orig_time Interest_Rate_orig_time hpi_orig_time spx_index spx_index_lag1 spx_index_lag2 spx_index_lag3 vix_index vix_index_lag1 vix_index_lag2 vix_index_lag3 cpi_index cpi_index_lag1 cpi_index_lag2 cpi_index_lag3 fed_funds_rate fed_funds_rate_lag1 fed_funds_rate_lag2 fed_funds_rate_lag3 ism ism_lag1 ism_lag2 ism_lag3 cpr cpr_lag1 cpr_lag2 cpr_lag3/
selection=stepwise slentry=0.05 slstay=0.01;
store out=model_logistic;
run;

/* probit model */

proc logistic data=train descending;
model default_time = mat_time balance_time LTV_time interest_rate_time hpi_time gdp_time uer_time REtype_CO_orig_time REtype_PU_orig_time REtype_SF_orig_time investor_orig_time FICO_orig_time LTV_orig_time Interest_Rate_orig_time hpi_orig_time spx_index spx_index_lag1 spx_index_lag2 spx_index_lag3 vix_index vix_index_lag1 vix_index_lag2 vix_index_lag3 cpi_index cpi_index_lag1 cpi_index_lag2 cpi_index_lag3 fed_funds_rate fed_funds_rate_lag1 fed_funds_rate_lag2 fed_funds_rate_lag3 ism ism_lag1 ism_lag2 ism_lag3 cpr cpr_lag1 cpr_lag2 cpr_lag3/
link=probit selection=stepwise slentry=0.05 slstay=0.01;
store out=model_probit;
run;

proc plm source=model_linear;
	score data=test out=testlinear;
run;

proc plm source=model_linear;
	score data=train out=trainlinear;
run;

proc plm source=model_cloglog;
	score data=test out=testcloglog;
run;

proc plm source=model_logistic;
	score data=test out=testlogistic;
run;

proc plm source=model_probit;
	score data=test out=testprobit;
run;

