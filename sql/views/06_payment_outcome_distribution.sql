CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.payment_outcome_distribution` AS
WITH outcomes AS (
  SELECT
    CASE
      WHEN success_flag = 1 THEN 'Success'
      WHEN failure_flag = 1 THEN 'Failure'
      ELSE 'Other / Pending'
    END AS payment_outcome
  FROM `your-project.payment_analytics.fact_transactions`
)

SELECT
  payment_outcome,
  COUNT(*) AS total_transactions,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNT(*),
      SUM(COUNT(*)) OVER ()
    ), 2
  ) AS percentage

FROM outcomes

GROUP BY payment_outcome;
