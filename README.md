# FinGuard — Digital Payments Fraud & Risk Intelligence

FinGuard is an end-to-end data analytics project that investigates fraud-labelled activity in synthetic digital payment transactions. It combines Python-based data quality assessment and feature engineering, PostgreSQL analysis, and a three-page Power BI dashboard.

The project analyses **6,362,620 PaySim synthetic mobile-money transactions** to quantify fraud-labelled financial exposure, examine transaction and account-balance patterns, and evaluate the dataset's existing fraud-flagging mechanism.

> **Scope note:** FinGuard is a descriptive analytics project. It does not currently train or validate a machine-learning fraud detection model. All fraud findings refer to the labels supplied with the synthetic dataset, not verified real-world fraud.

## Project at a glance

| Area | Implementation |
|---|---|
| Data analysis and feature engineering | Python, Pandas, NumPy |
| Notebook environment | Jupyter Notebook |
| Database | PostgreSQL 17 |
| Database administration | pgAdmin 4 |
| Analytical layer | SQL, eight PostgreSQL views |
| Dashboard | Microsoft Power BI, Power Query, DAX |
| Version control | Git and GitHub |

## Dataset

The project uses the **PaySim synthetic mobile-money transaction dataset**.

| Dataset characteristic | Value |
|---|---:|
| Total transactions | 6,362,620 |
| Original columns | 11 |
| Engineered columns | 21 |
| Fraud-labelled transactions | 8,213 |
| Transaction types | 5 |
| Simulation steps | 1–743 |

The five transaction types are CASH_IN, CASH_OUT, DEBIT, PAYMENT, and TRANSFER. The source dataset includes the label `isFraud` and the existing system flag `isFlaggedFraud`.

The original dataset and large transaction-level processed files are **not included** in this repository. Obtain the PaySim dataset separately and follow its distribution terms. Place the source CSV in your local `Data/raw/` directory.

## Project workflow

### 1. Data quality assessment and exploration — Python

- Inspected the dataset structure, data types, missing values, and transaction distributions.
- Audited transaction types, fraud labels, and duplicate-row candidates.
- Processed the full dataset in chunks to manage memory usage.
- Reconciled transaction counts and monetary totals against independent reference metrics.
- Investigated sender and destination balance behaviour.

### 2. Feature engineering — Python

Created ten additional transaction-level features:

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

The engineered dataset contains 21 columns: the original 11 columns plus these ten features. Merchant destination records are handled separately because destination balance information is unavailable for those records. Unavailable values are retained as missing rather than treated as zero.

**Feature-timing caution:** Opening balances and transaction attributes may be available before a transaction is processed. Features calculated from closing balances, such as `origin_balance_emptied` and `destination_balance_increased`, are post-transaction observations. They must not be used as pre-transaction model inputs unless they are genuinely available at decision time.

### 3. SQL analysis — PostgreSQL

The engineered transaction dataset was loaded into PostgreSQL. Analytical queries cover:

1. Fraud-label patterns by transaction type.
2. Fraud-label rates and value concentration by transaction amount band.
3. Fraud-label trends across 24-step simulation windows.
4. Sender account depletion.
5. Destination account behaviour.
6. Effectiveness of the dataset's existing flagging mechanism.
7. Combined transaction-behaviour signals.
8. Dashboard reporting views.

Eight views are created in the `analytics` schema for Power BI:

- `vw_overview_kpis`
- `vw_fraud_by_type`
- `vw_fraud_by_amount_band`
- `vw_fraud_trend_by_step_window`
- `vw_sender_depletion`
- `vw_destination_behavior`
- `vw_detection_effectiveness`
- `vw_combined_fraud_signals`

### 4. Dashboard development — Power BI

The Power BI report contains three pages.

**Page 1 — Executive Overview**
- Total transaction volume and fraud-labelled transaction count.
- Fraud-label rate and fraud-labelled transaction value.
- System-flagged transaction count and fraud recall.
- Fraud distribution and fraud-value contribution by transaction type.

**Page 2 — Fraud Risk Analysis**
- Fraud-label rate by transaction amount band.
- Fraud-value concentration by amount band.
- Fraud-label trends across simulation windows.
- Transaction volume compared with fraud-labelled transaction count.

**Page 3 — Behaviour & Detection**
- Sender balance depletion by transaction type.
- Destination balance increase behaviour.
- Combined behavioural-pattern analysis.
- Fraud recall, flagged precision, and missed fraud-labelled transactions.

## Dashboard preview

### Executive Overview

![FinGuard Executive Overview](images/executive_overview.png)

### Fraud Risk Analysis

![FinGuard Fraud Risk Analysis](images/fraud_risk_analysis.png)

### Behaviour & Detection

![FinGuard Behaviour and Detection](images/behaviour_detection.png)

## Key findings

### Dataset-level metrics

| Metric | Result |
|---|---:|
| Total transactions | 6,362,620 |
| Fraud-labelled transactions | 8,213 |
| Fraud-label rate | 0.1291% |
| Total transaction value | 1,144,392,944,759.77 |
| Fraud-labelled transaction value | 12,056,415,427.84 |
| Fraud-value share | 1.0535% |

Fraud-labelled transactions represent approximately **0.13% of transaction volume** and **1.05% of total transaction value** in this dataset.

### Transaction-type patterns

- CASH_OUT contains 4,116 fraud-labelled transactions and has a 0.1840% fraud-label rate.
- TRANSFER contains 4,097 fraud-labelled transactions and has a 0.7688% fraud-label rate.
- CASH_OUT and TRANSFER account for all 8,213 fraud-labelled records in the dataset.

### Transaction amount concentration

The 1,000,000+ amount band contains 130,626 transactions, of which 2,706 are fraud-labelled. Its fraud-label rate is 2.0716%, and it contributes **86.7648% of total fraud-labelled transaction value**.

### Sender balance behaviour

Among fraud-labelled transactions:
- 99.0768% of CASH_OUT transactions emptied the sender's recorded balance.
- 96.0215% of TRANSFER transactions emptied the sender's recorded balance.

Balance depletion is a descriptive pattern, not proof of fraud by itself.

### Existing flagging mechanism

The dataset's existing flag identified 16 transactions:

| Metric | Result |
|---|---:|
| Fraud-labelled transactions | 8,213 |
| Correctly flagged | 16 |
| Fraud-labelled but not flagged | 8,197 |
| Fraud recall | 0.1948% |
| Flagged precision | 100% |

The 100% precision is based on only 16 flagged transactions. It should not be interpreted as evidence of broad detection effectiveness. The very low recall indicates that the existing flagging mechanism identifies very few fraud-labelled transactions in this dataset.

## Repository structure

```text
FinGuard/
├── Data/
│   └── processed/          # Small aggregated analysis outputs
├── Notebooks/
│   └── 01_Data_Quality_and_Exploration.ipynb
├── PowerBI/
│   └── FinGuard_Dashboard.pbix
├── SQL/
│   ├── 00_data_validation.sql
│   ├── 00_database_and_schema_setup.sql
│   ├── 01_fraud_risk_by_transaction_type.sql
│   ├── 02_fraud_risk_by_amount_band.sql
│   ├── 03_fraud_trend_by_simulation_step.sql
│   ├── 04_sender_balance_depletion.sql
│   ├── 05_destination_account_analysis.sql
│   ├── 06_detection_effectiveness.sql
│   ├── 07_combined_fraud_signal_analysis.sql
│   └── 08_dashboard_reporting_views.sql
├── docs/
│   ├── data_dictionary.md
│   ├── findings.md
│   └── methodology.md
├── images/
├── .gitignore
└── README.md
```

## Running the project locally

### 1. Prepare the Python environment

The notebook was developed using Python 3.13.9, Pandas 2.3.3, and NumPy 2.3.5. The core analytical package versions are pinned in `requirements.txt`; Jupyter and IPython kernel tools are included for notebook execution. Create a virtual environment and install the dependencies with:

```powershell
python -m venv .venv
.venv\Scripts\activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

### 2. Obtain and configure the dataset

1. Obtain the PaySim CSV separately.
2. Place it in your local `Data/raw/` folder.
3. Keep the source CSV at `Data/raw/PS_20174392719_1491204439457_log.csv`. The notebook resolves the project root from the current working directory and builds the source path with `pathlib`, so no machine-specific absolute path is required.

### 3. Generate the engineered dataset

Open `Notebooks/01_Data_Quality_and_Exploration.ipynb` in Jupyter or VS Code and use the data exploration and feature-engineering workflow. The full feature-engineering output is written locally to `Data/processed/transactions_engineered.csv`.

The large engineered CSV is intentionally excluded from GitHub. The notebook has been reorganised into a clean workflow with portable project-relative path resolution. A fresh-kernel, top-to-bottom run completed successfully in the development environment using the full PaySim source file; the run reconciled 6,362,620 transactions and generated the validated 21-column engineered dataset.

### 4. Load and analyse the data in PostgreSQL

1. Create a PostgreSQL database named `finguard`.
2. Connect to that database and execute `SQL/00_database_and_schema_setup.sql` to create `public.transactions`.
3. Import the local `transactions_engineered.csv` into `public.transactions`, preserving the CSV header-to-column mapping and NULL values.
4. Execute `SQL/00_data_validation.sql` to check the imported data.
5. Execute analytical scripts `SQL/01_...` through `SQL/07_...`.
6. Execute `SQL/08_dashboard_reporting_views.sql` to create the eight views in the `analytics` schema.

### 5. Open the Power BI report

Open `PowerBI/FinGuard_Dashboard.pbix`. Configure its PostgreSQL data source for your local server and the `finguard` database, then refresh the eight `analytics` views. The saved report was developed against a local PostgreSQL connection, so the data source may need to be changed on another machine.

## Documentation

- [Project methodology](docs/methodology.md)
- [Data dictionary](docs/data_dictionary.md)
- [Business findings and analytical insights](docs/findings.md)

## Limitations and interpretation

- PaySim is a synthetic dataset. Its findings should not be treated as verified real-world fraud patterns.
- Fraud classifications are the dataset-provided labels.
- The project evaluates the existing `isFlaggedFraud` indicator; it does not currently train or validate a new machine-learning model.
- Transaction amounts are expressed in dataset units. No currency denomination is assumed.
- Behavioural patterns and combined signals are descriptive associations, not independently validated production detection rules.
- Merchant destination balance information is unavailable, limiting recipient-side analysis for those records.
- Post-transaction balance features are not suitable as pre-transaction predictors unless they are available at the prediction decision point.

## Project status

**Core Version 1 deliverables are published:** full-dataset Python analysis and feature engineering, PostgreSQL analysis and reporting views, the three-page Power BI dashboard, project documentation, and GitHub repository.

The notebook now uses portable project-relative path resolution and has been validated in a fresh-kernel, full-dataset run in the development environment. The run processed 6,362,620 transactions and generated the validated 21-column engineered dataset. No machine-learning model or production fraud-detection service is claimed as part of this version.

---

**FinGuard — Turning transaction data into fraud-risk intelligence.**
