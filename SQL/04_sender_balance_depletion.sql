-- FinGuard | SQL Analysis 04
-- Sender account depletion analysis

SELECT
    transaction_type,
    is_fraud,

    COUNT(*) AS total_transactions,

    COUNT(*) FILTER (
        WHERE origin_balance_emptied = 1
    ) AS emptied_sender_accounts,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE origin_balance_emptied = 1
        )
        / NULLIF(COUNT(*), 0),
        4
    ) AS sender_depletion_rate_pct,

    COUNT(*) FILTER (
        WHERE origin_balance_was_zero = 1
    ) AS zero_starting_balance_transactions,

    ROUND(
        AVG(amount),
        2
    ) AS average_transaction_amount

FROM public.transactions

GROUP BY
    transaction_type,
    is_fraud

ORDER BY
    transaction_type,
    is_fraud DESC;