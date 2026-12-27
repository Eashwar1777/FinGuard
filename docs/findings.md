# FinGuard — Business Findings and Analytical Insights

## 1. Executive Summary

FinGuard analyses 6,362,620 synthetic mobile-money transactions to investigate fraud-labelled activity, transaction-value concentration, account balance behaviour, and the effectiveness of an existing fraud-flagging mechanism.

The analysis identified several important patterns:

- Fraud-labelled transactions are concentrated in CASH_OUT and TRANSFER operations.
- The highest transaction amount band contributes the majority of fraud-labelled transaction value.
- Sender balance depletion is common among fraud-labelled CASH_OUT and TRANSFER transactions.
- Recipient balance behaviour differs substantially between fraud-labelled CASH_OUT and TRANSFER transactions.
- The existing fraud-flagging mechanism has very low recall despite achieving 100% precision on its flagged transactions.

These findings are descriptive results from the PaySim synthetic dataset, not evidence of verified real-world fraud.

## 2. Dataset-Level Findings

| Metric | Result |
|---|---:|
| Total transactions | 6,362,620 |
| Fraud-labelled transactions | 8,213 |
| Non-fraud-labelled transactions | 6,354,407 |
| Fraud-label rate | 0.1291% |
| Total transaction value | 1,144,392,944,759.77 |
| Fraud-labelled transaction value | 12,056,415,427.84 |
| Fraud-value share | 1.0535% |

### Key observation

Fraud-labelled transactions represent approximately 0.13% of all transactions but account for approximately 1.05% of total transaction value.

This indicates that the average value of a fraud-labelled transaction is substantially higher than the overall transaction average in this dataset.

## 3. Fraud Risk by Transaction Type

| Transaction type | Total transactions | Fraud-labelled transactions | Fraud-label rate |
|---|---:|---:|---:|
| CASH_OUT | 2,237,500 | 4,116 | 0.1840% |
| TRANSFER | 532,909 | 4,097 | 0.7688% |
| CASH_IN | 1,399,284 | 0 | 0.0000% |
| DEBIT | 41,432 | 0 | 0.0000% |
| PAYMENT | 2,151,495 | 0 | 0.0000% |

### Key observations

**CASH_OUT**
- Contains 4,116 fraud-labelled transactions.
- Has the largest number of fraud-labelled transactions among transaction types.
- Accounts for approximately 49.68% of total fraud-labelled transaction value.

**TRANSFER**
- Contains 4,097 fraud-labelled transactions.
- Has a fraud-label rate of 0.7688%, higher than CASH_OUT.
- Accounts for approximately 50.32% of total fraud-labelled transaction value.

CASH_OUT and TRANSFER together account for all 8,213 fraud-labelled transactions in the dataset.

### Business interpretation

Transaction counts alone do not adequately describe transaction risk. TRANSFER has fewer transactions than CASH_OUT but a considerably higher fraud-label rate.

Both transaction types deserve separate investigation when assessing fraud-related exposure.

## 4. Fraud Risk by Transaction Amount Band

| Transaction amount band | Total transactions | Fraud-labelled transactions | Fraud-label rate |
|---|---:|---:|---:|
| Below 1,000 | 142,642 | 58 | 0.0407% |
| 1,000 to under 10,000 | 1,143,361 | 220 | 0.0192% |
| 10,000 to under 100,000 | 2,239,253 | 1,429 | 0.0638% |
| 100,000 to under 1,000,000 | 2,706,738 | 3,800 | 0.1404% |
| 1,000,000+ | 130,626 | 2,706 | 2.0716% |

### Fraud-labelled value contribution

| Transaction amount band | Share of total fraud-labelled value |
|---|---:|
| Below 1,000 | 0.0001% |
| 1,000 to under 10,000 | 0.0099% |
| 10,000 to under 100,000 | 0.5957% |
| 100,000 to under 1,000,000 | 12.6296% |
| 1,000,000+ | 86.7648% |

### Key observation

The 1,000,000+ transaction band contains:

- 130,626 transactions, approximately 2.05% of total transaction volume.
- 2,706 fraud-labelled transactions.
- A fraud-label rate of 2.0716%.
- Approximately 86.76% of total fraud-labelled transaction value.

### Business interpretation

The highest amount band has a disproportionately large share of fraud-labelled value relative to its share of transaction volume.

This suggests that transaction amount bands can provide useful context for financial exposure analysis. However, an amount threshold alone is not sufficient to identify fraudulent transactions.

## 5. Temporal Fraud Analysis

Transactions were grouped into 24-step simulation windows.

The analysis produced 31 windows covering simulation steps 1–743.

### Selected observations

| Simulation window | Transactions | Fraud-labelled transactions | Fraud-label rate |
|---|---:|---:|---:|
| 3 | 1,070 | 310 | 28.9720% |
| 18 | 20,999 | 268 | 1.2763% |
| 31 | 272 | 272 | 100.0000% |

### Key observations

- Fraud-label rates vary substantially across simulation windows.
- Window 3 has a high fraud-label rate despite having a relatively small transaction volume.
- Window 31 has a 100% fraud-label rate, but contains only 272 transactions.

### Business interpretation

A high fraud-label rate should always be interpreted together with its underlying transaction count.

A rate based on a small group of transactions can be highly volatile and should not automatically be interpreted as evidence of a sustained increase in fraud activity.

## 6. Sender Account Depletion Analysis

Sender balance depletion was examined across transaction types and fraud labels.

| Transaction type | Fraud status | Total transactions | Sender balance emptied | Depletion rate |
|---|---|---:|---:|---:|
| CASH_OUT | Fraud-labelled | 4,116 | 4,078 | 99.0768% |
| CASH_OUT | Non-fraud-labelled | 2,233,384 | 955,334 | 42.7752% |
| TRANSFER | Fraud-labelled | 4,097 | 3,934 | 96.0215% |
| TRANSFER | Non-fraud-labelled | 528,812 | 224,728 | 42.4968% |

### Key observations

- Approximately 99.08% of fraud-labelled CASH_OUT transactions emptied the sender's recorded balance.
- Approximately 96.02% of fraud-labelled TRANSFER transactions emptied the sender's recorded balance.
- The corresponding rates for non-fraud-labelled transactions are substantially lower.

### Business interpretation

Sender balance depletion is a useful descriptive behavioural indicator in this dataset, particularly for CASH_OUT and TRANSFER transactions.

However, account depletion can also occur during legitimate transactions. It should be assessed alongside other transaction characteristics rather than treated as independent proof of fraud.

## 7. Recipient Balance Behaviour

The analysis examined whether the recipient's recorded balance increased after a transaction.

### Selected findings

| Transaction type | Fraud status | Destination balance increase rate |
|---|---|---:|
| CASH_OUT | Fraud-labelled | 98.9310% |
| CASH_OUT | Non-fraud-labelled | 98.1824% |
| TRANSFER | Fraud-labelled | 0.6834% |
| TRANSFER | Non-fraud-labelled | 99.2368% |
| DEBIT | Non-fraud-labelled | 96.54% |
| CASH_IN | Non-fraud-labelled | 3.20% |

### Key observations

The largest difference appears in TRANSFER transactions:

- Only 0.68% of fraud-labelled TRANSFER transactions showed a recipient balance increase.
- Approximately 99.24% of non-fraud-labelled TRANSFER transactions showed a recipient balance increase.

CASH_OUT transactions show a different pattern, with high recipient balance increase rates in both fraud-labelled and non-fraud-labelled groups.

### Business interpretation

Recipient balance behaviour varies by transaction type and fraud label.

This reinforces the need for transaction-type-specific behavioural analysis instead of applying one universal balance-movement assumption.

Merchant destination balances are unavailable in the dataset, so recipient-balance conclusions are subject to this data limitation.

## 8. Combined Fraud Signal Analysis

The combined-pattern analysis investigated the relationship between sender balance depletion and the query-defined amount-to-origin-balance condition.

### Key observations

| Transaction type | Fraud status | Combined-pattern count | Combined-pattern rate |
|---|---|---:|---:|
| TRANSFER | Fraud-labelled | 3,910 | 95.4357% |
| TRANSFER | Non-fraud-labelled | 87 | Approximately 0.0165% |
| CASH_OUT | Fraud-labelled | 2 | Approximately 0.0486% |
| CASH_OUT | Non-fraud-labelled | 1,146 | Approximately 0.0513% |

### Key finding

The combined pattern appears in approximately 95.44% of fraud-labelled TRANSFER transactions, compared with approximately 0.0165% of non-fraud-labelled TRANSFER transactions.

This is a substantial descriptive difference in the PaySim dataset.

### Business interpretation

Combining multiple transaction-behaviour indicators can reveal patterns that are not as apparent when examining individual features independently.

This result is an exploratory analytical finding. It has not been validated as a production detection rule and should not be interpreted as a machine-learning model's predictive performance.

## 9. Existing Fraud-Flagging Effectiveness

The existing `isFlaggedFraud` indicator was compared against the dataset-provided `isFraud` label.

### Confusion matrix summary

| Actual dataset label | Flagged | Not flagged |
|---|---:|---:|
| Fraud-labelled | 16 | 8,197 |
| Non-fraud-labelled | 0 | 6,354,407 |

### Detection metrics

| Metric | Result |
|---|---:|
| Total fraud-labelled transactions | 8,213 |
| Correctly flagged transactions | 16 |
| Missed fraud-labelled transactions | 8,197 |
| Fraud recall | 0.1948% |
| Flagged precision | 100.00% |

### Key observations

**Very low recall**

Only 16 of 8,213 fraud-labelled transactions were flagged by the existing mechanism.

The remaining 8,197 fraud-labelled transactions were not flagged.

**High precision on a very small flagged population**

All 16 flagged transactions carried the fraud label in this dataset.

The 100% precision result is based on only 16 flagged transactions and should not be interpreted as evidence of broad detection effectiveness.

### Business interpretation

The existing flagging mechanism has a substantial coverage gap in the PaySim dataset.

A detection mechanism should not be judged on precision alone. Recall and the number of missed fraud-labelled transactions are also important when evaluating detection coverage.

## 10. Consolidated Business Insights

The analysis supports the following conclusions:

1. CASH_OUT and TRANSFER contain all fraud-labelled transactions in the dataset.
2. TRANSFER has a higher fraud-label rate than CASH_OUT.
3. The 1,000,000+ amount band contributes approximately 86.76% of fraud-labelled transaction value.
4. Sender account depletion is highly prevalent among fraud-labelled CASH_OUT and TRANSFER transactions.
5. Recipient balance behaviour differs substantially between fraud-labelled and non-fraud-labelled TRANSFER transactions.
6. The combined behavioural pattern occurs much more frequently among fraud-labelled TRANSFER transactions.
7. The existing flagging mechanism identifies only 0.1948% of fraud-labelled transactions.

## 11. Potential Business Applications

These analytical findings suggest areas for further investigation:

- Review high-value transactions using additional risk context.
- Examine sender account depletion alongside transaction type and amount.
- Investigate unusual recipient balance movements in TRANSFER transactions.
- Evaluate combinations of behavioural features in a separately validated detection model.
- Monitor detection coverage using recall and missed-transaction metrics, not precision alone.

These are proposed analytical directions, not validated production controls.

## 12. Limitations

- The dataset is synthetic and does not represent verified real-world payment fraud.
- Fraud labels are supplied by the dataset.
- Observed associations do not establish causation.
- No machine-learning model has been trained or validated in the current project.
- The existing flagging mechanism is evaluated using the available dataset labels.
- Merchant destination balance information is unavailable.
- Transaction amounts are expressed in dataset units; no currency denomination is assumed.
- The final amount band and simulation windows should be interpreted in light of their underlying transaction volumes.

---

**FinGuard — Turning transaction data into fraud-risk intelligence.**