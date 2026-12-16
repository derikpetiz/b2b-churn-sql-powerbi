# Power BI dashboard spec: B2B churn, retention and revenue at risk

Synthetic data only. The dashboard is designed to answer, in order:
where revenue is leaking, which accounts need action first, and whether the
retained base is expanding.

## Page 1: Executive view

- KPI cards: Active MRR, Active Customers, Monthly Churn %, Churned MRR,
  Revenue at Risk, Accounts at Risk.
- Line chart: Active MRR and Churned MRR by month.
- Bar chart: churn rate by segment, sorted descending.
- Bar chart: churned MRR by region and industry.
- Slicers: month, segment, region, industry, contract type.

## Page 2: Account action queue

- Table ranked by risk score, then MRR: customer, segment, region, industry,
  MRR, usage score, support tickets, late payment flag.
- Scatter chart: usage score (x) versus MRR (y), bubble size = support
  tickets, colour = segment. The dangerous quadrant is low usage, high MRR.
- Conditional formatting: usage below 40 in red, tickets at 5 or more in
  amber, late payment highlighted.

## Page 3: Cohorts and expansion

- Cohort retention matrix: acquisition month rows, tenure in months columns,
  retention % as values with a green-to-red scale.
- Waterfall-style view by segment: starting MRR, expansion, contraction,
  ending MRR for retained accounts.
- Net revenue retention % by segment and month.

## Modelling notes

- Star schema: `dim_customer` filters `fact_customer_month`; a date table
  filters `fact_customer_month[month]`.
- Grain of the fact table is one row per customer per month. Every measure
  respects that grain; customer counts use DISTINCTCOUNT, never row counts.
- The risk rule is intentionally transparent and explainable to a commercial
  team. It is a prioritisation heuristic, not a predictive model.
