CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.revenue_last_6_months` AS
WITH months AS (
  SELECT month_start
  FROM UNNEST(
    GENERATE_DATE_ARRAY(
      DATE_SUB(
        DATE_TRUNC(CURRENT_DATE('Asia/Jakarta'), MONTH),
        INTERVAL 5 MONTH
      ),
      DATE_TRUNC(CURRENT_DATE('Asia/Jakarta'), MONTH),
      INTERVAL 1 MONTH
    )
  ) AS month_start
)

SELECT
  m.month_start AS revenue_month,

  COALESCE(
    ROUND(SUM(t.successful_revenue), 2),
    0
  ) AS total_revenue,

  COUNTIF(t.payment_status_group = 'success')
    AS successful_transactions

FROM months m
LEFT JOIN `your-project.payment_analytics.fact_transactions` t
  ON t.transaction_month = m.month_start

GROUP BY m.month_start;
