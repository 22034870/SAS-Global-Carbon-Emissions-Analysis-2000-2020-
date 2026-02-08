/*1.0.0 DATA PREPARATION*/
/*1.1.0 Establishing Macro Variables*/
%let StartYear = 2000;
%let EndYear = 2020;
%let Interval = 2;

/*1.2.0 Establishing the library*/
libname gasg XLSX "/home/u64346899/IST2034/Group Assignment/nation.1751_2020.xlsx";

/*1.3.0 Importing the dataset for years between 2000-2020*/
DATA gasg.CO2_Emissions;
	LENGTH Nation $ 49;
	SET gasg.sheet1;
	Year_Num = INPUT(Year, 4.); *Convert character to numeric;
	IF Year_Num >= &StartYear AND Year_Num <= &EndYear; *Filter for years 2000-2020;
    DROP Year;                  *Drop the old character version;
    RENAME Year_Num = Year;     *Rename the new numeric version back to 'Year';

/*1.4.0 Rename variables for easier coding*/
    RENAME 
        'Total CO2 emissions from fossil-'n = Total_CO2
        'Emissions from solid fuel consum'n = Solid_Fuel
        'Emissions from liquid fuel consu'n = Liquid_Fuel
        'Emissions from gas fuel consumpt'n = Gas_Fuel
        'Emissions from cement production'n = Cement_Prod  
        'Emissions from gas flaring'n       = Gas_Flaring 
        'Per capita CO2 emissions (metric'n = Per_Capita
        'Emissions from bunker fuels (not'n = Bunker_Fuels; *NOTE: NOT INCLUDED IN TOTAL CO2 EMISSIONS;
RUN;

/*1.5.0 Check dataset structure*/
PROC CONTENTS DATA=gasg.CO2_Emissions;
RUN;

/*1.6.0 Data Cleaning Step 1 (Missing Values)*/
/*1.6.1 Identify missing values*/
PROC MEANS DATA=gasg.CO2_Emissions NMISS N;
	VAR Total_CO2 Solid_Fuel Liquid_Fuel Gas_Fuel Cement_Prod Gas_Flaring Per_Capita Bunker_Fuels;
	TITLE "Count of Missing Values Before Cleaning";
RUN;

/*1.6.2 Handle missing numeric values by replacing missing numeric values with 0*/
DATA gasg.CO2_Clean;
	SET gasg.CO2_Emissions;
	ARRAY missing{8} Total_CO2 Solid_Fuel Liquid_Fuel Gas_Fuel Cement_Prod Gas_Flaring Per_Capita Bunker_Fuels;
	DO i = 1 to 8;
		IF missing{i} = . then missing{i} = 0;
	END;
	DROP i;
RUN;

/*1.6.3 Verification post cleaning of missing numeric values*/
PROC MEANS DATA=gasg.CO2_Clean NMISS N;
	VAR Total_CO2 Solid_Fuel Liquid_Fuel Gas_Fuel Cement_Prod Gas_Flaring Per_Capita Bunker_Fuels;
	TITLE "Count of Missing Values After Cleaning";
RUN;

/*1.7.0 Data Cleaning Step 2 (Negative Values)*/
/*1.7.1 Identify negative values*/
PROC MEANS DATA=gasg.CO2_Clean MIN MAX MEAN MAXDEC = 2;
	VAR _NUMERIC_;
	TITLE "Identification of Negative Numeric Values";
RUN;

PROC SORT DATA = gasg.CO2_clean OUT = gasg.CO2_clean_sorted;
	BY Liquid_Fuel;
RUN;

PROC PRINT DATA = gasg.CO2_clean_sorted (OBS=10);
	VAR Nation Year Liquid_Fuel;
	TITLE "Identification of Negative Liquid_Fuel Emissions Values";
RUN;

/*1.7.2 Handle negative Liquid_Fuel value*/
DATA gasg.co2_clean_sorted2;
	SET gasg.co2_clean_sorted;
	ARRAY negative{1} Liquid_Fuel;
	DO i = 1;
		IF negative{i} < 0 then negative{i} = 0 ;
	END;
	DROP i;
RUN;

/*1.7.3 Verification post cleaning of negative values*/
PROC MEANS DATA=gasg.CO2_clean_sorted2 MIN MAX MEAN MAXDEC = 2;
	VAR _NUMERIC_;
	TITLE "Verification of All Minimums > 0";
RUN;

PROC PRINT DATA = gasg.co2_clean_sorted2 (OBS=10);
	VAR Nation Year Liquid_Fuel;
	TITLE "Post Cleaned Liquid_Fuel Emissions Values";
RUN;

/*1.8.0 Data Cleaning Step 3 (Duplicate Values)*/
/*1.8.1 Check and clean for duplicate values (same nation and year)*/
PROC SORT DATA = gasg.CO2_clean_sorted2 NODUPKEY DUPOUT = Dup_Check;
	BY Nation Year;
RUN;

/*1.8.2 Verification post cleaning of dupicate values*/
PROC PRINT DATA = Dup_Check;
    TITLE "Verification of Duplicate Entries for Nation-Year"; *NOTE: SHOULD BE EMPTY;
RUN;

/*1.9.0 Data Cleaning Step 4 (Logic Check)*/
/*1.9.1 Identification of mathematical error for Total_CO2*/
DATA gasg.CO2_clean_sorted3;
	SET gasg.CO2_clean_sorted2;
	Calculated_Total = SUM(Solid_Fuel, Liquid_Fuel, Gas_Fuel, Cement_Prod, Gas_Flaring);
	Difference = Total_CO2 - Calculated_Total;
	IF ABS(Difference) > 1;
RUN;

/*1.9.2 Show the difference in values for Total_CO2 and Calculated_Total*/
PROC PRINT DATA = gasg.CO2_clean_sorted3;
	VAR Nation Year Total_CO2 Calculated_Total Difference;
	TITLE "Identification of Mathematical Error for Total_CO2";
RUN;

/*1.10.0 Create final dataset for Task 2*/
DATA gasg.CO2_Final;
    SET gasg.CO2_clean_sorted2;
RUN;

PROC CONTENTS DATA=gasg.CO2_Final;
    TITLE "Final Cleaned Dataset";
RUN;

/*2.0.0 DATA ANALYTICS AND VISUALIZATION*/

/*2.1.0 Research Question 1: Trend Analysis of Global CO2 Emissions (2000-2020) */
/*2.1.1 Data acquisition for trend analysis */
PROC MEANS DATA=gasg.CO2_Final NOPRINT; *NOTE: NOPRINT CAN BE REMOVED TO VEW MEANS TABLE;
    CLASS Year;
    VAR Total_CO2;
    OUTPUT OUT=Global_Trend sum(Total_CO2)=Global_Total_CO2;
RUN;

/*2.1.2 Visualization of trend analysis */
PROC SGPLOT DATA=Global_Trend;
    SERIES X=Year Y=Global_Total_CO2 / MARKERS LINEATTRS=(THICKNESS=2 COLOR=CX003399);
    XAXIS LABEL="Year" 
    	GRID VALUES = (&StartYear TO &EndYear BY &Interval);
    YAXIS LABEL="Global CO2 Emissions (Thousand Metric Tons)" 
    	GRID VALUES = (6000000 TO 10000000 BY 500000);
    TITLE "Figure 1: Global CO2 Emission Trends (2000-2020)";
RUN;
TITLE;

/*2.2.0 Research Question 2: Filter for Top 5 Countries Emitters of Total CO2 (2000-2020)*/
/*2.2.1 Identify top 5 biggest emitters */
PROC MEANS DATA = gasg.CO2_Final NOPRINT; *NOTE: NOPRINT CAN BE REMOVED TO VEW MEANS TABLE;
	CLASS Nation;
	VAR Total_CO2;
	OUTPUT OUT = Nation_Total SUM(Total_CO2)=Grand_Total;
RUN;

PROC SORT DATA = Nation_Total OUT = Nation_Ranked;
	WHERE _TYPE_ = 1; *NOTE: TO GET RID OF THE GLOBAL TOTAL ROW;
	BY DESCENDING Grand_total;
RUN;

DATA Top5_List;
	SET Nation_Ranked (OBS=5);
	KEEP Nation;
RUN;

/*2.2.2 Merge the data from the actual dataset to only include the top 5 nations */
PROC SORT DATA=gasg.CO2_Final OUT = gasg.CO2_Final_Nation_Sorted;
	BY Nation;
RUN;

PROC SORT DATA=Top5_List OUT = gasg.Top5_List_Nation_Sorted;
	BY Nation;
RUN;

DATA gasg.Top5_Trend_Data;
	MERGE gasg.CO2_Final_Nation_Sorted (IN = InFinal)
			gasg.Top5_List_Nation_Sorted (IN = InTop5);
	BY Nation;
	IF InFinal AND InTop5;
RUN;

/*2.2.3 Visualization of the top 5 emitterrs */
PROC SGPLOT DATA=gasg.Top5_Trend_Data;
    SERIES X=Year Y=Total_CO2 / GROUP=Nation LINEATTRS=(THICKNESS=2) MARKERS;
    XAXIS LABEL="Year" 
    	VALUES=(&StartYear TO &EndYear BY &Interval) GRID;
    YAXIS LABEL="Total CO2 Emissions" GRID;
    TITLE "Figure 2: Top 5 Countries Emitters of Total CO2";
    FOOTNOTE "These 5 nations represent the major regional drivers of emission growth.";
RUN;
TITLE;
FOOTNOTE;

/*2.3.0 Research Question 3: Top 5 Countries with Highest per Capita CO2 Emissions (2000-2020)*/
/*2.3.1 Calculate the average per capita for each Country*/
PROC MEANS DATA = gasg.CO2_Final NOPRINT; *NOTE: NOPRINT CAN BE REMOVED TO VEW MEANS TABLE;
	CLASS Nation;
	VAR Per_Capita;
	OUTPUT OUT = Avg_Capita MEAN(Per_Capita) = Mean_PC;
RUN;

/*2.3.2 Sort to find the highest averages per capita countries*/
PROC SORT DATA = Avg_Capita OUT = Avg_Capita_Sorted;
	BY DESCENDING Mean_PC;
RUN;

/*2.3.3 Extract only the top 5 highest average per capita countries */
DATA Top5_Avg_Capita;
	SET Avg_Capita_Sorted (OBS=5);
RUN;

/*2.3.4 Visualization of the top 5 countries with highest average per capita CO2 emissions */
PROC SGPLOT DATA=Top5_Avg_Capita;
    VBAR Nation / RESPONSE=Mean_PC CATEGORYORDER=RESPDESC GROUP=Nation; 
    XAXIS LABEL="Nation" 
    	FITPOLICY=ROTATE;
    YAXIS LABEL="Average Per Capita CO2" 
    	GRID VALUESFORMAT=F5.2;
    TITLE "Figure 3: Top 5 Countries by Average Per Capita CO2 Emissions (&StartYear-&EndYear)";
RUN;
TITLE;