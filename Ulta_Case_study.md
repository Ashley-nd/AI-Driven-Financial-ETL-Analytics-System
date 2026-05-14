# Ulta Beauty — Financial ETL \& Analytics Proof of Concept

> \*\*Data Engineering · Proof of Concept\*\*  
> End-to-end AWS pipeline extracting Ulta Beauty (NASDAQ: ULTA) SEC 10-K filings into structured analytical datasets for financial trend analysis, retail performance tracking, and loyalty program insights.

\---

## Project Overview

This proof of concept demonstrates the full ETL pipeline using **Ulta Beauty's** publicly available SEC 10-K annual filings as the data source. Ulta Beauty is the largest U.S. beauty retailer, operating 1,400+ stores across 50 states with over 42 million active loyalty members — making it a rich, multi-dimensional dataset for financial and operational analysis.

|Field|Details|
|-|-|
|**Company**|Ulta Beauty, Inc.|
|**Ticker**|ULTA (NASDAQ)|
|**Filing Type**|SEC 10-K Annual Reports|
|**Years Covered**|FY2018 – FY2024 (7 years)|
|**Data Source**|SEC EDGAR (public)|
|**Pipeline**|Python → S3 → AWS Glue → Redshift|
|**Analysis Focus**|Revenue trends, store expansion, e-commerce, loyalty program|

\---

## Why Ulta Beauty?

Ulta's 10-K filings are exceptionally rich for analytical work because the business spans multiple revenue streams and operational dimensions:

* **Dual revenue model** — product sales + salon services
* **Loyalty program data** — Ultamate Rewards: 42M+ active members
* **E-commerce trajectory** — accelerated digital growth post-2020
* **Aggressive store expansion** — 1,400+ locations with consistent new openings
* **Gross margin story** — shifting product mix affects profitability over time
* **Post-COVID recovery** — clear financial inflection point visible in the data

\---

## Architecture

```
SEC EDGAR (ULTA 10-K filings FY2018–FY2024)
                    │
                    ▼
         Python Ingestion Layer
         (SEC EDGAR API · PDF/XBRL parsing · validation)
                    │
         ┌──────────┴────────────┐
         ▼                       ▼
   S3 — Raw Zone          S3 — Processed Zone      ← Lineage Log
   (XBRL, JSON)           (Parquet, partitioned
                           by fiscal year)
         │                       │
         └──────────┬────────────┘
                    ▼
             AWS Glue ETL
          (PySpark · schema enforcement
           · field standardisation)
               │           │
               ▼           ▼
      Glue Data Catalog   Amazon Redshift
      (schema registry)   (analytics DW)
                               │
                     ┌─────────┴──────────┐
                     ▼                    ▼
              Financial analysis    Operational KPIs
              (revenue, margins)    (stores, loyalty,
                                     e-commerce)
```

\---

## Key Analytical Questions

|#|Question|Data Required|
|-|-|-|
|1|How has Ulta's revenue trended over 7 years?|Income statement — net sales by year|
|2|Did e-commerce growth accelerate post-COVID?|E-commerce % of net sales (2018–2024)|
|3|Does opening more stores hurt gross margins?|Store count vs. gross margin %|
|4|How does loyalty member growth correlate with revenue?|Member count vs. net sales YoY|
|5|How did salon services perform vs. product sales?|Revenue segment breakdown|
|6|How efficient is SG\&A spend relative to revenue?|SG\&A as % of net sales over time|
|7|What is Ulta's free cash flow trend?|Operating cash flow minus capex|

\---

## Project Structure

```
├── ingestion/
│   ├── edgar\_fetcher.py           # Pulls ULTA 10-K filings from SEC EDGAR API
│   ├── xbrl\_parser.py             # Parses XBRL financial data into structured JSON
│   ├── pdf\_extractor.py           # Extracts tables from PDF 10-K filings
│   └── upload\_to\_s3.py            # Uploads raw files to S3 raw zone
│
├── glue\_jobs/
│   ├── transform\_income\_stmt.py   # Cleans and standardises income statement data
│   ├── transform\_operations.py    # Transforms store count, e-comm, loyalty data
│   ├── schema\_enforcement.py      # Data type casting and null handling
│   └── lineage\_logger.py          # Writes lineage metadata per pipeline run
│
├── sql/
│   ├── redshift\_schema.sql        # All Redshift table definitions
│   ├── load\_processed.sql         # COPY commands from S3 to Redshift
│   └── analytics\_queries.sql      # Pre-built analytical queries
│
├── notebooks/
│   └── ulta\_eda.ipynb             # Exploratory analysis of extracted data
│
├── architecture/
│   └── pipeline\_diagram.png       # End-to-end architecture diagram
│
├── .env.example                   # Environment variable template
├── DATASETS.md                    # Dataset access instructions
└── README.md
```

\---

## Setup

### Prerequisites

* Python 3.9+
* AWS account with S3, Glue, and Redshift access
* AWS CLI configured (`aws configure`)

### Installation

```bash
git clone https://github.com/yourusername/ulta-financial-etl.git
cd ulta-financial-etl
pip install -r requirements.txt
cp .env.example .env   # fill in your credentials
```

### Running the Pipeline

```bash
# Step 1 — Fetch Ulta 10-K filings from SEC EDGAR
python ingestion/edgar\_fetcher.py --ticker ULTA --years 2018 2024

# Step 2 — Parse and upload to S3
python ingestion/xbrl\_parser.py
python ingestion/upload\_to\_s3.py

# Step 3 — Trigger Glue ETL job
aws glue start-job-run --job-name ulta-transform-income-stmt
aws glue start-job-run --job-name ulta-transform-operations

# Step 4 — Load into Redshift
psql -h $REDSHIFT\_HOST -U $REDSHIFT\_USER -d $REDSHIFT\_DATABASE -f sql/load\_processed.sql
```

\---

## Sample Output

After the pipeline runs, Redshift will contain structured tables ready for analysis:

```sql
-- Revenue trend over 7 fiscal years
SELECT fiscal\_year, net\_sales, yoy\_growth\_pct
FROM ulta.fact\_income\_statement
ORDER BY fiscal\_year;

-- E-commerce share of total revenue
SELECT fiscal\_year, ecommerce\_sales, ecommerce\_pct\_of\_total
FROM ulta.fact\_ecommerce
ORDER BY fiscal\_year;

-- Loyalty program growth vs revenue
SELECT fiscal\_year, loyalty\_members\_m, net\_sales
FROM ulta.fact\_loyalty
ORDER BY fiscal\_year;
```

\---

## Datasets

The full extracted datasets exceed GitHub's file size limits.

&#x20;[`DATASETS.md`](DATASETS.md) for data access instructions.

\---

## Author

**Ashley Ndum**
Data Analyst \& Project Manager  
www.linkedin.com/in/ashleyjj

\---

*SEC 10-K filings are public documents available via* [*SEC EDGAR*](https://www.sec.gov/cgi-bin/browse-edgar?action=getcompany&CIK=ULTA&type=10-K)*.*

