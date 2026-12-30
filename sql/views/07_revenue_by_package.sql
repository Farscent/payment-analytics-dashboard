CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.revenue_by_package` AS
SELECT
  package_id,
  package_name,
  COUNT(*) AS total_transactions,
  COUNTIF(payment_status_group = 'success')
    AS successful_transactions,
  ROUND(SUM(successful_revenue), 2)
    AS total_revenue
FROM `your-project.payment_analytics.fact_transactions`
GROUP BY package_id, package_name;
