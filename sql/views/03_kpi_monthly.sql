CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.kpi_monthly` AS
SELECT
  transaction_month,

  COUNT(*) AS total_transactions,

  COUNTIF(payment_status_group = 'success')
    AS successful_transactions,

  COUNTIF(failure_flag = 1)
    AS failed_transactions,

  ROUND(SUM(successful_revenue), 2)
    AS total_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(payment_status_group = 'success'),
      COUNT(*)
    ), 2
  ) AS success_rate_pct

FROM `your-project.payment_analytics.fact_transactions`

GROUP BY transaction_month;
