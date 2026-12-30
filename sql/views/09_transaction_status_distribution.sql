CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.transaction_status_distribution` AS
SELECT
  payment_status_group,
  COUNT(*) AS total_transactions,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNT(*),
      SUM(COUNT(*)) OVER ()
    ), 2
  ) AS percentage

FROM `your-project.payment_analytics.fact_transactions`

GROUP BY payment_status_group;
