-- FinGuard | SQL Analysis 07
-- Combined transaction characteristics by fraud label
-- Scope: CASH_OUT and TRANSFER

WITH combined_metrics AS (

    SELECT
        transaction_type,
        is_fraud,

        COUNT(*) AS total_transactions,

        -- Sender account behaviour
        COUNT(*) FILTER (
            WHERE origin_balance_emptied = 1
        ) AS sender_emptied_count,

        COUNT(*) FILTER (
            WHERE origin_balance_was_zero = 1
        ) AS zero_origin_balance_count,

        -- Recipient account behaviour
        COUNT(destination_balance_was_zero)
            AS observable_destination_transactions,

        COUNT(*) FILTER (
            WHERE destination_balance_was_zero = 1
        ) AS zero_destination_balance_count,

        COUNT(destination_balance_increased)
            AS observable_destination_increase_transactions,

        COUNT(*) FILTER (
            WHERE destination_balance_increased = 1
        ) AS destination_increased_count,

        COUNT(*) FILTER (
            WHERE destination_balance_increased = 0
        ) AS destination_not_increased_count,

        -- Transaction amount relative to sender balance
        COUNT(amount_to_origin_balance_ratio)
            AS valid_amount_ratio_transactions,

        COUNT(*) FILTER (
            WHERE amount_to_origin_balance_ratio >= 1
        ) AS amount_at_least_origin_balance_count,

        -- Combined transaction characteristics
        COUNT(*) FILTER (
            WHERE origin_balance_emptied = 1
              AND destination_balance_was_zero = 1
              AND destination_balance_increased = 0
        ) AS combined_pattern_count,

        AVG(amount) AS average_transaction_amount

    FROM public.transactions

    WHERE transaction_type IN ('CASH_OUT', 'TRANSFER')

    GROUP BY
        transaction_type,
        is_fraud
)

SELECT
    transaction_type,
    is_fraud,
    total_transactions,

    sender_emptied_count,

    ROUND(
        100.0 * sender_emptied_count
        / NULLIF(total_transactions, 0),
        4
    ) AS sender_depletion_rate_pct,

    zero_origin_balance_count,

    ROUND(
        100.0 * zero_origin_balance_count
        / NULLIF(total_transactions, 0),
        4
    ) AS zero_origin_balance_rate_pct,

    zero_destination_balance_count,

    ROUND(
        100.0 * zero_destination_balance_count
        / NULLIF(observable_destination_transactions, 0),
        4
    ) AS zero_destination_balance_rate_pct,

    destination_increased_count,

    ROUND(
        100.0 * destination_increased_count
        / NULLIF(observable_destination_increase_transactions, 0),
        4
    ) AS destination_increase_rate_pct,

    amount_at_least_origin_balance_count,

    ROUND(
        100.0 * amount_at_least_origin_balance_count
        / NULLIF(valid_amount_ratio_transactions, 0),
        4
    ) AS amount_to_balance_ratio_ge_1_pct,

    combined_pattern_count,

    ROUND(
        100.0 * combined_pattern_count
        / NULLIF(total_transactions, 0),
        4
    ) AS combined_pattern_rate_pct,

    ROUND(average_transaction_amount, 2)
        AS average_transaction_amount

FROM combined_metrics

ORDER BY
    transaction_type,
    is_fraud DESC;