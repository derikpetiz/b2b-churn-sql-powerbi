-- Business question: how do churn and recurring revenue move month by month?
-- The churn denominator is the customer base present in the month, so the
-- rate is not distorted by new acquisitions entering in later months.

SELECT
    month,
    COUNT(*) AS customer_base,
    SUM(active_flag) AS active_customers,
    SUM(churned_flag) AS churned_customers,
    ROUND(100.0 * SUM(churned_flag) / COUNT(*), 2) AS monthly_churn_pct,
    ROUND(SUM(CASE WHEN active_flag = 1 THEN mrr ELSE 0 END), 2) AS active_mrr,
    ROUND(SUM(CASE WHEN churned_flag = 1 THEN mrr ELSE 0 END), 2) AS churned_mrr
FROM fact_customer_month
GROUP BY month
ORDER BY month;
