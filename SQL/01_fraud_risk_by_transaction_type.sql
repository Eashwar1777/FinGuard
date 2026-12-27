-- FinGuard | SQL Analysis 01
-- Fraud risk by transaction type

WITH type_metrics AS (

    SELECT
        transaction_type,
        COUNT(*) AS total_transactions,

        COUNT(*) FILTER (
            WHERE is_fraud = 1
        ) AS fraud_transactions,

        SUM(amount) AS total_transaction_value,

        COALESCE(
            SUM(amount) FILTER (
                WHERE is_fraud = 1
            ), 0
        ) AS fraud_transaction_value,

        COUNT(*) FILTER (
            WHERE is_flagged_fraud = 1
        ) AS flagged_transactions

    FROM public.transactions
    GROUP BY transaction_type
)

SELECT
    transaction_type,
    total_transactions,
    fraud_transactions,

    ROUND(
        100.0 * fraud_transactions
        / NULLIF(total_transactions, 0), 4
    ) AS fraud_rate_pct,

    total_transaction_value,
    fraud_transaction_value,

    ROUND(
        100.0 * fraud_transaction_value
        / NULLIF(total_transaction_value, 0), 4
    ) AS fraud_value_share_within_type_pct,

    ROUND(
        100.0 * fraud_transaction_value
        / NULLIF(SUM(fraud_transaction_value) OVER (), 0), 4
    ) AS share_of_all_fraud_value_pct,

    flagged_transactions

FROM type_metrics
ORDER BY fraud_transactions DESC;
