-- Business question: is the retained base expanding or quietly shrinking?
-- Window functions compare each active account with its previous month.
-- Net revenue retention here excludes new logos: only accounts active in
-- both months enter the calculation.

WITH movement AS (
    SELECT
        c.segment,
        f.month,
        f.customer_id,
        f.mrr,
        LAG(f.mrr) OVER (
            PARTITION BY f.customer_id
            ORDER BY f.month
        ) AS previous_mrr,
        f.active_flag,
        LAG(f.active_flag) OVER (
            PARTITION BY f.customer_id
            ORDER BY f.month
        ) AS previous_active
    FROM fact_customer_month f
    JOIN dim_customer c
      ON c.customer_id = f.customer_id
)
SELECT
    segment,
    month,
    COUNT(*) AS retained_accounts,
    ROUND(SUM(previous_mrr), 2) AS starting_mrr,
    ROUND(SUM(mrr), 2) AS ending_mrr,
    ROUND(SUM(CASE WHEN mrr > previous_mrr THEN mrr - previous_mrr ELSE 0 END), 2)
        AS expansion_mrr,
    ROUND(SUM(CASE WHEN mrr < previous_mrr THEN previous_mrr - mrr ELSE 0 END), 2)
        AS contraction_mrr,
    ROUND(100.0 * SUM(mrr) / SUM(previous_mrr), 2) AS net_revenue_retention_pct
FROM movement
WHERE previous_mrr IS NOT NULL
  AND active_flag = 1
  AND previous_active = 1
GROUP BY segment, month
ORDER BY month, segment;
