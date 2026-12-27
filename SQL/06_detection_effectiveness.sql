-- FinGuard | Detection Effectiveness Analysis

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
        / NULLIF(total_fraud_labelled, 0),
        4
    ) AS fraud_recall_pct,

    ROUND(
        100.0 * fraud_labelled_and_flagged
        / NULLIF(
            fraud_labelled_and_flagged
            + flagged_without_fraud_label, 0
        ),
        4
    ) AS flagged_precision_pct

FROM detection_metrics;