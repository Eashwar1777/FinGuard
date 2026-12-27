# FinGuard — Digital Payments Fraud & Risk Intelligence

A data analytics project investigating digital payment transactions, fraud-labelled activity, transaction risk patterns, sender account depletion, recipient balance behaviour, and the effectiveness of an existing fraud-flagging mechanism.

## Project Overview

FinGuard is an end-to-end data analytics project built using Python, PostgreSQL, and Power BI.

The project analyses 6.36 million synthetic mobile-money transactions to identify patterns in fraud-labelled transactions, quantify financial exposure, investigate account balance behaviour, and evaluate the coverage of the dataset's existing fraud-flagging mechanism.

The objective is to transform raw transaction data into actionable analytical insights through data quality assessment, feature engineering, SQL analysis, and interactive dashboard reporting.

## Technology Stack

| Area | Tools |
|---|---|
| Programming | Python |
| Data analysis | Pandas, NumPy |
| Development | Jupyter Notebook, VS Code |
| Database | PostgreSQL 17 |
| Database administration | pgAdmin 4 |
| Data visualisation | Microsoft Power BI |
| Data transformation | Power Query |
| Calculations | DAX |

## Dataset

The project uses a PaySim synthetic mobile-money transaction dataset.

**Dataset characteristics:**
- Total transactions: 6,362,620
- Original columns: 11
- Fraud-labelled transactions: 8,213
- Transaction types: CASH_IN, CASH_OUT, DEBIT, PAYMENT, TRANSFER
- Original fraud indicators: `isFraud` and `isFlaggedFraud`

The source dataset is not included in this repository. Users must obtain the dataset separately and place it in the local `Data/raw/` directory, subject to its original distribution terms.

## Project Workflow

### 1. Data Quality Assessment and Exploration — Python

- Inspected dataset structure, data types, and transaction distributions.
- Examined transaction counts and fraud-label distribution.
- Processed the full dataset in chunks to manage memory usage.
- Reconciled transaction counts and monetary totals against reference metrics.
- Investigated sender and destination balance behaviour.
- Examined duplicate records and transaction-type validity.

### 2. Feature Engineering — Python

Created 10 additional transaction-level features:

- `origin_balance_change`
- `destination_balance_change`
- `origin_balance_change_ratio`
- `destination_balance_change_ratio`
- `amount_to_origin_balance_ratio`
- `origin_balance_was_zero`
- `destination_balance_was_zero`
- `destination_is_merchant`
- `origin_balance_emptied`
- `destination_balance_increased`

Merchant destinations were treated separately because destination balance information is unavailable for those records. Missing feature values are therefore not automatically interpreted as zero.

The engineered dataset contains 21 columns and was generated through chunk-based processing.

### 3. SQL Analysis — PostgreSQL

Loaded the engineered dataset into PostgreSQL and developed analytical SQL queries covering:

1. Fraud risk by transaction type
2. Fraud risk by transaction amount band
3. Fraud trends by simulation-step window
4. Sender account depletion
5. Destination account behaviour
6. Existing detection effectiveness
7. Combined fraud-signal analysis
8. Dashboard reporting views

Created eight reporting views in the `analytics` schema for Power BI consumption.

### 4. Dashboard Development — Power BI

Developed a three-page interactive reporting dashboard.

**Page 1 — Executive Overview**
- Total transaction volume
- Fraud-labelled transaction count
- Fraud-label rate
- Fraud-labelled transaction value
- System-flagged transaction count
- Fraud recall
- Fraud distribution by transaction type
- Fraud-value contribution by transaction type

**Page 2 — Fraud Risk Analysis**
- Fraud rate by transaction amount band
- Fraud-value concentration by amount band
- Fraud-label trends across simulation windows
- Total transaction count versus fraud-labelled transaction count

**Page 3 — Behaviour & Detection**
- Sender account depletion by transaction type
- Recipient balance increase behaviour
- Combined fraud-pattern analysis
- Fraud recall
- Flagged precision
- Missed fraud-labelled transaction count

## Dashboard Preview

### 1. Executive Overview
![FinGuard Executive Overview](images/executive_overview.png)

### 2. Fraud Risk Analysis
![FinGuard Fraud Risk Analysis](images/fraud_risk_analysis.png)

### 3. Behaviour & Detection
![FinGuard Behaviour and Detection](images/behaviour_detection.png)

## Key Findings

### Dataset-level findings

| Metric | Result |
|---|---:|
| Total transactions | 6,362,620 |
| Fraud-labelled transactions | 8,213 |
| Fraud-label rate | 0.1291% |
| Total transaction value | 1,144,392,944,759.77 |
| Fraud-labelled transaction value | 12,056,415,427.84 |
| Fraud-value share | 1.0535% |

Fraud-labelled transactions represented approximately 0.13% of the transaction count but 1.05% of total transaction value.

### Transaction-type risk

- CASH_OUT: 4,116 fraud-labelled transactions.
- TRANSFER: 4,097 fraud-labelled transactions.
- These two transaction types account for all 8,213 fraud-labelled records.

### Transaction amount concentration

The 1,000,000+ transaction amount band accounted for:

- 2,706 fraud-labelled transactions.
- A 2.0716% fraud-label rate within the band.
- 86.7648% of total fraud-labelled transaction value.

### Sender account behaviour

Among fraud-labelled transactions:

- 99.0768% of CASH_OUT transactions emptied the sender's recorded balance.
- 96.0215% of TRANSFER transactions emptied the sender's recorded balance.

### Existing fraud-flagging effectiveness

The dataset's existing flagging mechanism identified 16 transactions:

| Metric | Result |
|---|---:|
| Fraud-labelled transactions | 8,213 |
| Correctly flagged | 16 |
| Fraud-labelled but not flagged | 8,197 |
| Fraud recall | 0.1948% |
| Flagged precision | 100% |

The high precision is based on only 16 flagged transactions. The extremely low recall indicates a substantial detection-coverage gap in this dataset.

## Repository Structure

```text
FinGuard/
│
├── Data/
│   ├── raw/                 # Local source dataset, excluded
│   └── processed/           # Small aggregated outputs
│
├── Notebooks/
│   └── 01_Data_Quality_and_Exploration.ipynb
│
├── SQL/
│   ├── 00_database_and_schema_setup.sql
│   ├── 00_data_validation.sql
│   ├── 01_fraud_risk_by_transaction_type.sql
│   ├── 02_fraud_risk_by_amount_band.sql
│   ├── 03_fraud_trend_by_simulation_step.sql
│   ├── 04_sender_balance_depletion.sql
│   ├── 05_destination_account_analysis.sql
│   ├── 06_detection_effectiveness.sql
│   ├── 07_combined_fraud_signal_analysis.sql
│   └── 08_dashboard_reporting_views.sql
│
├── PowerBI/
│   └── FinGuard_Dashboard.pbix
│
├── docs/
├── images/
├── .gitignore
└── README.md
```

## How to Reproduce the Analysis

1. Obtain the PaySim dataset and place it under `Data/raw/`.
2. Configure the dataset path in the Jupyter notebook for your local environment.
3. Run the notebook to perform data exploration, feature engineering, and generate the processed transaction dataset.
4. Create the PostgreSQL database and transaction table using the SQL setup script.
5. Import the engineered transaction dataset into PostgreSQL.
6. Run the data validation script.
7. Execute the analytical SQL scripts in sequence.
8. Create the reporting views.
9. Connect Power BI to PostgreSQL and load the eight reporting views.
10. Open the Power BI report and refresh the data when required.

## Limitations and Scope

- PaySim is a synthetic transaction dataset; its findings should not be treated as confirmed real-world fraud patterns.
- Fraud classifications represent the dataset-provided labels.
- The project evaluates the existing flagging mechanism; it does not currently train or validate a machine-learning fraud detection model.
- Transaction amount values are expressed in dataset units. No currency denomination is assumed.
- Behavioural patterns and combined signals are descriptive analytical findings, not independently validated production detection rules.

## Project Status

The Python exploration and feature engineering, PostgreSQL analysis, reporting views, and three-page Power BI dashboard have been developed.

Final documentation, repository quality assurance, and publication are the remaining project deliverables.

---

**FinGuard — Turning transaction data into fraud-risk intelligence.**
