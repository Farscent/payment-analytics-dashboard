# Payment Analytics Dashboard

A business intelligence portfolio project developed during a RiseIT Consulting client engagement. This repository contains an anonymized GoogleSQL reporting layer for analyzing payment performance in Looker Studio.

![Illustrative dashboard using fictional data](assets/dashboard-demo.png)

*Illustrative dashboard with fictional values and identifiers.*

## Architecture

TiDB operational database → exported tables → BigQuery raw dataset → transaction fact view → reporting views → Looker Studio.

The reporting layer normalizes payment statuses, deduplicates package metadata, uses the Asia/Jakarta reporting timezone, and calculates successful revenue and payment outcomes. The repository includes optional synthetic records for independent exploration.

## SQL views

| View | Description |
| --- | --- |
| [fact_transactions](sql/views/01_fact_transactions.sql) | Transaction-grain foundation |
| [failure_reasons](sql/views/02_failure_reasons.sql) | Failed payment reasons and shares |
| [kpi_monthly](sql/views/03_kpi_monthly.sql) | Monthly transaction and revenue KPIs |
| [kpi_overview](sql/views/04_kpi_overview.sql) | Overall dashboard scorecards |
| [payment_method_analysis](sql/views/05_payment_method_analysis.sql) | Method-level volume, revenue and rates |
| [payment_outcome_distribution](sql/views/06_payment_outcome_distribution.sql) | Success, failure and other/pending breakdown |
| [revenue_by_package](sql/views/07_revenue_by_package.sql) | Package-level revenue |
| [revenue_last_6_months](sql/views/08_revenue_last_6_months.sql) | Rolling six-calendar-month revenue trend |
| [transaction_status_distribution](sql/views/09_transaction_status_distribution.sql) | Detailed status shares |
| [transactions_by_payment_method](sql/views/10_transactions_by_payment_method.sql) | Payment method popularity |

## Getting started

1. Create or select a Google Cloud project with BigQuery enabled.
2. Replace every occurrence of `your-project` in the SQL files with your project ID.
3. Run [the optional demo setup](sql/demo/00_demo_setup.sql) in BigQuery to create the datasets and synthetic source tables. Use the same dataset location for both datasets.
4. Execute the scripts in `sql/views/` in numbered order. The nine reporting views depend on `fact_transactions`.
5. Connect the views to Looker Studio via the BigQuery connector. Use the fact view for transaction-level charts and interactive filters, and reporting views for pre-aggregated reporting.

## Metric definitions

- **Revenue** includes payments classified as successful.
- **Success rate** is successful transactions divided by all transactions.
- **Failure** includes failed, denied and expired transactions.
- **Failure reason** uses the available payment status message.
- **Current month** and historical month boundaries use Asia/Jakarta.

## Data privacy

The BigQuery project and dataset references are generic. All example records and preview values are fictional. No client transaction exports, account credentials, or original dashboard screenshot are distributed with this repository.
