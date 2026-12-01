*Missing value formatting for character and numeric variables;
PROC FORMAT;
	VALUE NM . = '.' OTHER = 'X';
	VALUE $CH ' ' = '.' OTHER = 'X';
RUN;

*Review missing value trend - list of variables (VARIABLE1 - VARIABLEN);
PROC FREQ DATA=DATA_IN;
	TABLE VARIABLE1 * VARIABLE2 * VARIABLEN / LIST MISSING NOCUM;
	FORMAT _NUMERIC_ NM. _CHARACTER_ $CH.;
RUN;

/* Missing value profile */
%macro missing_profile(data=input_data, vars=var_list);

	proc means data=&data. n nmiss;
		var &vars.;
	run;

%mend missing_profile;

/* Missing value profile through time 
FUTURE: include %scan() to search through longer list of variables
*/
%macro missing_month(data=input_data, date_var=date_var, variable=current_balance);

	proc sql;
		create table miss_&variable as
		select
			&DATE_VAR.,
			mean(missing(&variable.))*100 as pct_missing format=8.2
		from &data.
		group by &DATE_VAR.
		order by &DATE_VAR.
		;
	quit;

	title "&variable.";
	proc sgplot data=miss_&variable;
		series x=&DATE_VAR. y=pct_missing;
	run;
	title;

%mend missing_month;
