-- ============================================================
--  Ulta Beauty Financial ETL — Redshift Schema
--  Source: SEC 10-K Annual Filings (FY2018 – FY2024)
--  Ticker: ULTA (NASDAQ)
-- ============================================================

-- ── Schema ───────────────────────────────────────────────────
CREATE SCHEMA IF NOT EXISTS ulta;

-- ============================================================
-- 1. DIM_FISCAL_PERIOD
--    Reference table for all fiscal periods
-- ============================================================
CREATE TABLE IF NOT EXISTS ulta.dim_fiscal_period (
    fiscal_year         SMALLINT        NOT NULL,
    fiscal_year_end     DATE            NOT NULL,   -- e.g. 2024-02-03
    filing_date         DATE,                       -- date 10-K was filed with SEC
    accession_number    VARCHAR(25),                -- SEC EDGAR accession number
    form_type           VARCHAR(10)     DEFAULT '10-K',
    is_restated         BOOLEAN         DEFAULT FALSE,
    load_timestamp      TIMESTAMP       DEFAULT GETDATE(),
    PRIMARY KEY (fiscal_year)
)
DISTSTYLE ALL
SORTKEY (fiscal_year);

-- ============================================================
-- 2. FACT_INCOME_STATEMENT
--    Annual P&L from 10-K — consolidated statements of operations
-- ============================================================
CREATE TABLE IF NOT EXISTS ulta.fact_income_statement (
    income_stmt_id          BIGINT IDENTITY(1,1),
    fiscal_year             SMALLINT        NOT NULL REFERENCES ulta.dim_fiscal_period(fiscal_year),

    -- Revenue
    net_sales               DECIMAL(15,2),          -- total net sales ($000s)
    product_sales           DECIMAL(15,2),          -- merchandise / product revenue
    salon_services_sales    DECIMAL(15,2),          -- salon services revenue
    other_revenue           DECIMAL(15,2),          -- gift cards, other

    -- Cost & Gross Profit
    cost_of_sales           DECIMAL(15,2),          -- COGS
    gross_profit            DECIMAL(15,2),          -- net_sales - cost_of_sales
    gross_margin_pct        DECIMAL(6,4),           -- gross_profit / net_sales

    -- Operating Expenses
    sg_and_a                DECIMAL(15,2),          -- selling, general & administrative
    sg_and_a_pct_of_sales   DECIMAL(6,4),
    pre_opening_expenses    DECIMAL(15,2),          -- new store pre-opening costs
    depreciation            DECIMAL(15,2),

    -- Operating Income
    operating_income        DECIMAL(15,2),
    operating_margin_pct    DECIMAL(6,4),           -- operating_income / net_sales

    -- Below-the-line
    interest_expense        DECIMAL(15,2),
    income_before_tax       DECIMAL(15,2),
    income_tax_expense      DECIMAL(15,2),
    effective_tax_rate      DECIMAL(6,4),
    net_income              DECIMAL(15,2),
    net_margin_pct          DECIMAL(6,4),

    -- Per-share
    eps_basic               DECIMAL(10,4),
    eps_diluted             DECIMAL(10,4),
    shares_outstanding_m    DECIMAL(10,2),          -- millions

    -- YoY growth (calculated at load time)
    yoy_net_sales_growth    DECIMAL(6,4),
    yoy_gross_profit_growth DECIMAL(6,4),
    yoy_net_income_growth   DECIMAL(6,4),

    load_timestamp          TIMESTAMP       DEFAULT GETDATE(),
    PRIMARY KEY (income_stmt_id)
)
DISTKEY (fiscal_year)
SORTKEY (fiscal_year);

-- ============================================================
-- 3. FACT_BALANCE_SHEET
--    Annual balance sheet snapshot
-- ============================================================
CREATE TABLE IF NOT EXISTS ulta.fact_balance_sheet (
    balance_sheet_id        BIGINT IDENTITY(1,1),
    fiscal_year             SMALLINT        NOT NULL REFERENCES ulta.dim_fiscal_period(fiscal_year),

    -- Current Assets
    cash_and_equivalents    DECIMAL(15,2),
    short_term_investments  DECIMAL(15,2),
    accounts_receivable     DECIMAL(15,2),
    inventory               DECIMAL(15,2),
    prepaid_and_other       DECIMAL(15,2),
    total_current_assets    DECIMAL(15,2),

    -- Non-Current Assets
    pp_and_e_net            DECIMAL(15,2),          -- property, plant & equipment (net)
    operating_lease_rou     DECIMAL(15,2),          -- right-of-use assets (post ASC 842)
    goodwill                DECIMAL(15,2),
    intangible_assets       DECIMAL(15,2),
    total_assets            DECIMAL(15,2),

    -- Current Liabilities
    accounts_payable        DECIMAL(15,2),
    accrued_liabilities     DECIMAL(15,2),
    deferred_revenue        DECIMAL(15,2),          -- loyalty points liability
    current_lease_liability DECIMAL(15,2),
    total_current_liabilities DECIMAL(15,2),

    -- Non-Current Liabilities
    long_term_debt          DECIMAL(15,2),
    long_term_lease_liability DECIMAL(15,2),
    total_liabilities       DECIMAL(15,2),

    -- Equity
    total_stockholders_equity DECIMAL(15,2),
    retained_earnings       DECIMAL(15,2),
    treasury_stock          DECIMAL(15,2),

    -- Derived ratios
    current_ratio           DECIMAL(8,4),           -- current assets / current liabilities
    debt_to_equity          DECIMAL(8,4),
    return_on_equity        DECIMAL(8,4),           -- net income / avg equity
    return_on_assets        DECIMAL(8,4),           -- net income / avg assets

    load_timestamp          TIMESTAMP       DEFAULT GETDATE(),
    PRIMARY KEY (balance_sheet_id)
)
DISTKEY (fiscal_year)
SORTKEY (fiscal_year);

-- ============================================================
-- 4. FACT_CASH_FLOW
--    Annual cash flow statement
-- ============================================================
CREATE TABLE IF NOT EXISTS ulta.fact_cash_flow (
    cash_flow_id            BIGINT IDENTITY(1,1),
    fiscal_year             SMALLINT        NOT NULL REFERENCES ulta.dim_fiscal_period(fiscal_year),

    -- Operating
    net_cash_from_operations    DECIMAL(15,2),
    depreciation_amort          DECIMAL(15,2),
    stock_based_compensation    DECIMAL(15,2),
    changes_in_working_capital  DECIMAL(15,2),

    -- Investing
    capital_expenditures        DECIMAL(15,2),      -- store builds, IT, fixtures
    purchases_of_investments    DECIMAL(15,2),
    net_cash_from_investing     DECIMAL(15,2),

    -- Financing
    share_repurchases           DECIMAL(15,2),      -- buyback program
    net_borrowings              DECIMAL(15,2),
    net_cash_from_financing     DECIMAL(15,2),

    -- Derived
    free_cash_flow              DECIMAL(15,2),      -- operating CF - capex
    fcf_margin_pct              DECIMAL(6,4),       -- FCF / net sales

    load_timestamp              TIMESTAMP   DEFAULT GETDATE(),
    PRIMARY KEY (cash_flow_id)
)
DISTKEY (fiscal_year)
SORTKEY (fiscal_year);

-- ============================================================
-- 5. FACT_STORE_OPERATIONS
--    Store count, openings, closures, and productivity metrics
-- ============================================================
CREATE TABLE IF NOT EXISTS ulta.fact_store_operations (
    store_ops_id            BIGINT IDENTITY(1,1),
    fiscal_year             SMALLINT        NOT NULL REFERENCES ulta.dim_fiscal_period(fiscal_year),

    -- Store count
    stores_beginning_of_year    INTEGER,
    new_stores_opened           INTEGER,
    stores_closed               INTEGER,
    stores_end_of_year          INTEGER,
    stores_relocated            INTEGER,
    stores_remodeled            INTEGER,

    -- Productivity
    comparable_sales_growth     DECIMAL(6,4),       -- same-store sales growth %
    net_sales_per_store         DECIMAL(15,2),      -- average revenue per store
    net_sales_per_sq_ft         DECIMAL(10,2),      -- revenue per square foot
    avg_store_size_sq_ft        INTEGER,
    total_sq_footage            INTEGER,

    -- Format breakdown (if disclosed)
    stores_with_salon           INTEGER,
    stores_with_prestige        INTEGER,

    load_timestamp              TIMESTAMP   DEFAULT GETDATE(),
    PRIMARY KEY (store_ops_id)
)
DISTKEY (fiscal_year)
SORTKEY (fiscal_year);

-- ============================================================
-- 6. FACT_ECOMMERCE
--    Digital / e-commerce performance metrics
-- ============================================================
CREATE TABLE IF NOT EXISTS ulta.fact_ecommerce (
    ecommerce_id            BIGINT IDENTITY(1,1),
    fiscal_year             SMALLINT        NOT NULL REFERENCES ulta.dim_fiscal_period(fiscal_year),

    ecommerce_net_sales         DECIMAL(15,2),      -- online channel revenue
    ecommerce_pct_of_total      DECIMAL(6,4),       -- e-comm / total net sales
    ecommerce_yoy_growth        DECIMAL(6,4),       -- YoY growth rate
    ecommerce_comparable_growth DECIMAL(6,4),       -- comp sales growth (digital)

    -- App / digital (where disclosed)
    app_downloads_m             DECIMAL(10,2),      -- millions (if reported)
    digital_orders_m            DECIMAL(10,2),      -- millions (if reported)

    load_timestamp              TIMESTAMP   DEFAULT GETDATE(),
    PRIMARY KEY (ecommerce_id)
)
DISTKEY (fiscal_year)
SORTKEY (fiscal_year);

-- ============================================================
-- 7. FACT_LOYALTY
--    Ultamate Rewards loyalty program metrics
-- ============================================================
CREATE TABLE IF NOT EXISTS ulta.fact_loyalty (
    loyalty_id              BIGINT IDENTITY(1,1),
    fiscal_year             SMALLINT        NOT NULL REFERENCES ulta.dim_fiscal_period(fiscal_year),

    active_members_m        DECIMAL(10,2),          -- active members (millions)
    yoy_member_growth       DECIMAL(6,4),           -- % growth in active members
    deferred_revenue        DECIMAL(15,2),          -- loyalty points liability on balance sheet
    points_redeemed_m       DECIMAL(10,2),          -- points redeemed (millions, if reported)

    -- Derived
    revenue_per_member      DECIMAL(10,2),          -- net sales / active members

    load_timestamp          TIMESTAMP   DEFAULT GETDATE(),
    PRIMARY KEY (loyalty_id)
)
DISTKEY (fiscal_year)
SORTKEY (fiscal_year);

-- ============================================================
-- 8. FACT_SEGMENT
--    Revenue breakdown by product category (where disclosed)
-- ============================================================
CREATE TABLE IF NOT EXISTS ulta.fact_segment (
    segment_id              BIGINT IDENTITY(1,1),
    fiscal_year             SMALLINT        NOT NULL REFERENCES ulta.dim_fiscal_period(fiscal_year),
    category                VARCHAR(50)     NOT NULL,   -- e.g. 'Cosmetics', 'Skincare', 'Haircare', 'Fragrance', 'Salon'

    net_sales               DECIMAL(15,2),
    pct_of_total_sales      DECIMAL(6,4),
    yoy_growth              DECIMAL(6,4),

    load_timestamp          TIMESTAMP   DEFAULT GETDATE(),
    PRIMARY KEY (segment_id)
)
DISTKEY (fiscal_year)
COMPOUND SORTKEY (fiscal_year, category);

-- ============================================================
-- 9. FACT_PIPELINE_LINEAGE
--    Audit trail — tracks every pipeline run
-- ============================================================
CREATE TABLE IF NOT EXISTS ulta.fact_pipeline_lineage (
    lineage_id              BIGINT IDENTITY(1,1),
    run_id                  VARCHAR(64)     NOT NULL,   -- UUID per pipeline run
    fiscal_year             SMALLINT,
    source_system           VARCHAR(50),                -- 'SEC_EDGAR', 'ORACLE'
    source_file             VARCHAR(500),               -- S3 URI of raw file
    target_table            VARCHAR(100),               -- Redshift table loaded
    records_extracted       INTEGER,
    records_loaded          INTEGER,
    records_rejected        INTEGER,
    pipeline_stage          VARCHAR(50),                -- 'INGESTION', 'TRANSFORM', 'LOAD'
    status                  VARCHAR(20),                -- 'SUCCESS', 'FAILED', 'PARTIAL'
    error_message           VARCHAR(2000),
    run_start               TIMESTAMP,
    run_end                 TIMESTAMP,
    duration_seconds        INTEGER,
    glue_job_name           VARCHAR(200),
    load_timestamp          TIMESTAMP       DEFAULT GETDATE(),
    PRIMARY KEY (lineage_id)
)
DISTSTYLE ALL
SORTKEY (run_start);

-- ============================================================
-- SAMPLE ANALYTICAL QUERIES
-- ============================================================

-- 1. 7-Year revenue and margin trend
SELECT
    f.fiscal_year,
    i.net_sales / 1000000.0                    AS net_sales_bn,
    i.gross_margin_pct * 100                   AS gross_margin_pct,
    i.operating_margin_pct * 100               AS operating_margin_pct,
    i.net_margin_pct * 100                     AS net_margin_pct,
    i.yoy_net_sales_growth * 100               AS yoy_growth_pct
FROM ulta.fact_income_statement i
JOIN ulta.dim_fiscal_period f USING (fiscal_year)
ORDER BY f.fiscal_year;

-- 2. E-commerce acceleration (pre vs. post COVID)
SELECT
    fiscal_year,
    ecommerce_net_sales / 1000000.0            AS ecomm_sales_m,
    ecommerce_pct_of_total * 100               AS ecomm_share_pct,
    ecommerce_yoy_growth * 100                 AS ecomm_growth_pct
FROM ulta.fact_ecommerce
ORDER BY fiscal_year;

-- 3. Store expansion vs. gross margin
SELECT
    s.fiscal_year,
    s.stores_end_of_year,
    s.new_stores_opened,
    s.comparable_sales_growth * 100            AS comp_sales_growth_pct,
    s.net_sales_per_store / 1000.0             AS sales_per_store_k,
    i.gross_margin_pct * 100                   AS gross_margin_pct
FROM ulta.fact_store_operations s
JOIN ulta.fact_income_statement i USING (fiscal_year)
ORDER BY s.fiscal_year;

-- 4. Loyalty program growth vs. revenue correlation
SELECT
    l.fiscal_year,
    l.active_members_m,
    l.yoy_member_growth * 100                  AS member_growth_pct,
    i.net_sales / 1000000.0                    AS net_sales_m,
    l.revenue_per_member
FROM ulta.fact_loyalty l
JOIN ulta.fact_income_statement i USING (fiscal_year)
ORDER BY l.fiscal_year;

-- 5. Free cash flow trend
SELECT
    fiscal_year,
    net_cash_from_operations / 1000000.0       AS operating_cf_m,
    capital_expenditures / 1000000.0           AS capex_m,
    free_cash_flow / 1000000.0                 AS fcf_m,
    fcf_margin_pct * 100                       AS fcf_margin_pct
FROM ulta.fact_cash_flow
ORDER BY fiscal_year;

-- 6. Product category mix over time
SELECT
    fiscal_year,
    category,
    net_sales / 1000000.0                      AS sales_m,
    pct_of_total_sales * 100                   AS pct_of_total,
    yoy_growth * 100                           AS yoy_growth_pct
FROM ulta.fact_segment
ORDER BY fiscal_year, pct_of_total_sales DESC;

-- 7. SG&A efficiency trend
SELECT
    fiscal_year,
    sg_and_a / 1000000.0                       AS sga_m,
    sg_and_a_pct_of_sales * 100                AS sga_pct_of_sales,
    net_sales / sg_and_a                       AS sales_per_sga_dollar
FROM ulta.fact_income_statement
ORDER BY fiscal_year;
