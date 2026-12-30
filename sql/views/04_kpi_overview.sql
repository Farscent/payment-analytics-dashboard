CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.kpi_overview` AS
SELECT
  ROUND(SUM(successful_revenue), 2)
    AS total_revenue,

  ROUND(
    SUM(
      IF(
        transaction_month =
          DATE_TRUNC(CURRENT_DATE('Asia/Jakarta'), MONTH),
        successful_revenue,
        0
      )
    ), 2
  ) AS revenue_this_month,

  COUNT(*) AS total_transactions,

  COUNTIF(payment_status_group = 'success')
    AS successful_transactions,

  ROUND(SUM(successful_revenue), 2)
    AS total_successful_transaction_amount,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(payment_status_group = 'success'),
      COUNT(*)
    ), 2
  ) AS payment_success_rate_pct

FROM `your-project.payment_analytics.fact_transactions`;
