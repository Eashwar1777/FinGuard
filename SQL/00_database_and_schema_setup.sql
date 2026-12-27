CREATE TABLE public.transactions (

    -- Original transaction information
    step INTEGER NOT NULL CHECK (step > 0),

    transaction_type VARCHAR(20) NOT NULL
        CHECK (
            transaction_type IN (
                'PAYMENT',
                'CASH_OUT',
                'CASH_IN',
                'TRANSFER',
                'DEBIT'
            )
        ),

    amount NUMERIC(20,2) NOT NULL CHECK (amount >= 0),

    name_orig TEXT NOT NULL,

    old_balance_org NUMERIC(20,2) NOT NULL
        CHECK (old_balance_org >= 0),

    new_balance_orig NUMERIC(20,2) NOT NULL
        CHECK (new_balance_orig >= 0),

    name_dest TEXT NOT NULL,

    old_balance_dest NUMERIC(20,2) NOT NULL
        CHECK (old_balance_dest >= 0),

    new_balance_dest NUMERIC(20,2) NOT NULL
        CHECK (new_balance_dest >= 0),

    is_fraud SMALLINT NOT NULL
        CHECK (is_fraud IN (0, 1)),

    is_flagged_fraud SMALLINT NOT NULL
        CHECK (is_flagged_fraud IN (0, 1)),

    -- Engineered features
    destination_is_merchant SMALLINT NOT NULL
        CHECK (destination_is_merchant IN (0, 1)),

    origin_balance_change NUMERIC(20,2) NOT NULL,

    destination_balance_change NUMERIC(20,2),

    origin_balance_change_ratio DOUBLE PRECISION,

    destination_balance_change_ratio DOUBLE PRECISION,

    amount_to_origin_balance_ratio DOUBLE PRECISION,

    origin_balance_was_zero SMALLINT NOT NULL
        CHECK (origin_balance_was_zero IN (0, 1)),

    destination_balance_was_zero SMALLINT
        CHECK (destination_balance_was_zero IN (0, 1)),

    origin_balance_emptied SMALLINT NOT NULL
        CHECK (origin_balance_emptied IN (0, 1)),

    destination_balance_increased SMALLINT
        CHECK (destination_balance_increased IN (0, 1))
);