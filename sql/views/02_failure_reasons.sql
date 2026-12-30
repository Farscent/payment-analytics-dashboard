CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.failure_reasons` AS
SELECT
  failure_reason_proxy AS failure_reason,
  COUNT(*) AS failed_transactions,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNT(*),
      SUM(COUNT(*)) OVER ()
    ), 2
  ) AS percentage

FROM `your-project.payment_analytics.fact_transactions`

WHERE failure_flag = 1

GROUP BY failure_reason_proxy;
