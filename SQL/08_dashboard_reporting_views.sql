-- FinGuard | Power BI Reporting Layer
-- Create analytics schema

CREATE SCHEMA IF NOT EXISTS analytics;


-- VIEW 01: Executive overview KPIs

CREATE OR REPLACE VIEW analytics.vw_overview_kpis AS

SELECT
    COUNT(*) AS total_transactions,

    COUNT(*) FILTER (
        WHERE is_fraud = 1
    ) AS fraud_transactions,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE is_fraud = 1
        ) / NULLIF(COUNT(*), 0),
        4
    ) AS fraud_rate_pct,

    COUNT(*) FILTER (
        WHERE is_flagged_fraud = 1
    ) AS flagged_transactions,

    COUNT(*) FILTER (
        WHERE is_fraud = 1
          AND is_flagged_fraud = 1
    ) AS fraud_labelled_and_flagged,

    COUNT(*) FILTER (
        WHERE is_fraud = 1
          AND is_flagged_fraud = 0
    ) AS fraud_labelled_not_flagged,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE is_fraud = 1
              AND is_flagged_fraud = 1
        ) / NULLIF(
            COUNT(*) FILTER (WHERE is_fraud = 1), 0
        ),
        4
    ) AS fraud_recall_pct,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE is_fraud = 1
              AND is_flagged_fraud = 1
        ) / NULLIF(
            COUNT(*) FILTER (WHERE is_flagged_fraud = 1), 0
        ),
        4
    ) AS flagged_precision_pct,

    SUM(amount) AS total_transaction_value,

    COALESCE(
        SUM(amount) FILTER (
            WHERE is_fraud = 1
        ),
        0
    ) AS fraud_transaction_value,

    ROUND(
        100.0 * COALESCE(
            SUM(amount) FILTER (
                WHERE is_fraud = 1
            ),
            0
        ) / NULLIF(SUM(amount), 0),
        4
    ) AS fraud_value_share_pct

FROM public.transactions;


-- VIEW 02: Fraud risk by transaction type

CREATE OR REPLACE VIEW analytics.vw_fraud_by_type AS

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
            ),
            0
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
        / NULLIF(total_transactions, 0),
        4
    ) AS fraud_rate_pct,

    total_transaction_value,
    fraud_transaction_value,

    ROUND(
        100.0 * fraud_transaction_value
        / NULLIF(total_transaction_value, 0),
        4
    ) AS fraud_value_share_within_type_pct,

    ROUND(
        100.0 * fraud_transaction_value
        / NULLIF(
            SUM(fraud_transaction_value) OVER (),
            0
        ),
        4
    ) AS share_of_all_fraud_value_pct,

    flagged_transactions

FROM type_metrics;

SELECT *
FROM analytics.vw_overview_kpis;

SELECT *
FROM analytics.vw_fraud_by_type
ORDER BY fraud_transactions DESC;

-- VIEW 03: Fraud risk by transaction amount band

CREATE OR REPLACE VIEW analytics.vw_fraud_by_amount_band AS

WITH banded_transactions AS (

    SELECT
        CASE
            WHEN amount < 1000 THEN 'Below 1,000'
            WHEN amount < 10000 THEN '1,000 to <10,000'
            WHEN amount < 100000 THEN '10,000 to <100,000'
            WHEN amount < 1000000 THEN '100,000 to <1,000,000'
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
            SUM(amount) FILTER (WHERE is_fraud = 1),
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
        / NULLIF(total_transactions, 0), 4
    ) AS fraud_rate_pct,

    total_transaction_value,
    fraud_transaction_value,

    ROUND(
        100.0 * fraud_transaction_value
        / NULLIF(total_transaction_value, 0), 4
    ) AS fraud_value_share_within_band_pct,

    ROUND(
        100.0 * fraud_transaction_value
        / NULLIF(
            SUM(fraud_transaction_value) OVER (), 0
        ), 4
    ) AS share_of_all_fraud_value_pct,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value

FROM band_metrics;


-- VIEW 04: Fraud trends by 24-step window

CREATE OR REPLACE VIEW analytics.vw_fraud_trend_by_step_window AS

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
            SUM(amount) FILTER (WHERE is_fraud = 1),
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
        / NULLIF(total_transactions, 0), 4
    ) AS fraud_rate_pct,

    total_transaction_value,
    fraud_transaction_value,

    ROUND(
        100.0 * fraud_transaction_value
        / NULLIF(
            SUM(fraud_transaction_value) OVER (), 0
        ), 4
    ) AS share_of_all_fraud_value_pct

FROM step_metrics;

-- VIEW 05: Sender account depletion

CREATE OR REPLACE VIEW analytics.vw_sender_depletion AS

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
        ) / NULLIF(COUNT(*), 0), 4
    ) AS sender_depletion_rate_pct,

    COUNT(*) FILTER (
        WHERE origin_balance_was_zero = 1
    ) AS zero_starting_balance_transactions,

    ROUND(AVG(amount), 2) AS average_transaction_amount

FROM public.transactions

GROUP BY transaction_type, is_fraud;


-- VIEW 06: Destination account behaviour

CREATE OR REPLACE VIEW analytics.vw_destination_behavior AS

SELECT
    transaction_type,
    is_fraud,

    COUNT(*) AS total_transactions,

    COUNT(*) FILTER (
        WHERE destination_is_merchant = 1
    ) AS merchant_destination_transactions,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE destination_is_merchant = 1
        ) / NULLIF(COUNT(*), 0), 4
    ) AS merchant_destination_rate_pct,

    COUNT(destination_balance_change)
        AS observable_destination_balances,

    COUNT(*) FILTER (
        WHERE destination_balance_increased = 1
    ) AS destination_balance_increased,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE destination_balance_increased = 1
        ) / NULLIF(
            COUNT(destination_balance_increased), 0
        ), 4
    ) AS destination_balance_increase_rate_pct,

    COUNT(*) FILTER (
        WHERE destination_balance_was_zero = 1
    ) AS zero_starting_destination_balances,

    ROUND(
        AVG(destination_balance_change), 2
    ) AS average_destination_balance_change

FROM public.transactions

GROUP BY transaction_type, is_fraud;


-- VIEW 07: Detection effectiveness

CREATE OR REPLACE VIEW analytics.vw_detection_effectiveness AS

WITH detection_metrics AS (

    SELECT
        COUNT(*) FILTER (
            WHERE is_fraud = 1
        ) AS total_fraud_labelled,

        COUNT(*) FILTER (
            WHERE is_fraud = 1
              AND is_flagged_fraud = 1
        ) AS fraud_labelled_and_flagged,

        COUNT(*) FILTER (
            WHERE is_fraud = 1
              AND is_flagged_fraud = 0
        ) AS fraud_labelled_not_flagged,

        COUNT(*) FILTER (
            WHERE is_fraud = 0
              AND is_flagged_fraud = 1
        ) AS flagged_without_fraud_label

    FROM public.transactions
)

SELECT
    *,

    ROUND(
        100.0 * fraud_labelled_and_flagged
        / NULLIF(total_fraud_labelled, 0), 4
    ) AS fraud_recall_pct,

    ROUND(
        100.0 * fraud_labelled_and_flagged
        / NULLIF(
            fraud_labelled_and_flagged
            + flagged_without_fraud_label, 0
        ), 4
    ) AS flagged_precision_pct

FROM detection_metrics;

-- VIEW 08: Combined fraud signal analysis

CREATE OR REPLACE VIEW analytics.vw_combined_fraud_signals AS

WITH combined_metrics AS (

    SELECT
        transaction_type,
        is_fraud,

        COUNT(*) AS total_transactions,

        COUNT(*) FILTER (
            WHERE origin_balance_emptied = 1
        ) AS sender_emptied_count,

        COUNT(*) FILTER (
            WHERE origin_balance_was_zero = 1
        ) AS zero_origin_balance_count,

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

        COUNT(amount_to_origin_balance_ratio)
            AS valid_amount_ratio_transactions,

        COUNT(*) FILTER (
            WHERE amount_to_origin_balance_ratio >= 1
        ) AS amount_at_least_origin_balance_count,

        COUNT(*) FILTER (
            WHERE origin_balance_emptied = 1
              AND destination_balance_was_zero = 1
              AND destination_balance_increased = 0
        ) AS combined_pattern_count,

        AVG(amount) AS average_transaction_amount

    FROM public.transactions

    WHERE transaction_type IN ('CASH_OUT', 'TRANSFER')

    GROUP BY transaction_type, is_fraud
)

SELECT
    transaction_type,
    is_fraud,
    total_transactions,

    sender_emptied_count,

    ROUND(
        100.0 * sender_emptied_count
        / NULLIF(total_transactions, 0), 4
    ) AS sender_depletion_rate_pct,

    zero_origin_balance_count,

    zero_destination_balance_count,

    ROUND(
        100.0 * zero_destination_balance_count
        / NULLIF(observable_destination_transactions, 0), 4
    ) AS zero_destination_balance_rate_pct,

    destination_increased_count,

    ROUND(
        100.0 * destination_increased_count
        / NULLIF(
            observable_destination_increase_transactions, 0
        ), 4
    ) AS destination_increase_rate_pct,

    amount_at_least_origin_balance_count,

    ROUND(
        100.0 * amount_at_least_origin_balance_count
        / NULLIF(valid_amount_ratio_transactions, 0), 4
    ) AS amount_to_balance_ratio_ge_1_pct,

    combined_pattern_count,

    ROUND(
        100.0 * combined_pattern_count
        / NULLIF(total_transactions, 0), 4
    ) AS combined_pattern_rate_pct,

    ROUND(average_transaction_amount, 2)
        AS average_transaction_amount

FROM combined_metrics;