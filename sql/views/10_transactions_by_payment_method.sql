CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.transactions_by_payment_method` AS
SELECT
  payment_method,

  COUNT(*) AS total_transactions,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNT(*),
      SUM(COUNT(*)) OVER ()
    ), 2
  ) AS percentage

FROM `your-project.payment_analytics.fact_transactions`

GROUP BY payment_method;
