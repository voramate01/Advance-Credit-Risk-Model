options obs=100; /* cap input rows for the captured run */

/* mock mortgage panel (24 loans x 4 periods) standing in for the private d.mortgage2 table */
libname d '';
/* mock mortgage panel: 24 loans x 4 periods, shaped like the columns the scripts read */
data d.mortgage2;
  do id=1 to 24;
    re_co = (mod(id,5)=0); re_pu = (mod(id,7)=0); re_sf = (mod(id,2)=0);
    inv = (mod(id,6)=0);
    fico = 560 + mod(id*37,220);
    ltv0 = 60 + mod(id*13,45);
    rate0 = 3 + mod(id*7,50)/10;
    bal0 = 100000 + mod(id*41113,900000);
    hpi0 = 90 + mod(id,10);
    do time=1 to 4;
      mat_time = 20 + time + mod(id,9);
      balance_time = bal0 * (1 - 0.02*time) + mod(id*time*977,5000);
      LTV_time = ltv0 + 3*time - mod(id,4);
      interest_rate_time = rate0 + 0.1*time;
      hpi_time = hpi0 + 2*time;
      gdp_time = 1.5 + 0.3*time - mod(id,3)/10;
      uer_time = 5 + 0.4*time + mod(id,4)/10;
      REtype_CO_orig_time = re_co;
      REtype_PU_orig_time = re_pu;
      REtype_SF_orig_time = re_sf;
      investor_orig_time = inv;
      balance_orig_time = bal0;
      FICO_orig_time = fico;
      LTV_orig_time = ltv0;
      Interest_Rate_orig_time = rate0;
      hpi_orig_time = hpi0;
      spx_index = 1000 + 25*time + mod(id,5);
      spx_index_lag1 = spx_index - 20; spx_index_lag2 = spx_index - 41; spx_index_lag3 = spx_index - 58;
      vix_index = 15 + time + mod(id,4);
      vix_index_lag1 = vix_index - 1; vix_index_lag2 = vix_index - 3; vix_index_lag3 = vix_index - 2;
      cpi_index = 200 + 2*time + mod(id,3)/5;
      cpi_index_lag1 = cpi_index - 1.5; cpi_index_lag2 = cpi_index - 2.8; cpi_index_lag3 = cpi_index - 4.4;
      fed_funds_rate = 1 + 0.25*time + mod(id,3)/20;
      fed_funds_rate_lag1 = fed_funds_rate - 0.2; fed_funds_rate_lag2 = fed_funds_rate - 0.5; fed_funds_rate_lag3 = fed_funds_rate - 0.6;
      ism = 50 + time + mod(id,5)/2;
      ism_lag1 = ism - 0.8; ism_lag2 = ism - 1.9; ism_lag3 = ism - 3.1;
      cpr = 5 + mod(id*time,7)/3;
      cpr_lag1 = cpr - 0.4; cpr_lag2 = cpr - 0.5; cpr_lag3 = cpr - 1.2;
      default_time = ((LTV_time + 4*mod(id*7+time*3,11) + 0.5*(uer_time-5)*10) > 118);
      output;
    end;
  end;
  drop re_co re_pu re_sf inv fico ltv0 rate0 bal0 hpi0;
run;
