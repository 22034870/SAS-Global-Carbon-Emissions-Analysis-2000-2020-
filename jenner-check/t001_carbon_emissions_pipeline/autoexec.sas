/* cap input rows for the captured run */
options obs=100;

/* --- bundle setup ----------------------------------------------------------
   The upstream script reads a workbook via:
       libname gasg XLSX "/home/u64346899/IST2034/Group Assignment/nation.1751_2020.xlsx";
       ... SET gasg.sheet1;
   That local SAS-Studio path is not present here, so this autoexec maps the
   gasg library to WORK and builds a small in-memory `sheet1` whose columns match
   the workbook the script expects: Nation, a character Year, and the eight
   long-named emission columns the script renames at lines 20-28. Values span
   1998-2022 so the year filter (2000-2020) is exercised, and include a missing
   value, a negative Liquid_Fuel, and a Total_CO2/component mismatch so the
   cleaning and logic-check steps have something to act on. The author's
   analysis logic below runs unmodified against this sample.
--------------------------------------------------------------------------- */
libname gasg (work);

data gasg.sheet1;
  length Nation $ 49 Year $ 4;
  input Nation $ Year $
        'Total CO2 emissions from fossil-'n
        'Emissions from solid fuel consum'n
        'Emissions from liquid fuel consu'n
        'Emissions from gas fuel consumpt'n
        'Emissions from cement production'n
        'Emissions from gas flaring'n
        'Per capita CO2 emissions (metric'n
        'Emissions from bunker fuels (not'n ;
  datalines;
CHINA 1998 830000 620000 120000 50000 30000 10000 0.65 4000
CHINA 2000 900000 660000 140000 60000 30000 10000 0.72 4200
CHINA 2010 2200000 1600000 350000 150000 80000 20000 1.65 9000
CHINA 2020 2800000 1900000 480000 260000 120000 40000 1.98 11000
USA 1999 1400000 700000 500000 180000 15000 5000 5.10 8000
USA 2000 1450000 710000 520000 190000 15000 5000 5.20 8200
USA 2010 1500000 620000 560000 290000 16000 4000 4.90 9500
USA 2020 1300000 400000 520000 350000 15000 3000 3.90 8800
INDIA 2000 300000 240000 45000 8000 12000 500 0.29 900
INDIA 2010 560000 430000 70000 30000 25000 1000 0.44 1500
INDIA 2020 720000 520000 95000 60000 40000 1500 0.51 2100
QATAR 2000 12000 100 8500 3200 200 300 12.50 400
QATAR 2010 22000 150 -3000 6000 300 900 15.80 700
QATAR 2020 30000 200 12000 9000 400 1200 16.20 1100
GERMANY 2000 230000 130000 70000 25000 4000 300 2.80 3000
GERMANY 2010 210000 110000 65000 30000 3800 250 2.55 2800
GERMANY 2020 180000 80000 60000 33000 3500 . 2.15 2600
KUWAIT 2000 15000 200 11000 3200 100 500 9.80 600
KUWAIT 2020 25000 300 15000 8500 200 800 11.20 900
BRAZIL 2000 90000 20000 55000 8000 6000 1000 0.52 1300
BRAZIL 2010 110000 22000 68000 12000 7000 1200 0.56 1600
BRAZIL 2020 130000 25000 78000 18000 8000 1400 0.61 1900
FRANCE 2000 105000 35000 55000 12000 2500 200 1.75 1800
FRANCE 2022 88000 22000 48000 14000 2200 150 1.32 1500
JAPAN 2000 320000 120000 150000 40000 8000 500 2.55 5000
JAPAN 2020 300000 90000 145000 55000 7500 400 2.38 4700
;
run;
