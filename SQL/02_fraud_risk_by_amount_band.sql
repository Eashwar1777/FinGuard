-- FinGuard | SQL Analysis 02
-- Fraud risk and value concentration by transaction amount

WITH banded_transactions AS (

    SELECT
        CASE
            WHEN amount < 1000
                THEN 'Below 1,000'
            WHEN amount < 10000
                THEN '1,000 to <10,000'
            WHEN amount < 100000
                THEN '10,000 to <100,000'
            WHEN amount < 1000000
                THEN '100,000 to <1,000,000'
            ELSE '1,000,000+'
        END AS amount_band,

        CASE
            WHEN amount < 1000 THEN 1
            WHEN amount < 10000 THEN 2
            WHEN amount < 100000 THEN 3
            WHEN amount < 1000000 THEN 4
            ELSE 5
        END AS band_order,

        amount,
        is_fraud

    FROM public.transactions
),

band_metrics AS (

    SELECT
        amount_band,
        band_order,

        COUNT(*) AS total_transactions,

        COUNT(*) FILTER (
            WHERE is_fraud = 1
        ) AS fraud_transactions,

        SUM(amount) AS total_transaction_value,

        COALESCE(
            SUM(amount) FILTER (
                WHERE is_fraud = 1
            ),
            0
        ) AS fraud_transaction_value,

        AVG(amount) AS average_transaction_value

    FROM banded_transactions

    GROUP BY amount_band, band_order
)

SELECT
    amount_band,
    total_transactions,
    fraud_transactions,

    ROUND(
        100.0 * fraud_transactions
        / NULLIF(total_transactions, 0),
        4
    ) AS fraud_rate_pct,

    total_transaction_value,
    fraud_transaction_value,

    ROUND(
        100.0 * fraud_transaction_value
        / NULLIF(total_transaction_value, 0),
        4
    ) AS fraud_value_share_within_band_pct,

    ROUND(
        100.0 * fraud_transaction_value
        / NULLIF(
            SUM(fraud_transaction_value) OVER (),
            0
        ),
        4
    ) AS share_of_all_fraud_value_pct,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value

FROM band_metrics
ORDER BY band_order;