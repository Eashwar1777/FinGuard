-- Finguard Metrics

SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'transactions'
ORDER BY ordinal_position;

SELECT COUNT(*) AS total_columns
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'transactions';

SELECT COUNT(*) AS existing_transactions
FROM public.transactions;

SELECT
    COUNT(*) AS total_transactions,

    COUNT(*) FILTER (
        WHERE is_fraud = 1
    ) AS fraud_transactions,

    COUNT(*) FILTER (
        WHERE is_flagged_fraud = 1
    ) AS flagged_transactions,

    SUM(amount) AS total_transaction_value,

    SUM(amount) FILTER (
        WHERE is_fraud = 1
    ) AS fraud_transaction_value,

    COUNT(*) FILTER (
        WHERE destination_is_merchant = 1
    ) AS merchant_transactions

FROM public.transactions;

--Check Transaction Types
SELECT
    transaction_type,
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (
        WHERE is_fraud = 1
    ) AS fraud_transactions,
    SUM(amount) AS total_transaction_value,
    SUM(amount) FILTER (
        WHERE is_fraud = 1
    ) AS fraud_transaction_value

FROM public.transactions

GROUP BY transaction_type
ORDER BY fraud_transactions DESC;

--Database Quality Check
SELECT
    COUNT(*) AS total_rows,

    COUNT(*) FILTER (
        WHERE destination_balance_change IS NULL
    ) AS destination_change_nulls,

    COUNT(*) FILTER (
        WHERE destination_balance_change_ratio IS NULL
    ) AS destination_ratio_nulls,

    COUNT(*) FILTER (
        WHERE amount_to_origin_balance_ratio IS NULL
    ) AS amount_origin_ratio_nulls,

    COUNT(*) FILTER (
        WHERE origin_balance_change_ratio IS NULL
    ) AS origin_ratio_nulls,

    COUNT(*) FILTER (
        WHERE destination_balance_was_zero IS NULL
    ) AS destination_zero_indicator_nulls,

    COUNT(*) FILTER (
        WHERE destination_balance_increased IS NULL
    ) AS destination_increase_indicator_nulls,

    COUNT(*) FILTER (
        WHERE destination_is_merchant = 1
          AND destination_balance_change IS NOT NULL
    ) AS merchant_balance_errors

FROM public.transactions;