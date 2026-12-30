CREATE VIEW IF NOT EXISTS `your-project.payment_analytics.fact_transactions` AS
WITH package_lookup AS (
  SELECT
    id,
    ARRAY_AGG(
      STRUCT(name, price)
      ORDER BY name
      LIMIT 1
    )[OFFSET(0)] AS package_info
  FROM `your-project.payment_raw.price_packages`
  WHERE id IS NOT NULL
  GROUP BY id
),

cleaned_transactions AS (
  SELECT
    id AS transaction_id,
    user_id,
    package_id,

    created_at AS transaction_timestamp,
    DATE(created_at, 'Asia/Jakarta')
      AS transaction_date,
    DATE_TRUNC(
      DATE(created_at, 'Asia/Jakarta'),
      MONTH
    ) AS transaction_month,

    COALESCE(total_amount, 0) AS total_amount,

    LOWER(TRIM(COALESCE(payment_status, 'unknown')))
      AS payment_status,

    LOWER(TRIM(COALESCE(payment_type, 'unknown')))
      AS payment_method,

    LOWER(TRIM(COALESCE(fraud_status, '')))
      AS fraud_status,

    status_code,
    status_message

  FROM `your-project.payment_raw.transactions`
),

classified AS (
  SELECT
    *,

    CASE
      WHEN payment_status IN ('settlement', 'success', 'paid')
        THEN 'success'

      WHEN payment_status = 'capture'
        AND fraud_status IN ('', 'accept')
        THEN 'success'

      WHEN payment_status IN ('pending', 'authorize')
        THEN 'pending'

      WHEN payment_status IN ('expire', 'expired')
        THEN 'expired'

      WHEN payment_status = 'deny'
        THEN 'denied'

      WHEN payment_status IN (
        'cancel', 'cancelled', 'failure', 'failed'
      )
        THEN 'failed'

      WHEN payment_status = 'refund'
        THEN 'refunded'

      WHEN payment_status = 'partial_refund'
        THEN 'partially_refunded'

      ELSE 'other'
    END AS payment_status_group

  FROM cleaned_transactions
)

SELECT
  t.transaction_id,
  t.transaction_timestamp,
  t.transaction_date,
  t.transaction_month,

  t.user_id,
  t.package_id,

  COALESCE(
    NULLIF(p.package_info.name, ''),
    t.package_id,
    'Unknown Package'
  ) AS package_name,

  t.total_amount,
  t.payment_method,
  t.payment_status,
  t.payment_status_group,
  t.fraud_status,
  t.status_code,
  t.status_message,

  CASE
    WHEN t.payment_status_group = 'success'
      THEN t.total_amount
    ELSE 0
  END AS successful_revenue,

  CASE
    WHEN t.payment_status_group = 'success'
      THEN 1
    ELSE 0
  END AS success_flag,

  CASE
    WHEN t.payment_status_group IN (
      'failed', 'denied', 'expired'
    )
      THEN 1
    ELSE 0
  END AS failure_flag,

  CASE
    WHEN t.payment_status_group IN (
      'failed', 'denied', 'expired'
    )
      THEN COALESCE(
        NULLIF(TRIM(t.status_message), ''),
        'Reason Not Available'
      )
    ELSE NULL
  END AS failure_reason_proxy

FROM classified t
LEFT JOIN package_lookup p
  ON t.package_id = p.id;
