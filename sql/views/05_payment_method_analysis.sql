CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.payment_method_analysis` AS
SELECT
  payment_method,

  COUNT(*) AS total_transactions,

  COUNTIF(success_flag = 1)
    AS successful_transactions,

  COUNTIF(failure_flag = 1)
    AS failed_transactions,

  COUNTIF(
    success_flag = 0 AND failure_flag = 0
  ) AS other_transactions,

  ROUND(SUM(successful_revenue), 2)
    AS total_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(success_flag = 1),
      COUNT(*)
    ), 2
  ) AS success_rate_pct,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(failure_flag = 1),
      COUNT(*)
    ), 2
  ) AS failure_rate_pct

FROM `your-project.payment_analytics.fact_transactions`

GROUP BY payment_method;
