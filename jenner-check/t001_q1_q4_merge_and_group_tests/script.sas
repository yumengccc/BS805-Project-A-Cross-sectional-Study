options ls=70 ps=55 nofmterr; 
/*import the three original dataset and rename the id column*/ 
data dem; set pjt805.demog_bs805_f22; rename demogid=id; run; 
data lab; set pjt805.labs_bs805_f22; rename labsid=id; run; 
data neu; set pjt805.neuro_bs805_f22; rename neuroid=id; run; 
 
 
/*Q1: combine the three data sets into a single, temporary SAS data set*/ 
proc sort data=dem; by id; run; 
proc sort data=lab; by id; run; 
proc sort data=neu; by id; run; 
data question1;  
     merge dem lab neu; 
     label ID='subject ID'; 
     label AGE='age in years'; 
     label MALE='=1 if male, =0 if female'; 
     label EDUCG='1 if education < 8 years, =2 if education >=8 years but no HS degree, =3 if HS degree but no college, = 4 if at least some college'; 
     label PKYRS='pack years of cigarette smoking'; 
     label HCY='plasma homocysteine level (μmol/L)'; 
     label FOLATE='plasma folate (nmol/mL)'; 
     label VITB12='plasma vitamin B12 (pmol/L)'; 
     label VITB6='plasma vitamin B6 (nmol/L)'; 
     label MMSE='Mini-Mental State Examination (a measure of cognitive function with range 0-30)'; 
     label ADIN7YRS='=0 if no AD in 7 years of follow-up, =1 if AD in 7 years of follow-up'; 
run; 
 
 
/*Q2: create a permanent SAS data set that includes new variables*/ 
data pjt805.question2; 
     retain ID MALE	EDUCG AGE PKYRS FOLATE VITB6 VITB12 HCY MMSE ADIN7YRS; 
     set question1; 
     LHCY = log(HCY); 
     HCYGE14 = (HCY >= 14); 
 
     if 65<=AGE<=74 then AGEGRP=1; 
     else if 75<=AGE<=79 then AGEGRP=2; 
     else if 80<=AGE<=84 then AGEGRP=3; 
     else if 85<=AGE<=89 then AGEGRP=4; 
      
     if 1<=EDUCG<=2 then HSDEG=0; 
     else if 3<=EDUCG<=4 then HSDEG=1; 
 
     if ADIN7YRS=. then EXCLUDE=1; 
     else EXCLUDE=0; 
      
     if MMSE=. then MMSEF=. ; 
     else if EDUCG=1 then MMSEF = (MMSE <= 22); 
     else if EDUCG=2 then MMSEF = (MMSE <= 24); 
     else if EDUCG=3 then MMSEF = (MMSE <= 25); 
     else if EDUCG=4 then MMSEF = (MMSE <= 26); 
 
     label LHCY='the natural log of HCY'; 
     label HCYGE14='1 for those whose HCY is at least 14; 0 for those whose homocysteine is less than 14';      
     label AGEGRP='1 for age 65-74, 2 for age 75-79, 3 for age 80-84, 4 for age 85-89';  
     label HSDEG='1 for High school degree or higher; 0 for Less than high school degree'; 
     label EXCLUDE='1 for those with missing ADIN7YRS, and 0 for those with non-missing ADIN7YRS';      
     label MMSEF='flags subjects with cognitive deficits according to the MMSE'; 
run; 
 
 
/*Q3: Perform appropriate statistical hypothesis tests to compare those excluded to  
those not excluded*/ 
data question3;  
     set pjt805.question2;  
run; 
 
%macro ttest(indat,clsva,varva); 
   proc ttest data=&indat; 
        class &clsva; 
        var &varva; 
        title "< Q3: T-test for &varva >"; 
   run; 
%mend ttest; 
 
%ttest(question3,EXCLUDE,AGE); 
%ttest(question3,EXCLUDE,PKYRS); 
%ttest(question3,EXCLUDE,MMSE); 
%ttest(question3,EXCLUDE,LHCY); 
 
%macro chisq(indat,clsva,varva); 
   proc freq data = &indat; 
        tables &clsva*&varva / chisq nocol nopercent; 
        title "< Q3: Chi-Square test for &varva >"; 
   run; 
%mend chisq; 
 
%chisq(question3,EXCLUDE,MALE); 
%chisq(question3,EXCLUDE,HSDEG); 
%chisq(question3,EXCLUDE,HCYGE14); 
 
 
/*Q4: create a new, temporary SAS data set excluding those with missing ADIN7YRS*/ 
data question4; 
     set pjt805.question2; 
     if EXCLUDE=0 then output; 
     drop EXCLUDE; 
run; 
