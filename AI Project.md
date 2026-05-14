# AI-Driven Financial ETL \& Analytics System

> \*\*Data Engineering · Live Project\*\*  
> End-to-end AWS pipeline extracting SEC 10-K financial filings into structured analytical datasets.  
> Reduced manual analysis time by \*\*80%\*\* through automation with full data lineage documentation.

\---

## Project Overview

This project delivers a fully automated financial data pipeline built on AWS cloud infrastructure. The system extracts SEC 10-K annual filings from EDGAR, combines them with internal financial data from Oracle SQL, transforms them through AWS Glue, and loads them into Amazon Redshift for structured analytics and reporting.

|Field|Details|
|-|-|
|**Type**|Data Engineering / Cloud Analytics|
|**Status**|Live|
|**Stack**|Python · Oracle SQL · AWS S3 · AWS Glue · Amazon Redshift|
|**Impact**|80% reduction in manual analysis time|
|**Data Source**|SEC EDGAR (public) + internal Oracle SQL|

\---

## Architecture

```
SEC EDGAR (10-K filings)          Oracle SQL (internal data)
         │                                  │
         └──────────┐          ┌────────────┘
                    ▼          ▼
              Python Ingestion Layer
              (parsing · validation · logging)
                         │
              ┌──────────┴────────────┐
              ▼                       ▼
        S3 — Raw Zone          S3 — Processed Zone      ← Data Lineage Log
        (JSON, CSV)            (Parquet, partitioned)
              │                       │
              └──────────┬────────────┘
                         ▼
                   AWS Glue ETL
                (PySpark jobs · schema enforcement)
                    │           │
                    ▼           ▼
             Glue Data Catalog   Amazon Redshift
             (schema registry)   (analytics DW)
                                      │
                                 BI \& Reporting
                              (dashboards · SQL queries)
```

See [`architecture/pipeline\_diagram.png`](architecture/pipeline_diagram.png) for the full visual diagram.

\---

## Key Features

* **Automated ingestion** — Python scripts extract SEC 10-K filings from EDGAR on a scheduled basis, eliminating manual downloads
* **Dual-source integration** — merges public SEC filings with internal Oracle SQL financial records into a unified schema
* **Scalable storage** — raw and processed data zones in S3 using Parquet format with date-based partitioning for query efficiency
* **Glue ETL pipeline** — PySpark jobs handle schema enforcement, data type casting, deduplication, and field standardisation
* **Data lineage** — full audit trail tracking each record from source to destination across all pipeline stages
* **Redshift analytics** — structured data warehouse enabling fast SQL-based financial analysis and reporting
* **80% efficiency gain** — reduced manual financial analysis time from \~5 hours to \~1 hour per reporting cycle

\---

## Tech Stack

|Layer|Technology|
|-|-|
|Ingestion|Python (requests, pandas, boto3)|
|Source DB|Oracle SQL|
|Object Storage|AWS S3|
|ETL|AWS Glue (PySpark)|
|Schema Registry|AWS Glue Data Catalog|
|Data Warehouse|Amazon Redshift|
|Orchestration|AWS Glue Workflows / CloudWatch Events|
|IaC|AWS CLI / manual provisioning|

\---

## Project Structure

```
├── ingestion/
│   ├── sec\_edgar\_extractor.py     # Fetches 10-K filings from SEC EDGAR
│   ├── oracle\_connector.py        # Oracle SQL connection and extraction
│   └── upload\_to\_s3.py            # Uploads raw files to S3 raw zone
│
├── glue\_jobs/
│   ├── transform\_filings.py       # PySpark ETL: raw → processed
│   ├── schema\_enforcement.py      # Data type casting and validation
│   └── lineage\_logger.py          # Writes lineage metadata to S3 log
│
├── sql/
│   ├── redshift\_schema.sql        # Redshift table definitions
│   ├── load\_processed.sql         # COPY commands to load from S3
│   └── analytics\_queries.sql      # Example analytical queries
│
├── architecture/
│   └── pipeline\_diagram.png       # End-to-end architecture diagram
│
├── .env.example                   # Environment variable template
├── DATASETS.md                    # Dataset access instructions
└── README.md
```

\---

## Datasets

The financial datasets used in this project exceed GitHub's file size limits.

See [`DATASETS.txt`](DATASETS.md) for data access instructions.

\---

## Results

|Metric|Before|After|
|-|-|-|
|Manual analysis time per cycle|\~5 hours|\~1 hour|
|Time reduction|—|**80%**|
|Data lineage coverage|None|100% end-to-end|
|Data freshness|Weekly (manual)|Automated on schedule|
|Error rate|Human-dependent|Validated at ingestion|

\---

## Author

**Ashley Ndum** 
Data Analyst \& Project Manager  

www.linkedin.com/in/ashleyjj
---

*For dataset access or project enquiries, please contact me via LinkedIn*

