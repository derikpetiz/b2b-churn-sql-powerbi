"""Generate a deterministic, fully synthetic B2B subscription dataset.

No real customer, employer, or personal data is used. The output is designed
for a portfolio project that demonstrates SQL analysis and Power BI modelling
for churn, retention, expansion, and revenue-at-risk questions.
"""

from __future__ import annotations

import csv
import random
from datetime import date
from pathlib import Path

random.seed(42)
OUT = Path(__file__).resolve().parent

SEGMENTS = {
    "PME": {"share": 0.55, "mrr": (450, 1800), "churn": 0.028},
    "Mid-Market": {"share": 0.32, "mrr": (1800, 6500), "churn": 0.017},
    "Enterprise": {"share": 0.13, "mrr": (6500, 22000), "churn": 0.008},
}
REGIONS = ["Nordeste", "Sudeste", "Sul", "Centro-Oeste", "Norte"]
INDUSTRIES = ["Logística", "Varejo", "Indústria", "Serviços", "Saúde", "Agronegócio"]


def month_range(start: date, count: int) -> list[date]:
    months = []
    year, month = start.year, start.month
    for _ in range(count):
        months.append(date(year, month, 1))
        month += 1
        if month == 13:
            year += 1
            month = 1
    return months


def pick_segment() -> str:
    draw = random.random()
    cumulative = 0.0
    for segment, cfg in SEGMENTS.items():
        cumulative += cfg["share"]
        if draw <= cumulative:
            return segment
    return "Enterprise"


months = month_range(date(2025, 1, 1), 18)
customers = []
monthly_rows = []

for customer_id in range(1, 261):
    segment = pick_segment()
    cfg = SEGMENTS[segment]
    acquisition_idx = random.choices(range(0, 13), weights=[14 - i for i in range(13)])[0]
    base_mrr = random.uniform(*cfg["mrr"])
    health = random.betavariate(5, 2.5)  # higher is healthier
    customers.append(
        {
            "customer_id": customer_id,
            "segment": segment,
            "region": random.choice(REGIONS),
            "industry": random.choice(INDUSTRIES),
            "acquisition_month": months[acquisition_idx].isoformat(),
            "contract_type": random.choice(["Mensal", "Anual", "Anual", "Plurianual"]),
        }
    )

    mrr = base_mrr
    usage_base = random.uniform(45, 100)
    alive = True
    for idx in range(acquisition_idx, len(months)):
        if not alive:
            break
        tenure = idx - acquisition_idx
        # Expansion for healthy accounts, contraction for unhealthy ones.
        drift = random.gauss(0.012 if health > 0.62 else -0.006, 0.025)
        if tenure > 0:
            mrr = max(180.0, mrr * (1 + drift))
        usage = max(2.0, min(100.0, usage_base * (0.55 + 0.55 * health) + random.gauss(0, 7)))
        tickets = max(0, round(random.gauss(1.2 + 4.5 * (1 - health), 1.4)))
        late_payment = 1 if random.random() < 0.04 + 0.16 * (1 - health) else 0

        churn_hazard = cfg["churn"] * (1.9 - 1.5 * health)
        if usage < 35:
            churn_hazard *= 2.1
        if tickets >= 5:
            churn_hazard *= 1.6
        if late_payment:
            churn_hazard *= 1.5
        churned = 1 if tenure >= 2 and random.random() < churn_hazard else 0

        monthly_rows.append(
            {
                "month": months[idx].isoformat(),
                "customer_id": customer_id,
                "mrr": round(mrr, 2),
                "active_flag": 0 if churned else 1,
                "churned_flag": churned,
                "usage_score": round(usage, 1),
                "support_tickets": tickets,
                "late_payment_flag": late_payment,
            }
        )
        if churned:
            alive = False

with (OUT / "dim_customer.csv").open("w", newline="", encoding="utf-8") as fh:
    writer = csv.DictWriter(fh, fieldnames=list(customers[0]))
    writer.writeheader()
    writer.writerows(customers)

with (OUT / "fact_customer_month.csv").open("w", newline="", encoding="utf-8") as fh:
    writer = csv.DictWriter(fh, fieldnames=list(monthly_rows[0]))
    writer.writeheader()
    writer.writerows(monthly_rows)

print(f"customers={len(customers)} monthly_rows={len(monthly_rows)}")
