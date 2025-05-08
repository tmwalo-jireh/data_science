CREATE OR REPLACE FUNCTION public.proc_pmp_messages(var_time text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE

BEGIN

RAISE NOTICE 'loading the data';

INSERT INTO data_science.tbl_pmp_extracts
SELECT 
    t1."patientId",
    t2."phoneNumber" AS phone_no,
    (NULL)::integer AS template_id,
    now() AS date_created,
    1 AS message_type,
    t1."outstandingAmount" AS amount_outstanding,
    t1."loanDueDate" AS expected_repay_time,
    t1."updatedAt" AS loan_time,
    current_date - t1."loanDueDate"::date AS days_past_due,
    'jireh-health' AS provider_name,
    '000000' AS message_sender,
    t3."totalCreditLimitAmount" AS current_limit,
    t1.id
FROM 
    (SELECT id, "patientId", "updatedAt", amount, "outstandingAmount", "loanDueDate" 
     FROM loan 
     WHERE status::text LIKE '%PAID%') t1
LEFT JOIN 
    (SELECT * FROM patient) t2
    ON t1."patientId" = t2."id"
LEFT JOIN 
    (WITH ranked_limits AS (
        SELECT 
            "patientId",
            "totalCreditLimitAmount",
            ROW_NUMBER() OVER (PARTITION BY "patientId" ORDER BY "updatedAt" DESC) AS rn
        FROM patient_credit_limit
     )
     SELECT 
         "patientId",
         "totalCreditLimitAmount"
     FROM ranked_limits
     WHERE rn = 1) t3
    ON t1."patientId" = t3."patientId";

RAISE NOTICE 'setting the message ID';

update tbl_pmp_extracts set template_id = (case 
when current_date-loan_time::Date= 4 and expected_repay_time::date-loan_time::date = 7 then 1
when current_date-loan_time::Date= 6 and expected_repay_time::date-loan_time::date = 7 then 2

when current_date-loan_time::Date = 7 and expected_repay_time::date-loan_time::date = 14 then 3
when current_date-loan_time::Date = 11 and expected_repay_time::date-loan_time::date = 14 then 4
when current_date-loan_time::Date = 13 and expected_repay_time::date-loan_time::date = 14 then 5

when current_date-loan_time::Date = 7 and expected_repay_time::date-loan_time::date = 30 then 6
when current_date-loan_time::Date = 15 and expected_repay_time::date-loan_time::date = 30 then 7
when current_date-loan_time::Date = 23 and expected_repay_time::date-loan_time::date = 30 then 8
when current_date-loan_time::Date = 27 and expected_repay_time::date-loan_time::date = 30 then 9
when current_date-loan_time::Date = 29 and expected_repay_time::date-loan_time::date = 30 then 10


when days_past_due = 1 then 11
when days_past_due = 5 then 12
when days_past_due = 10 then 13
when days_past_due = 15 then 14
when days_past_due = 20 then 15
when days_past_due = 25 then 16
when days_past_due = 30 then 17
when days_past_due = 33 then 18
when days_past_due = 35 then 19
when days_past_due = 40 then 20
when days_past_due = 45 then 21
when days_past_due = 50 then 22
when days_past_due = 55 then 23
when days_past_due = 57 then 24
when days_past_due = 60 then 25
when days_past_due = 63 then 26
when days_past_due = 65 then 27
when days_past_due = 70 then 28
when days_past_due = 80 then 29
when days_past_due = 90 then 30
when days_past_due = 100 then 31
when days_past_due = 115 then 32
when days_past_due = 130 then 33
when days_past_due = 150 then 34
when days_past_due = 160 then 35
when days_past_due = 170 then 36
when days_past_due = 173 then 37
when days_past_due = 177 then 38
when days_past_due = 180 then 39
else -10 end) where date_created::date = current_date;



RAISE NOTICE 'Deleting other guys';
delete from tbl_pmp_extracts where template_id = -10 and date_created::date = current_date;

/*
RAISE NOTICE 'inserting into the table to go out';

truncate table tbl_notifications_new;


raise notice 'Sending to everyone';

insert into tbl_notifications_new (destination,template_id,date_created,message_type,message_params, provider_name, message_sender)
select subscriber_fk destination,template_id,date_created,message_type,jsonb_build_object ('amount_outstanding',amount_outstanding,'expected_repay_time',
'due_date_pls_40',expected_repay_time::date+40,'due_date_pls_70',expected_repay_time::date+70,'due_date_pls_100',expected_repay_time::date+100,
'due_date_pls_110',expected_repay_time::date+110,
expected_repay_time::date,'outstanding_days',days_past_due,'reduced_limit1',current_limit),provider_name, message_sender from tbl_pmp_extracts
where date_created::date = current_Date and subscriber_fk is not null;


*/

END;
$function$
;
