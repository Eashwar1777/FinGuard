# FinGuard — Data Dictionary

## 1. Dataset Overview

FinGuard uses the PaySim synthetic mobile-money transaction dataset.

The original dataset contains 6,362,620 transactions and 11 columns.

After feature engineering, 10 additional columns were created, producing a transaction-level dataset with 21 columns.

| Attribute | Value |
|---|---:|
| Original records | 6,362,620 |
| Original columns | 11 |
| Engineered features | 10 |
| Total engineered columns | 21 |
| Fraud-labelled records | 8,213 |
| Transaction types | 5 |

## 2. Original Dataset Columns

### Transaction Information

| Column | Data type | Description |
|---|---|---|
| `step` | Integer | Simulation time-step associated with the transaction. |
| `type` | String | Transaction category: CASH_IN, CASH_OUT, DEBIT, PAYMENT or TRANSFER. |
| `amount` | Numeric | Transaction amount expressed in dataset units. |

### Account Identifiers

| Column | Data type | Description |
|---|---|---|
| `nameOrig` | String | Identifier of the account initiating the transaction. |
| `nameDest` | String | Identifier of the account receiving the transaction. |

Account identifiers are categorical identifiers, not numerical measurements. They should not be interpreted as continuous numeric variables.

### Sender Account Balances

| Column | Data type | Description |
|---|---|---|
| `oldbalanceOrg` | Numeric | Sender account balance before the transaction. |
| `newbalanceOrig` | Numeric | Sender account balance after the transaction. |

### Recipient Account Balances

| Column | Data type | Description |
|---|---|---|
| `oldbalanceDest` | Numeric | Recipient account balance before the transaction. |
| `newbalanceDest` | Numeric | Recipient account balance after the transaction. |

Destination balance information is unavailable for merchant destination records in the dataset.

### Fraud Indicators

| Column | Data type | Description |
|---|---|---|
| `isFraud` | Binary integer | Dataset-provided fraud label. 1 indicates fraud-labelled and 0 indicates non-fraud-labelled. |
| `isFlaggedFraud` | Binary integer | Indicates whether the existing simulation flagging mechanism flagged the transaction. |

**Important:** `isFraud` and `isFlaggedFraud` represent different concepts. The former is the dataset-provided label, while the latter represents the existing flagging mechanism's output.

## 3. Engineered Features

Ten additional features were developed using Python, Pandas and NumPy.

### 3.1 Sender-Side Features

| Feature | Formula | Description |
|---|---|---|
| `origin_balance_change` | `oldbalanceOrg - newbalanceOrig` | Difference between sender opening and closing balances. |
| `origin_balance_change_ratio` | `origin_balance_change / amount` | Sender balance change relative to transaction amount. |
| `amount_to_origin_balance_ratio` | `amount / oldbalanceOrg` | Transaction amount relative to the sender's starting balance. |
| `origin_balance_was_zero` | `oldbalanceOrg == 0` | Identifies transactions where the sender's starting balance was zero. |
| `origin_balance_emptied` | `oldbalanceOrg > 0 AND newbalanceOrig == 0` | Identifies transactions where a positive sender balance became zero. |

### 3.2 Recipient-Side Features

| Feature | Formula | Description |
|---|---|---|
| `destination_balance_change` | `newbalanceDest - oldbalanceDest` | Difference between recipient opening and closing balances. |
| `destination_balance_change_ratio` | `destination_balance_change / amount` | Recipient balance change relative to transaction amount. |
| `destination_balance_was_zero` | `oldbalanceDest == 0` | Identifies transactions where the recipient's starting balance was zero. |
| `destination_balance_increased` | `newbalanceDest > oldbalanceDest` | Identifies transactions where the recipient's recorded balance increased. |

### 3.3 Account Classification Feature

| Feature | Formula | Description |
|---|---|---|
| `destination_is_merchant` | `nameDest` starts with `M` | Identifies merchant destination accounts using the identifier prefix. |

The merchant identification rule is specific to the account identifier convention in the PaySim dataset.

## 4. Engineered Feature Data Types

| Feature | Expected data type |
|---|---|
| `origin_balance_change` | Numeric |
| `destination_balance_change` | Numeric |
| `origin_balance_change_ratio` | Floating point |
| `destination_balance_change_ratio` | Floating point |
| `amount_to_origin_balance_ratio` | Floating point |
| `origin_balance_was_zero` | Binary integer |
| `destination_balance_was_zero` | Binary integer, nullable |
| `destination_is_merchant` | Binary integer |
| `origin_balance_emptied` | Binary integer |
| `destination_balance_increased` | Binary integer, nullable |

## 5. Missing-Value Handling

Missing feature values are retained when the underlying calculation is not meaningful or the corresponding balance information is unavailable.

The following missing-value conditions were observed in the full engineered dataset:

| Feature | Missing values | Reason |
|---|---:|---|
| `origin_balance_change` | 0 | Available sender balances. |
| `destination_balance_change` | 2,151,495 | Merchant destination balance information unavailable. |
| `origin_balance_change_ratio` | 16 | Zero transaction amounts. |
| `destination_balance_change_ratio` | 2,151,511 | Merchant destination information unavailable and zero transaction amounts. |
| `amount_to_origin_balance_ratio` | 2,102,449 | Sender starting balance is non-positive. |
| `origin_balance_was_zero` | 0 | Binary indicator available. |
| `destination_balance_was_zero` | 2,151,495 | Destination balance information unavailable for merchant records. |
| `destination_is_merchant` | 0 | Account identifier available. |
| `origin_balance_emptied` | 0 | Sender balance information available. |
| `destination_balance_increased` | 2,151,495 | Destination balance information unavailable for merchant records. |

### Handling Rules

**Zero denominators**

Before calculating ratios, zero transaction amounts are replaced with missing values to avoid division by zero.

**Non-positive sender balances**

The amount-to-origin-balance ratio is calculated only when the starting sender balance is positive.

**Merchant destination records**

Destination balance-derived features remain missing where the destination balance information is unavailable. Missing values are not converted into zero.

**Interpretation**

Missing values should not automatically be treated as evidence of fraud or as equivalent to zero balances.

## 6. Binary Feature Definitions

The following engineered columns use binary classifications:

| Feature | Value 1 | Value 0 |
|---|---|---|
| `origin_balance_was_zero` | Sender opening balance was zero. | Sender opening balance was non-zero. |
| `destination_balance_was_zero` | Recipient opening balance was zero. | Recipient opening balance was non-zero. |
| `destination_is_merchant` | Destination identifier follows merchant prefix convention. | Destination is not identified as a merchant. |
| `origin_balance_emptied` | Positive sender balance became zero. | Sender balance was not emptied under this definition. |
| `destination_balance_increased` | Recipient closing balance exceeded opening balance. | Recipient balance did not increase. |

For destination-side indicators, missing values represent unavailable destination balance information.

## 7. Analytical Considerations

1. Balance movement features describe recorded account-balance differences; they do not independently establish fraudulent activity.
2. The amount-to-origin-balance ratio can exceed 1. Such observations should be investigated in the context of the simulation rather than automatically classified as invalid.
3. Merchant accounts require separate treatment because their destination balances are unavailable.
4. Account identifiers should be treated as identifiers rather than numerical features.
5. Fraud indicators are used for descriptive and comparative analysis in this project; the engineered features have not been validated as a production fraud-detection model.

## 8. Final Schema

The engineered dataset contains 21 columns:

**Original columns (11):**

`step`, `type`, `amount`, `nameOrig`, `oldbalanceOrg`, `newbalanceOrig`, `nameDest`, `oldbalanceDest`, `newbalanceDest`, `isFraud`, `isFlaggedFraud`

**Engineered columns (10):**

`origin_balance_change`, `destination_balance_change`, `origin_balance_change_ratio`, `destination_balance_change_ratio`, `amount_to_origin_balance_ratio`, `origin_balance_was_zero`, `destination_balance_was_zero`, `destination_is_merchant`, `origin_balance_emptied`, `destination_balance_increased`

---

**FinGuard — Turning transaction data into fraud-risk intelligence.**