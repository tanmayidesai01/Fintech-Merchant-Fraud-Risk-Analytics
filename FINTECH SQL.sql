-- overall transaction performance
select  s.transaction_status ,
count(*)as total_transactions  from fact_payment p join dim_transaction_status s on p.transaction_status_id=s.transaction_status_id
group by s.transaction_status order by total_transactions desc;
 
 
 -- overall payment success rate
 SELECT
    COUNT(*) AS total_transactions,
    SUM(s.is_successful) AS successful_transactions,
    ROUND(SUM(s.is_successful) * 100.0 /COUNT(*), 2) AS success_rate
FROM fact_payment p
JOIN dim_transaction_status s
    ON p.transaction_status_id =
       s.transaction_status_id;
       
	
	-- merchant performance
    SELECT
    m.merchant_name,
    m.industry,
    m.country,
    m.merchant_status,
    SUM(d.daily_payment_count) AS total_payments,
    SUM(d.daily_successful_payment_count)
        AS successful_payments,
    SUM(d.daily_failed_payment_count)
        AS failed_payments,
    ROUND(
        SUM(d.daily_successful_payment_count)
        * 100.0 /
        NULLIF(SUM(d.daily_payment_count), 0),
        2
    ) AS success_rate
FROM fact_merchant_daily_snapshot d
JOIN dim_merchant m
    ON d.merchant_id = m.merchant_id
GROUP BY
    m.merchant_id,
    m.merchant_name,
    m.industry,
    m.country,
    m.merchant_status
ORDER BY total_payments DESC;


--  Total Fraud cases by its type
SELECT
    fraud_type,
    COUNT(*) AS total_cases
FROM fact_fraud_case
GROUP BY fraud_type
ORDER BY total_cases DESC;
    
	-- total confirmed fraud cases with total amount
    SELECT
    fraud_type,
    COUNT(*) AS total_cases,
    SUM(confirmed_fraud_flag)
        AS confirmed_cases,
    SUM(confirmed_fraud_amount)
        AS fraud_amount
FROM fact_fraud_case
GROUP BY fraud_type
ORDER BY fraud_amount DESC;

       
       -- total amount recovered from confirmed fraud cases
       SELECT
    fraud_type,
    COUNT(*) AS total_cases,
    SUM(confirmed_fraud_flag)
        AS confirmed_cases,
    SUM(confirmed_fraud_amount)
        AS fraud_amount,
    SUM(recovered_amount)
        AS recovered_amount
FROM fact_fraud_case
GROUP BY fraud_type
ORDER BY fraud_amount DESC;

-- total unmatched fraud records
SELECT
    COUNT(*) AS unmatched_fraud_records
FROM fact_fraud_case f
LEFT JOIN fact_payment p
    ON f.payment_id = p.payment_id
WHERE p.payment_id IS NULL;


-- risk category analysis
SELECT
    r.risk_category,
    r.risk_reason,
    COUNT(*) AS total_cases
FROM fact_fraud_case f
JOIN dim_risk_reason r
    ON f.risk_reason_id = r.risk_reason_id
GROUP BY
    r.risk_category,
    r.risk_reason
ORDER BY total_cases DESC;
       
       -- Refund analysis by amount,reason,its status
       SELECT
    refund_reason,
    refund_status,
    COUNT(*) AS total_refunds,
    SUM(refund_amount) AS refund_amount
FROM fact_refund
GROUP BY
    refund_reason,
    refund_status
ORDER BY refund_amount DESC;


-- Total successfull refund
       SELECT
    COUNT(*) AS total_successfull_refunds,
    SUM(refund_amount) AS refund_amount
FROM fact_refund
where refund_status = 'succeeded';


-- Total refund failed
select 
    COUNT(*) AS total_failed_refunds,
    SUM(refund_amount) AS refund_amount
FROM fact_refund
where refund_status = 'failed';


-- Refund success rate 
select count(*)as total_refund_requests,
sum(case when refund_status='succeeded'then 1 else 0 end )as successful_refunds,
sum(case when refund_status= 'failed'then 1 else 0 end )as failed_refunds,
round(sum(case when refund_status = 'succeeded'then 1 else 0 end)*100.0/count(*),2)as refund_success_rate
from fact_refund;
  
  
  -- Dispute Reasons and their monetary losses 
  SELECT
    dispute_reason,
    dispute_outcome,
    COUNT(*) AS total_disputes,
    SUM(dispute_amount) AS dispute_amount,
    SUM(chargeback_amount) AS chargeback_amount,
    SUM(dispute_fee_amount) AS dispute_fees
FROM fact_dispute
GROUP BY
    dispute_reason,
    dispute_outcome
ORDER BY chargeback_amount DESC;


-- Merchant payout performance and  financial deduction
SELECT
    settlement_status,
    COUNT(*) AS total_settlements,
    SUM(settlement_gross_amount) AS gross_amount,
    SUM(settlement_fee_amount) AS processing_fees,
    SUM(settlement_refund_amount) AS refunds,
    SUM(settlement_chargeback_amount) AS chargebacks,
    SUM(settlement_net_amount) AS net_settlement
FROM fact_settlement
GROUP BY settlement_status;


-- Top 10 merchant by refund amount
select m.merchant_name,count(r.refund_id)as total_refunds,
sum(r.refund_amount)as total_refund_amount 
from fact_refund r join dim_merchant m on r.merchant_id= m.merchant_id
group by m.merchant_id,m.merchant_name
order by total_refund_amount desc
limit 10;

-- Merchant with low success rate 
SELECT
    m.merchant_name,
    COUNT(*) AS total_attempts,
    SUM(s.is_successful) AS successful,
    ROUND(
        SUM(s.is_successful) * 100.0 /
        COUNT(*), 2
    ) AS success_rate
FROM fact_payment p
JOIN dim_merchant m
    ON p.merchant_id = m.merchant_id
JOIN dim_transaction_status s
    ON p.transaction_status_id =
       s.transaction_status_id
GROUP BY m.merchant_id, m.merchant_name
HAVING COUNT(*) >= 5
ORDER BY success_rate ASC;

-- Attemps taken by customers to complete the payment 
SELECT
    attempt_number,
    COUNT(*) AS payment_attempts,
    COUNT(DISTINCT payment_intent_id)
        AS unique_payment_intents
FROM fact_payment
GROUP BY attempt_number
ORDER BY attempt_number;




