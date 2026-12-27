-- FinGuard | SQL Analysis 03
-- Fraud trends across simulation-step windows

WITH step_metrics AS (

    SELECT
        ((step - 1) / 24) + 1 AS step_window,

        MIN(step) AS first_step,
        MAX(step) AS last_step,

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
        ) AS fraud_transaction_value

    FROM public.transactions

    GROUP BY ((step - 1) / 24) + 1
)

SELECT
    step_window,
    first_step,
    last_step,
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
        / NULLIF(
            SUM(fraud_transaction_value) OVER (),
            0
        ),
        4
    ) AS share_of_all_fraud_value_pct

FROM step_metrics

ORDER BY step_window;