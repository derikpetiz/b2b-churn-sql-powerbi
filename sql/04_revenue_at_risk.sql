-- Business question: which active accounts should Customer Success call first?
-- Risk signals in the latest month: low usage, many support tickets, or a
-- late payment. Accounts are ranked by MRR so revenue impact leads the queue.

WITH latest AS (
    SELECT MAX(month) AS latest_month
    FROM fact_customer_month
),
scored AS (
    SELECT
        c.customer_id,
        c.segment,
        c.region,
        c.industry,
        f.mrr,
        f.usage_score,
        f.support_tickets,
        f.late_payment_flag,
        (CASE WHEN f.usage_score < 40 THEN 2 ELSE 0 END)
            + (CASE WHEN f.support_tickets >= 5 THEN 1 ELSE 0 END)
            + (CASE WHEN f.late_payment_flag = 1 THEN 1 ELSE 0 END) AS risk_score
    FROM fact_customer_month f
    JOIN dim_customer c
      ON c.customer_id = f.customer_id
    JOIN latest l
      ON l.latest_month = f.month
    WHERE f.active_flag = 1
)
SELECT
    customer_id,
    segment,
    region,
    industry,
    mrr,
    usage_score,
    support_tickets,
    late_payment_flag,
    risk_score,
    RANK() OVER (ORDER BY risk_score DESC, mrr DESC) AS action_priority
FROM scored
WHERE risk_score >= 2
ORDER BY action_priority;
