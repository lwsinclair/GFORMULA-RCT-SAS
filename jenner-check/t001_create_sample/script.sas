/* t001_create_sample
 *
 * Source: example1.sas  (CausalInference/GFORMULA-RCT-SAS)
 *
 * This is the %create_sample macro from example1.sas, which simulates a
 * randomized-trial longitudinal dataset for the GFORMULA_RCT macro: 10,000
 * subjects, per-visit high-blood-pressure / activity / continuous covariates
 * with one- and two-visit lags, an event-driven DO ... UNTIL follow-up loop,
 * competing risks (diabetes / censoring / death), and randomized treatment
 * assignment. It ends with PROC MEANS over the constructed SAMPLE data.
 *
 * The macro body is the author's, unchanged. The two upstream %include
 * statements (gformula3.sas, gformula_rct_270918.sas) and the downstream
 * %gformula_rct(...) call are not part of this bundle; this bundle exercises
 * the data-construction step on its own.
 */

%macro create_sample(eof=0 ) ;
%let condition = ;
%let condition = diab or cens  or dead  ;
%if &eof = 1   %then %let condition = cens ;

**SAMPLE Data;
    data sample(drop = i j ahbp1-ahbp8 aact1-aact8 acont1 - acont8);

        call streaminit(5027);

        do i=1 to 10000;
            baseage = int( 35 + 25*rand('uniform'));

            array ahbp(8);
            array aact(8);
            array acont(8);

            do j=1 to 8;
                ahbp(j) = (0.2>rand('uniform'));
                acont(j) = rand('normal');
                if j > 1 & ahbp(j-1) = 1 then ahbp(j) = 1 ;

        aact(j)=(0.7>rand('uniform'));
        if aact(j)=1 then do;
                   aact(j) = int(exp(3.5+0.4*(rand('normal'))));
        end;
                end;

            do j=3 to 8  until ( &condition   ) ;
                id=i;
                time=j-3;

                hbp     = ahbp(j);
                hbp_l1  = ahbp(j-1);
                hbp_l2  = ahbp(j-2);

                act     = aact(j);
                act_l1  = aact(j-1);
                act_l2  = aact(j-2);

                cont = acont(j);
                cont_l1 = acont(j-1);
                cont_l2 = acont(j-2);

                diab = ( (j/500) >rand('uniform'));
                cens  = (0.05>rand('uniform'));
                dead      = (0.05>rand('uniform'));

                %if &eof = 1 %then if j < 8 then diab = . ;;
                if j = 8 then conteof = rand('normal') ;
                output;

                end;
           end;

    run;


data sample ;
set sample;
call streaminit(1234);
if cens=1 then do;
       diab= .;
       dead= .;
end;
else do;
   if dead=1 then diab= .;
end;
treat = rand('bernoulli',0.6);
run;

data sample;
set sample;
rename time=visit;
run;

proc means data=sample;
title 'Means of SAMPLE data';
run;
%mend ;

%create_sample(eof = 0 );
