-- FinGuard | SQL Analysis 05
-- Recipient account behaviour by transaction type and fraud label

WITH destination_metrics AS (

    SELECT
        transaction_type,
        is_fraud,

        COUNT(*) AS total_transactions,

        COUNT(*) FILTER (
            WHERE destination_is_merchant = 1
        ) AS merchant_destination_transactions,

        COUNT(destination_balance_change)
            AS observable_destination_balances,

        COUNT(*) FILTER (
            WHERE destination_balance_increased = 1
        ) AS destination_balance_increased,

        COUNT(*) FILTER (
            WHERE destination_balance_was_zero = 1
        ) AS zero_starting_destination_balances,

        AVG(destination_balance_change)
            AS average_destination_balance_change

    FROM public.transactions

    GROUP BY
        transaction_type,
        is_fraud
)

SELECT
    transaction_type,
    is_fraud,
    total_transactions,

    merchant_destination_transactions,

    ROUND(
        100.0 * merchant_destination_transactions
        / NULLIF(total_transactions, 0),
        4
    ) AS merchant_destination_rate_pct,

    observable_destination_balances,

    destination_balance_increased,

    ROUND(
        100.0 * destination_balance_increased
        / NULLIF(observable_destination_balances, 0),
        4
    ) AS destination_balance_increase_rate_pct,

    zero_starting_destination_balances,

    ROUND(
        average_destination_balance_change,
        2
    ) AS average_destination_balance_change

FROM destination_metrics

ORDER BY
    transaction_type,
    is_fraud DESC;