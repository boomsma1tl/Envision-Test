/* cap input rows for the captured run */
options obs=100;

/* stand-in for the IIS Oracle tables the script reads: a few made-up rows per table */
libname iweb "%sysfunc(pathname(work))";

data iweb.h33_patient_master;
  length asiis_pat_id 8 pat_first_name pat_middle_name pat_last_name mother_maiden $12 pat_gender $1
         address_street1 address_city $20 address_state $2 address_zip $5 address_email $25 inactive_code $1;
  infile datalines dsd missover;
  input asiis_pat_id pat_first_name $ pat_middle_name $ pat_last_name $ mother_maiden $ pat_gender $
        address_street1 $ address_city $ address_state $ address_zip $ pat_ethnicity_code address_email $ inactive_code $
        birth_d :date9. reg_d :date9.;
  pat_birth_date = dhms(birth_d,0,0,0);
  registry_entry_stamp = dhms(reg_d,9,0,0);
  format pat_birth_date registry_entry_stamp datetime20.;
  drop birth_d reg_d;
  datalines;
1,Ann,,Lee,Kim,F,12Oak,Nashville,TN,37201,1,ann@x.org,I,15MAR2019,01APR2019
2,Bob,Q,Ray,,M,,Memphis,TN,38103,3,,,02JUN2019,10JUN2019
3,Cal,,Poe,Vee,M,9Elm,Knoxville,TN,37902,2,,X,20NOV2020,30NOV2020
4,Dee,Z,Fox,Ona,F,4Ash,Dallas,TX,75001,1,d@y.com,I,05MAY2019,06MAY2019
5,Eli,,Gray,,M,7Fir,Nashville,TN,37203,,,,11JUL2020,20JUL2020
6,Fay,,Hall,Pat,F,,,,,1,,I,09SEP2019,10SEP2019
;
run;

data iweb.h33_phone_reserve;
  infile datalines dsd missover;
  input asiis_pat_id_ptr phone_number :$12.;
  datalines;
1,6155550101
3,6155550103
3,6155550199
;
run;

data iweb.h33_patient_race_master;
  infile datalines dsd missover;
  input asiis_pat_id_ptr pat_race :$2.;
  datalines;
1,5
2,9
3,5
3,2
5,9
6,1
;
run;

data iweb.h33_vaccination_master;
  length vaccinator $10 historical $1 anatomical_route anatomical_site $15 vfc_eligible $2;
  infile datalines dsd missover;
  input asiis_pat_id_ptr last_irms_sys_id_to_update :$4. last_irms_fac_id_to_update :$4. vaccinator $ asiis_vacc_code :$4.
        manu_code :$4. lot_num :$6. historical $ anatomical_route $ anatomical_site $ cc_volume vfc_eligible $ funding_source_id
        vd :date9. ins :date9. deletion_date;
  vacc_date = dhms(vd,8,0,0);
  insert_stamp = dhms(ins,8,0,0);
  format vacc_date insert_stamp datetime20. deletion_date datetime20.;
  drop vd ins;
  datalines;
1,S1,F1,Nurse1,DTP,SKB,A123,N,INTRAMUSCULAR,LEFT_THIGH,0.5,V01,1,20MAY2019,20MAY2019
1,S1,F1,Nurse1,HEPB,MSD,B456,Y,SUBCUTANEOUS,RIGHT_ARM,0.5,V01,2,20MAY2019,20MAY2019
2,S2,,,MMR,MSD,C789,,INTRADERMAL,,,V02,1,01JUN2020,01JUN2020
3,S1,F2,Nurse2,DTP,SKB,A124,N,INTRAMUSCULAR,RIGHT_THIGH,0.5,V01,1,15JAN2021,15JAN2021
3,S1,F2,Nurse2,DTP,SKB,A124,N,INTRAMUSCULAR,RIGHT_THIGH,0.5,V01,1,15JAN2021,15JAN2021
5,S3,F3,Nurse3,IPV,PMC,D012,Y,OTHER,LEFT_ARM,0.25,V03,2,03MAR2021,03MAR2021
;
run;

data iweb.h33_asiis_vacc_code;
  infile datalines dsd missover;
  input asiis_vacc_code :$4. best_cdc_code :$3.;
  datalines;
DTP,20
HEPB,08
MMR,03
IPV,10
;
run;

data iweb.h33_eligibility_categories;
  infile datalines dsd missover;
  input internal_code :$2. hl7_code :$4.;
  datalines;
V01,V01
V02,V02
V03,V04
;
run;

data iweb.h33_vaccine_funding_source;
  infile datalines dsd missover;
  input funding_source_id hl7_code :$4.;
  datalines;
1,VXC1
2,VXC2
;
run;
