-- Optional demo setup: replace your-project with a BigQuery project you control.
-- All records and identifiers below are fictional.
CREATE SCHEMA IF NOT EXISTS `your-project.payment_raw` OPTIONS(location = 'US');
CREATE SCHEMA IF NOT EXISTS `your-project.payment_analytics` OPTIONS(location = 'US');

CREATE TABLE IF NOT EXISTS `your-project.payment_raw.price_packages` AS
SELECT * FROM UNNEST([
  STRUCT('PKG-01' AS id, 'Starter' AS name, 150000 AS price),
  STRUCT('PKG-02' AS id, 'Standard' AS name, 300000 AS price),
  STRUCT('PKG-03' AS id, 'Premium' AS name, 500000 AS price)
]);

CREATE TABLE IF NOT EXISTS `your-project.payment_raw.transactions` AS
SELECT
  CONCAT('DEMO-TXN-', CAST(n AS STRING)) AS id,
  CONCAT('DEMO-USER-', CAST(MOD(n, 40) + 1 AS STRING)) AS user_id,
  FORMAT('PKG-%02d', MOD(n, 3) + 1) AS package_id,
  TIMESTAMP(DATE_SUB(CURRENT_DATE('Asia/Jakarta'), INTERVAL MOD(n, 170) DAY), 'Asia/Jakarta') AS created_at,
  [150000, 300000, 500000][OFFSET(MOD(n, 3))] AS total_amount,
  CASE MOD(n, 10)
    WHEN 0 THEN 'pending'
    WHEN 1 THEN 'deny'
    WHEN 2 THEN 'expire'
    WHEN 3 THEN 'failure'
    ELSE 'settlement'
  END AS payment_status,
  ['bank_transfer', 'credit_card', 'qris', 'e_wallet'][OFFSET(MOD(n, 4))] AS payment_type,
  'accept' AS fraud_status,
  CASE WHEN MOD(n, 10) BETWEEN 1 AND 3 THEN '400' ELSE '200' END AS status_code,
  CASE MOD(n, 10)
    WHEN 1 THEN 'Payment declined'
    WHEN 2 THEN 'Payment expired'
    WHEN 3 THEN 'Processing error'
    ELSE NULL
  END AS status_message
FROM UNNEST(GENERATE_ARRAY(1, 180)) AS n;
