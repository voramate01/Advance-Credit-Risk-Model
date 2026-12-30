libname d '';

data mortgage;
set d.mortgage2;
run;
/******************************************************Data preparation ********************************************************/

proc sort data=mortgage; by id; run;

data mortgage(drop=i count);
	set mortgage;
	by id;
	/* create lagged variables */
	array x(*) lag1-lag4;
	lag1=lag1(balance_time);
	lag2=lag2(balance_time);
	lag3=lag3(balance_time);
	lag4=lag4(balance_time);

	/* reset count at the start of each new by-group */
	if first.id then count=1;

	/* assign missing values to first observation of a by-group */
	do i=count to dim(x);
		x(i)=.;
	end;
	count+1;
run;

/*****************************************************************************************************************************/
/*1 period prior to the event of default*/

data mortgage1(where=(drawn ne . and limit ne . and exposure ne . and exposure ne 0));
	set mortgage;

	/*Definitions*/
	drawn=lag1;
	limit=balance_orig_time;
	exposure=balance_time;

	/*Caps for exposure and draw*/
	if exposure>limit then exposure=limit;
	if drawn>limit then drawn=limit;

	/*Conversion measures*/
	if drawn=limit then CCF=0;
	else CCF=(exposure-drawn)/(limit-drawn);
	
	if limit=0 then CEQ=0;
	else CEQ=(exposure-drawn)/limit;

	if limit=0 then LCF=0;
	else LCF=exposure/limit;

	if drawn=0 then UACF=0;
	else UACF=exposure/drawn;
run;

proc means  p1 p50 p99;
	var CCF CEQ LCF UACF;
run;

data mortgage2;
	set mortgage1;

	/* Floors*/
	if CCF<=-2.0375447 then CCF=-2.0375447;
	if CEQ<=-0.0236966 then CEQ=-0.0236966;
	if LCF<=0.4036357 then LCF=0.4036357;
	if UACF<=0.9487103 then UACF=0.9487103;

	/*Caps*/
	if CCF>=0 then CCF=0;
	if CEQ>=0 then CEQ=0;
	if LCF>=0.9999999 then LCF=0.9999999;
	if UACF>=1 then UACF=1;

	/*Transformations */
	CCF_t=-log(1-CCF);
	CEQ_t=log((1+CEQ)/(1-CEQ));
	LCF_t=log(LCF/(1-LCF));
	UACF_t=log(UACF);

run;

proc means data=mortgage2(where=(default_time=1));
	var CCF CEQ LCF UACF CCF_t CEQ_t LCF_t UACF_t;
run; 

/*find time to maturity*/
data mortgage2;
	set mortgage2;
	time_to_maturity= mat_time -time;
run;

/* Creates training and testing samples */

proc surveyselect data=mortgage2 samprate=0.8 outall seed=12345 out=mortgage3;
samplingunit id;
run;

/*train*/
data train_1period;
set mortgage3;
where selected=1;
run;
/*test*/
data test_1period;
set mortgage3;
where selected=0;
run;

/*****************************************************************************************************************************/
