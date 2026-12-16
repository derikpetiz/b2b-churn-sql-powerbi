-- Business question: do newer acquisition cohorts retain better than older ones?
-- Tenure is expressed in whole months since acquisition. The month arithmetic
-- below works in PostgreSQL; in SQLite, replace it with a julianday difference.

WITH cohort AS (
    SELECT
        c.customer_id,
        c.acquisition_month,
        f.month,
        f.active_flag,
        (EXTRACT(YEAR FROM f.month) - EXTRACT(YEAR FROM c.acquisition_month)) * 12
            + EXTRACT(MONTH FROM f.month) - EXTRACT(MONTH FROM c.acquisition_month)
            AS tenure_months
    FROM dim_customer c
    JOIN fact_customer_month f
      ON f.customer_id = c.customer_id
),
cohort_size AS (
    SELECT acquisition_month, COUNT(*) AS cohort_customers
    FROM dim_customer
    GROUP BY acquisition_month
)
SELECT
    co.acquisition_month,
    co.tenure_months,
    cs.cohort_customers,
    SUM(co.active_flag) AS retained_customers,
    ROUND(100.0 * SUM(co.active_flag) / cs.cohort_customers, 1) AS retention_pct
FROM cohort co
JOIN cohort_size cs
  ON cs.acquisition_month = co.acquisition_month
GROUP BY co.acquisition_month, co.tenure_months, cs.cohort_customers
ORDER BY co.acquisition_month, co.tenure_months;
