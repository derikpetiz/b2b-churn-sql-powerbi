-- Business question: where is churn concentrated, in customers and in revenue?
-- Grain: one row per segment. Churned MRR uses the MRR in the churn month.

WITH customer_outcome AS (
    SELECT
        c.customer_id,
        c.segment,
        MAX(f.churned_flag) AS churned,
        SUM(CASE WHEN f.churned_flag = 1 THEN f.mrr ELSE 0 END) AS churned_mrr
    FROM dim_customer c
    JOIN fact_customer_month f
      ON f.customer_id = c.customer_id
    GROUP BY c.customer_id, c.segment
)
SELECT
    segment,
    COUNT(*) AS customers,
    SUM(churned) AS churned_customers,
    ROUND(100.0 * SUM(churned) / COUNT(*), 1) AS churn_rate_pct,
    ROUND(SUM(churned_mrr), 2) AS churned_mrr
FROM customer_outcome
GROUP BY segment
ORDER BY churn_rate_pct DESC;
