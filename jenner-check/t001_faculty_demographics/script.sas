/* mock input standing in for the xlsx import */
data bt_faculty;
	infile datalines;
	input staff_id name :$12. surname :$12. gender :$1. dept :$3. cadre :$20. qualification :$3.
	      dob :date9. doj :date9. total_exp height__cm_ weight journals means_of_transport :$6.
	      residence :$8. mobile_no college_email_id :$20. personal_email_id :$20.
	      salary_monthly expense_per_month;
	format dob doj date9.;
	datalines;
1001 Asha Rao F BTE Professor PHD 15JUN1980 12AUG2008 18 160 58 3 Bus Hostel 9876500001 asha@nmamit.in asha@mail.com 55000 30000
1002 Ravi Shetty M BTE Associate_Professor PG 02MAR1985 01JUL2012 12 175 72 1 Car Home 9876500002 ravi@nmamit.in ravi@mail.com 48000 28000
1003 Meena Pai F CSE Professor PHD 21JAN1978 10JUN2005 20 158 55 5 Bus Home 9876500003 meena@nmamit.in meena@mail.com 60000 35000
1004 Kiran Nayak M CSE Assistant_Professor PG 11NOV1990 05AUG2016 8 170 68 0 Bike Home 9876500004 kiran@nmamit.in kiran@mail.com 40000 22000
1005 Divya Hegde F CVE Assistant_Professor PG 30APR1992 14JUL2018 6 162 54 2 Bus Hostel 9876500005 divya@nmamit.in divya@mail.com 38000 21000
1006 Suresh Kamath M CVE Professor PHD 08SEP1975 01JUN2002 23 178 80 4 Car Home 9876500006 suresh@nmamit.in suresh@mail.com 65000 40000
1007 Lata Bhat F ECE Associate_Professor PHD 17FEB1983 20JUL2010 14 165 60 3 Bike Home 9876500007 lata@nmamit.in lata@mail.com 52000 30000
1008 Arun Kini M ECE Assistant_Professor PG 25DEC1991 03AUG2017 7 172 70 1 Bus Hostel 9876500008 arun@nmamit.in arun@mail.com 39000 24000
1009 Nisha Rai F MEC Assistant_Professor PG 05JUL1993 16JUL2019 5 160 52 0 Bike Home 9876500009 nisha@nmamit.in nisha@mail.com 37000 20000
1010 Vijay Acharya M MEC Professor PHD 19MAY1977 02JAN2004 21 180 82 6 Car Home 9876500010 vijay@nmamit.in vijay@mail.com 68000 42000
;
run;

data faculty_demographic;
	length name $25;
	set bt_faculty;
	gender=substr(gender, 1, 1);
	Cadre=propcase(cadre);
	if qualification="PHD"  /*ADDITION OF SALUATION ACCORDING TO QUALIFICATION*/
	then
		name=catX('', "DR.", name, surname);

	/*CATX FUNCTION USED TO CONCATENATE SALUTATION NAME AND SURNAME*/
	else if qualification="PG" and gender="M" then
		name=catx('', "MR.", name, surname);
	else
		name=catx('', "MS.", name, surname);
	/*NAME IN UPPERCASE*/
	name=upcase(name);
	/*TO CALCULATE THE AGE OF THE FACULTY*/
	age=yrdif(dob, today(), "age");
	format age 2.;
	*TO CALCULATE NUMBER OF YEARS WORKED IN PRESENT INSTITUTE*;
	present_exp=yrdif(doj, today(), "age");
	format present_exp 2.;
	*TO CALCULATE NUMBER OF YEARS WORKED IN PAST INSTITUTE*;
	past_exp=sum(total_exp, -present_exp);
	format past_exp 2. name 25.;
	*TO CALCULATE ANNUAL INCOME*;
	annual_income=salary_monthly*12;
	*TO CALCULATE ANNUAL EXPENSE*;
	annual_expense=expense_per_month*12;
	*TO CALCULATE ANNUAL SAVINGS*;
	savings=sum(annual_income, -annual_expense);
run;

************************************************************************************************************;
*QUESTION1*;
/*SORTING THE OBSERVATION ACCORDING TO DEPARTMENT AND CADRE*/
proc sort data=faculty_demographic out=faculty_sort;
	by dept descending Cadre;
run;

*************************************************************************************************************;
*EXPORT THE RESULTS AS PDF FILES*;
ods pdf file="bsas.pdf" startpage=yes style=sapphire 
	pdftoc=1;
options nodate;
ods noproctitle;
**************************************************************************************************************;

/*DEPARTMENT WISE FACULTY LIST WITH STAFF ID, NAME,CADRE,QUALIFICATION ,DOJ AND
EXPERIENCE SORTED ACCORDING TO CADRE*/
TITLE1 color=dabr "NMAM INSTITUTE OF TECHNOLOGY";
TITLE2 color=black bold height=4 "FACULTY DEMOGRAPHICS";
TITLE3 color=dabr"TABLE1 DEPARTMENT WISE FACULTY LIST";
TITLE4 color=darkgreen underlin=1"DEPT:BIOTECHNOLOGY ENGINEERING";

proc print data=faculty_sort label;
	where dept="BTE";
	var staff_id name cadre qualification doj total_exp;
	label total_exp="experience(years)" doj="date of joining";
run;

TITLE;
TITLE5 color=darkgreen underlin=1 "DEPT:COMPUTER SCIENCE ENGINEERING";

proc print data=faculty_sort label;
	where dept="CSE";
	var staff_id name cadre qualification doj total_exp;
	label total_exp="experience(years)" doj="date of joining";
run;

TITLE;
TITLE6 color=darkgreen underlin=1 "DEPT:CIVIL ENGINEERING";

proc print data=faculty_sort label;
	where dept="CVE";
	var staff_id name cadre qualification doj total_exp;
	label total_exp="experience(years)" doj="date of joining";
run;

TITLE;
TITLE7 color=darkgreen  underlin=1 "DEPT:ELECTRONICS AND COMMUNICATION ENGINEERING";

proc print data=faculty_sort label;
	where dept="ECE";
	var staff_id name cadre qualification doj total_exp;
	label total_exp="experience(years)" doj="date of joining";
run;

TITLE;
TITLE8 color=darkgreen underlin=1 "DEPT:MECHANICAL ENGINEERING";

proc print data=faculty_sort label;
	where dept="MEC";
	var staff_id name cadre qualification doj total_exp;
	label total_exp="experience(years)" doj="date of joining";
run;

TITLE;
***************************************************************************************************;

/*QUESTION2*/
/*PREPARATION OF SUMMARY STATISTICS TABLE*/
TITLE1 color=black"TABLE2 SUMMARY STATISTICS OF FACULTY";
TITLE2 color=darkgreen underlin=1"GENDER DISTRIBUTION";

PROC FREQ DATA=faculty_sort;
	tables gender /nocum;
run;

ods noproctitle;
TITLE;
***************************************************************************************************;

/*QUESTION 3*/
/* DEPARTMENT WISE PIE CHART FOR NUMBER OF FACULTY */
proc template;
	define statgraph SASStudio.Pie;
		begingraph;
		entrytitle "pie chart" / textattrs=(size=14);
		entryfootnote halign=center "FIG-1 DEPT WISE FOR NUMBER OF FACULTY" / 
			textattrs=(size=12);
		layout region;
		piechart category=Dept / start=90 categorydirection=clockwise 
			datalabellocation=inside datalabelattrs=(size=7) dataskin=matte;
		endlayout;
		endgraph;
	end;
run;

ods graphics / reset width=5in height=4in imagemap;

proc sgrender template=SASStudio.Pie data=WORK.FACULTY_SORT;
run;

ods graphics / reset;
************************************************************************************************;

/*DEPARTMENT WISE CLUSTERED BAR CHART FOR CADRE DISTRIBUTION*/
ods graphics / reset width=5in height=4in imagemap;

proc sgplot data=WORK.FACULTY_SORT;
	title height=14pt "CLUSTERED BAR CHART";
	footnote2 justify=center height=12pt 
		"FIG-2 DEPARTMENT WISE CADRE DISTRIBUTION";
	vbar Dept / group=Cadre groupdisplay=cluster fillType=solid dataskin=sheen;
	yaxis max=10 grid;
	keylegend / location=inside;
run;

ods graphics / reset;
title;
footnote2;
************************************************************************************************;
*QUESTION 4*;

/*TO CALCULATE AVERAGE EXPERIENCE DEPARTMENT WISE*/;
title1 color=BLACK"TABLE3 DEPARTMENT WISE AVERAGE EXPERIENCE OF FACULTY";
ods noproctitle;

proc means data=faculty_sort mean nonobs;
	var total_exp;
	class dept;
run;

title;
*************************************************************************************************;
*QUESTION 5*;

/*TO SORT THE TABLE IN DECREASING ORDER OF AGE*/
proc sort data=faculty_demographic out=faculty_age;
	by descending age;
run;

**************************************************************************************************;

/*TO PRINT THE TABLE WITH MALE FACULTY IN DECREASING ORDER OF AGE*/
title1 color=black "TABLE4 AGE OF THE FACULTY";
TITLE2 color=darkgreen underlin=1 "MALE";

proc print data=faculty_age;
	WHERE GENDER="M";
	var name dept age;
run;

TITLE;
************************************************************************************************;

/*TO PRINT THE TABLE WITH FEMALE FACULTY IN DECREASING ORDER OF AGE*/
TITLE3 color=darkgreen underlin=1"FEMALE";

proc print data=faculty_age;
	WHERE GENDER="F";
	var name dept age;
run;

TITLE;
************************************************************************************************;

/*QUESTION 6*/
/*TABLE SHOWING THE DEPARTMENT WISE EXPERIENCE DATA OF THE FACULTY SORTED ACCORDING TO
DESCENDING ORDER OF AGE*/
title1 COLOR=BLACK"TABLE5 DEPARTMENT WISE FACULTY EXPERIENCE LIST";
TITLE2 COLOR=DARKGREEN UNDERLIN=1 "BIOTECHNOLOGY ENGINEERING";

proc print data=faculty_age;
	where dept="BTE";
	var name age total_exp present_exp past_exp;
run;

title;
TITLE3 COLOR=DARKGREEN UNDERLIN=1 "COMPUTER SCIENCE ENGINEERING";

proc print data=faculty_age;
	where dept="CSE";
	var name age total_exp present_exp past_exp;
run;

title;
TITLE4 COLOR=DARKGREEN UNDERLIN=1 "CIVIL ENGINEERING";

proc print data=faculty_age;
	where dept="CVE";
	var name age total_exp present_exp past_exp;
run;

title;
TITLE5 COLOR=DARKGREEN UNDERLIN=1 "ELECTRONICS AND COMMUNICATION ENGINEERING";

proc print data=faculty_age;
	where dept="ECE";
	var name age total_exp present_exp past_exp;
run;

title;
TITLE5 COLOR=DARKGREEN UNDERLIN=1 "MECHANICAL ENGINEERING";

proc print data=faculty_age;
	where dept="MEC";
	var name age total_exp present_exp past_exp;
run;

title;
*************************************************************************************************;
*QUESTION 7*;
*PLOTTING DEPARTMENT WISE CLUSTERED BAR GRAPH FOR NUMBER OF JOURNALS PUBLISHED *;
ods graphics / reset width=6.5in height=4.5in imagemap;

proc sgplot data=WORK.FACULTY_SORT;
	title height=14pt "CLUSTERED BAR GRAPH FOR NUMBER OF JOURNALS PUBLISHED";
	footnote2 justify=center height=12pt 
		"FIG3.DATA ILLUSTRATING THE NUMBER OF JOURNALS PUBLISHED ";
	vbar Journals / group=Dept groupdisplay=cluster dataskin=sheen;
	xaxis label="number of journals published" valuesrotate=vertical;
	yaxis label="number of faculty";
	keylegend / location=outside;
run;

ods graphics / reset;
title;
footnote2;
***************************************************************************************************;
*QUESTION 8*;

/* TO GENERATE THE SUMMARY STATISTICS FOR HEIGHT WEIGHT,AND AGE OF THE GIVEN DATA
CADRE WISE*/
title1 color=black"TABLE6 SUMMARY STATISTICS TABLE FOR HEIGHT,WEIGHT AND AGE";

proc means data=faculty_sort nonobs ;
	var height__cm_ weight age;
	class cadre;
run;

title;
**************************************************************************************************;
*QUESTION 9*;

/*TO PRINT FACULTY INCOME AND EXPENDITURE ACCOUNT IN
INCREASING ORDER OF INCOME*/
*TO SORT THE DATA IN INCREASING ORDER OF ANNUAL INCOME*;

proc sort data=faculty_demographic out=faculty_income;
	by annual_income;
run;

*TO GENERATE OUTPUT TABLE*;
title color=black "TABLE7 FACULTY INCOME AND EXPENDITURE ACCOUNT";

proc print data=faculty_income;
	var name annual_income annual_expense savings;
run;

title;
************************************************************************************************;
*QUESTION 10*;
*/PLOTTING BAR GRAPH FOR ANNUAL SAVINGS*/;
ods graphics / reset width=6.4in height=4in imagemap;

proc sgplot data=WORK.FACULTY_SORT;
	title height=14pt "BAR CHART";
	footnote2 justify=CENTER height=15pt 
		"FIG-4 BAR GRAPH DEPICTING ANNUAL SAVINGS DATA";
	vbar savings / fillattrs=(color=CXf79e9e) dataskin=sheen;
	xaxis valuesrotate=vertical;
	yaxis max=8 grid label="number of faculties";
run;

ods graphics / reset;
title;
footnote2;
*****************************************************************************************
QUESTION 11;

/* TO PRINT FACULTY CONTACT INFORMATION DEPARTMENT WISE SORTED
IN DESCENDING OF CADRE*/
title1 color=black"TABLE8 FACULTY CONTACT INFORMATION";
title2 color=darkgreen  underlin=1"BIOTECHNOLOGY ENGINEERING";

proc print data=faculty_sort;
	where dept="BTE";
	var name mobile_no college_email_id personal_email_id;
run;

title;
title3 color=darkgreen underlin=1 "COMPUTER SCIENCE ENGINEERING";

proc print data=faculty_sort;
	where dept="CSE";
	var name mobile_no college_email_id personal_email_id;
run;

title;
title4 color=darkgreen underlin=1 "CIVIL ENGINEERING";

proc print data=faculty_sort;
	where dept="CVE";
	var name mobile_no college_email_id personal_email_id;
run;

title;
title5 color=darkgreen underlin=1  "ELECTRONICS AND COMM UNICATION ENGINEERING";

proc print data=faculty_sort;
	where dept="ECE";
	var name mobile_no college_email_id personal_email_id;
run;

title;
title6 color=darkgreen underlin=1 "MECHANICAL ENGINEERING";

proc print data=faculty_sort;
	where dept="MEC";
	var name mobile_no college_email_id personal_email_id;
run;

title;
******************************************************************************************;
*****;
*QUESTION 13*;
*PLOTTING LINE CHART FOR RESIDENCE DATA*;
ods graphics / reset width=5.4in height=4.5in imagemap;

proc sgplot data=WORK.FACULTY_SORT;
	title height=13pt "LINE CHART";
	footnote2 justify=CENTER height=12pt "FIG-6 RESIDENCE DATA";
	vline Residence / group=Gender datalabel lineattrs=(thickness=2);
	yaxis grid label="number of faculty";
run;

ods graphics / reset;
title;
footnote2;
*************************************************************************************************************************;
ods pdf close;
*************************************************************************************************************************;