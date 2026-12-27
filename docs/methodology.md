# FinGuard — Project Methodology

## 1. Overview

FinGuard is an end-to-end data analytics project that investigates fraud-labelled activity in synthetic digital payment transactions.

The project follows a structured analytical workflow:

**Raw Data → Python Exploration → Feature Engineering → PostgreSQL Analysis → Power BI Reporting**

The objective is to assess transaction patterns, investigate account balance behaviour, quantify fraud-labelled financial exposure, and evaluate the effectiveness of the dataset's existing transaction-flagging mechanism.

## 2. Dataset Understanding

The project uses the PaySim synthetic mobile-money transaction dataset.

| Attribute | Description |
|---|---|
| Total records | 6,362,620 |
| Original columns | 11 |
| Transaction types | 5 |
| Fraud-labelled transactions | 8,213 |
| Simulation steps | 1–743 |

The original dataset contains transaction information, sender and recipient account identifiers, account balances before and after transactions, and two fraud-related indicators.

The primary fraud-related columns are:

- `isFraud`: Dataset-provided fraud label.
- `isFlaggedFraud`: Existing system flag indicator.

These labels are used as the basis for descriptive analysis and detection-effectiveness evaluation.

## 3. Python: Data Quality Assessment and Exploration

Python, Pandas and NumPy were used to inspect and process the dataset.

### Dataset inspection

The initial exploration examined:

- Dataset dimensions and column names.
- Data types and transaction distributions.
- Missing values and duplicate records.
- Transaction amount distributions.
- Fraud-label frequency and transaction-type patterns.

### Full-dataset processing

The dataset was processed in chunks of 200,000 records to avoid loading the entire transaction-level dataset into memory at once.

The processing workflow independently reconciled:

- Total transaction count.
- Fraud-labelled transaction count.
- Total transaction value.
- Fraud-labelled transaction value.
- Existing system-flagged transaction count.

The original source dataset was preserved unchanged.

## 4. Python: Feature Engineering

A reusable feature-engineering function was developed and tested on an initial sample before being applied to the full dataset.

Ten additional features were created.

### Sender-side features

**Origin balance change**

`oldbalanceOrg - newbalanceOrig`

Measures the difference between the sender's recorded opening and closing balances.

**Origin balance change ratio**

`origin_balance_change / amount`

Measures sender balance movement relative to the transaction amount.

**Amount-to-origin-balance ratio**

`amount / oldbalanceOrg`

Measures transaction size relative to the sender's starting balance.

**Origin balance was zero**

Binary indicator identifying transactions where the starting sender balance was zero.

**Origin balance emptied**

Binary indicator identifying transactions where a positive starting sender balance became zero after the transaction.

### Recipient-side features

**Destination balance change**

`newbalanceDest - oldbalanceDest`

Measures the recorded change in recipient balance.

**Destination balance change ratio**

`destination_balance_change / amount`

Measures recipient balance movement relative to transaction amount.

**Destination balance was zero**

Binary indicator identifying transactions with a zero starting recipient balance.

**Destination balance increased**

Binary indicator identifying transactions where the recipient's recorded closing balance exceeded its opening balance.

### Account classification feature

**Destination is merchant**

Identifies merchant destination accounts using the destination account identifier prefix.

Merchant destinations are treated separately because their destination balance information is unavailable in this dataset.

### Missing-value handling

Zero denominators were replaced with missing values before calculating ratios.

Missing destination-balance features for merchant transactions were retained as missing rather than converted to zero.

This distinction is important: unavailable balance information is not equivalent to a recorded zero balance.

### Engineered dataset output

The full dataset was processed in chunks, validated and exported to:

`Data/processed/transactions_engineered.csv`

The output contains 21 columns: the original 11 columns and 10 engineered features.

The generated transaction-level CSV is excluded from GitHub because of its size.

## 5. PostgreSQL: Database and SQL Analysis

The engineered transaction dataset was imported into PostgreSQL 17.

The project uses:

- `public.transactions` for the transaction-level analytical table.
- `analytics` for reporting views consumed by Power BI.

SQL analysis was developed across eight analytical areas.

| Script | Analytical area |
|---|---|
| 01 | Fraud risk by transaction type |
| 02 | Fraud risk by transaction amount band |
| 03 | Fraud trends by simulation-step window |
| 04 | Sender account depletion |
| 05 | Destination account behaviour |
| 06 | Existing detection effectiveness |
| 07 | Combined fraud-signal analysis |
| 08 | Dashboard reporting views |

Additional SQL scripts were used for database setup and data validation.

### Analytical techniques

The SQL analysis uses:

- Conditional aggregation with `FILTER`.
- Common Table Expressions (CTEs).
- Window functions.
- Grouped aggregations.
- Conditional classification.
- Ratio and percentage calculations.
- Null-safe division using `NULLIF`.
- Rounding for report-ready metrics.

The temporal analysis groups simulation steps into 24-step windows to examine changes in transaction volume and fraud-labelled activity.

## 6. Power BI: Reporting and Visualisation

Power BI connects to PostgreSQL and imports eight reporting views from the `analytics` schema.

The report is organised into three pages.

### Page 1 — Executive Overview

Provides a high-level summary of:

- Total transactions.
- Fraud-labelled transactions.
- Fraud-label rate.
- Fraud-labelled transaction value.
- System-flagged transactions.
- Fraud recall.
- Fraud distribution by transaction type.
- Fraud-value contribution by transaction type.

### Page 2 — Fraud Risk Analysis

Examines:

- Fraud-label rate across transaction amount bands.
- Fraud-labelled value concentration.
- Fraud-label trends across simulation windows.
- Total transaction count versus fraud-labelled transaction count.

### Page 3 — Behaviour & Detection

Investigates:

- Sender account depletion by transaction type.
- Recipient balance increase behaviour.
- Combined fraud-pattern rates.
- Fraud recall.
- Flagged precision.
- Missed fraud-labelled transactions.

DAX measures are used for the detection-effectiveness KPIs.

## 7. Analytical Limitations

The following limitations apply to the analysis:

1. PaySim is a synthetic dataset, so the findings should not be interpreted as verified real-world fraud patterns.
2. Fraud classifications represent dataset-provided labels.
3. The existing flagging mechanism is evaluated descriptively; no new predictive model has been trained or validated.
4. Transaction amounts are expressed in dataset units, with no currency denomination assumed.
5. Account balance differences are descriptive features and are not automatically proof of fraudulent activity.
6. Merchant destination balances are unavailable, limiting recipient-side behavioural analysis for those transactions.
7. Combined fraud patterns represent observed associations in the labelled data, not independently validated production detection rules.

## 8. End-to-End Technology Workflow

| Stage | Technology | Output |
|---|---|---|
| Data exploration | Python, Pandas, NumPy | Data quality and exploration results |
| Feature engineering | Python, Pandas, NumPy | Engineered transaction dataset |
| Data storage | PostgreSQL | Transaction-level analytical table |
| Analytical queries | PostgreSQL SQL | Fraud and behavioural analysis |
| Reporting layer | PostgreSQL views | Eight reporting datasets |
| Visualisation | Power BI | Three-page analytical dashboard |

---

**FinGuard — Turning transaction data into fraud-risk intelligence.**
