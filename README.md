# Indonesia Stock Exchange (IHSG) Market & Event Impact Analysis

An end-to-end Data Engineering project that analyzes Indonesian stock market movements, economic events, market volatility, and USD/IDR exchange-rate movements.

The project aims to answer:

> **Which types of economic or regulatory events coincide with sharp IHSG declines or heavy market movements, and how long does the market take to recover?**

## Project Overview

This project builds an automated data pipeline that collects, processes, transforms, and analyzes Indonesian financial market data.

It combines historical IHSG data, Bank Indonesia JISDOR exchange rates, financial news, and manually verified economic events to explore market behavior around significant announcements.

## Architecture

```text
Data Sources
    |
    v
Python Data Extraction
    |
    v
Data Processing & Transformation
    |
    v
PostgreSQL (Local Landing Database)
    |
    v
Google BigQuery (Analytical Data Warehouse)
    |
    v
dbt (Data Transformation & Testing)
    |
    v
Metabase (Dashboard & Analytics)

Apache Airflow orchestrates the pipeline.
```

### Database Architecture

PostgreSQL and BigQuery serve different purposes in this project:

- **PostgreSQL:** Acts as the local landing database, storing processed data before it is transferred to the cloud warehouse.
- **Google BigQuery:** Acts as the analytical data warehouse, where data is modeled using dbt and prepared for analytical queries and visualization.

This separation provides a structured ingestion process and a dedicated environment for analytical workloads.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data extraction and processing |
| PostgreSQL | Local landing database |
| Google BigQuery | Cloud data warehouse |
| dbt | Data transformation, modeling, and testing |
| Apache Airflow | Pipeline orchestration |
| Metabase | Data visualization and dashboard |
| Docker | Containerization |

## Repository Structure

```text
indonesia-stock-exchange/
│
├── dags/
│   └── ihsg_pipeline.py
│
├── data/
│   └── reference/
│
├── dbt/
│   └── ihsg_warehouse/
│       ├── models/
│       │   ├── staging/
│       │   ├── intermediate/
│       │   └── marts/
│       ├── seeds/
│       ├── dbt_project.yml
│       └── packages.yml
│
├── docs/
│   └── screenshots/
│
├── src/
│   └── processing/
│
├── docker-compose.yml
├── Dockerfile
├── Dockerfile.airflow
├── requirements.txt
└── README.md
```

## Data Sources

| Source | Data |
|---|---|
| Yahoo Finance | IHSG historical market data (`^JKSE`) |
| Bank Indonesia | JISDOR USD/IDR exchange rates |
| CNN Indonesia | Economic and financial news |
| Manually verified event registry | Selected economic, regulatory, and market events |

## Data Transformation

The warehouse follows a staging, intermediate, and marts modeling approach using dbt.

### Staging

- `stg_ihsg_daily`
- `stg_bi_jisdor`
- `stg_cnn_articles`

Raw source data is standardized into consistent structures.

### Intermediate

Intermediate models prepare the data for analysis, including:

- Combining IHSG trading data with USD/IDR exchange rates.
- Mapping financial news to trading dates.
- Identifying potential economic event candidates.
- Mapping verified events to their corresponding trading days.

### Marts

| Model | Grain | Description |
|---|---|---|
| `fact_market_day` | One row per trading day | Daily market performance and rolling volatility metrics. |
| `fact_event_impact` | One row per verified event | IHSG performance and recovery metrics around verified events. |

## Data Scope & Key Findings

### Data Coverage

- **IHSG historical data:** October 21, 2024 - December 4, 2026
- **Verified market events:** 11 events (E001–E011)
- **Market indicators:** IHSG daily prices, returns, rolling volatility, and USD/IDR JISDOR rates.

### Key Findings

- **Macro & Monetary Policy Shocks (`E003`, `E005`):** The sharpest immediate Day-0 declines occurred around central bank decisions. Following the October 29, 2026 Fed FOMC rate hold (`E003`), IHSG fell **-3.49%** on Day 0 (reaching **-4.77%** by D+5) before recovering to its pre-event close after **11 trading days** (November 13, 2026). Similarly, Bank Indonesia's 25 bps rate hike to 6.00% on November 18, 2026 (`E005`) coincided with a **-1.07%** Day-0 drop (**-2.09%** by D+1) and recovered within **7 trading days** (November 27, 2026).
  
- **Delayed vs. Immediate Reactions:** Across all 11 tracked events, **6 events** recorded positive Day-0 returns (`no_drop` on Day 0), **3 events** declined on Day 0 and subsequently recovered within 2–11 trading days, and **2 recent December events** (`E008`, `E011`) remained unrecovered within the active observation window (`has_full_window = false`). Even when Day 0 was positive, delayed drawdowns still appeared—such as `E007` and `E010` on October 22, 2026, which gained **+1.12%** on Day 0 before dropping **-4.32%** by D+5.

The analysis focuses on observed market behavior around events and does not establish causal relationships.

## Key Analytical Metrics

### Event Impact

- IHSG returns at D0, D+1, D+5, and D+20.
- Cumulative returns relative to the pre-event closing price.
- Recovery percentage after an initial market decline.
- Recovery date and number of trading days required to recover.
- Recovery status: recovered, not recovered, or no drop.

### Market Performance

- Daily IHSG returns.
- 60-trading-day rolling standard deviation.
- Daily return standardized against recent volatility.
- USD/IDR JISDOR buy and sell rates.

## Metabase Dashboard

The dashboard combines market-level indicators with event-specific analysis.

**Dashboard sections:**

1. **Market Overview** — IHSG daily returns, market volatility, and USD/IDR exchange rates.
2. **Event Impact** — IHSG performance across different time horizons after verified events.
3. **Recovery Analysis** — Recovery percentages, recovery duration, and recovery status.

![IHSG Event Impact Analysis Dashboard](docs/screenshots/ihsg_dashboard.png)

![IHSG Event Impact Analysis Dashboard - Part 2](docs/screenshots/ihsg_dashboard_2.png)

## Pipeline Orchestration

Apache Airflow orchestrates the pipeline through the following tasks:

1. Extract data from external sources.
2. Process and transform extracted data.
3. Load processed data into PostgreSQL.
4. Load data into Google BigQuery.
5. Execute dbt models and data quality tests using `dbt build`.

The pipeline is containerized using Docker Compose.

## Quickstart / Setup

### Prerequisites

- Docker Desktop with Docker Compose.
- Google Cloud project with BigQuery access.
- Google Cloud Application Default Credentials.
- dbt profile configured for the BigQuery target.

### 1. Clone the repository

```bash
git clone https://github.com/erlandorian-lgtm/indonesia-stock-exchange.git
cd indonesia-stock-exchange
```

### 2. Configure environment variables

Create a `.env` file in the project root based on the variables required by `docker-compose.yml`.

Configure the required PostgreSQL, Airflow database, SMTP, and Airflow alert email variables.

Do not commit `.env` files, passwords, API keys, or credential files to GitHub.

### 3. Configure Google Cloud credentials

Set up Google Cloud Application Default Credentials on your local machine:

```bash
gcloud auth application-default login
```

Ensure your Google Cloud account has the necessary BigQuery permissions and that your dbt profile is configured under `~/.dbt/`.

### 4. Start the services

```bash
docker compose up --build -d
```

Airflow initializes its metadata database through the `airflow-init` service.

### 5. Access Airflow

Open:

```text
http://localhost:8080
```

Enable and trigger the `ihsg_pipeline` DAG.

The DAG executes the extraction, processing, loading, and dbt build tasks.

### 6. Run dbt manually (optional)

To execute dbt from the Airflow scheduler container:

```bash
docker compose exec airflow-scheduler bash
```

Then:

```bash
cd /opt/airflow/project/dbt/ihsg_warehouse
dbt build
```

To run only data quality tests:

```bash
dbt test
```

## Important Considerations

- News articles are treated as potential event candidates, not automatically as independent market events.
- The event registry contains manually verified events to improve event classification and announcement-date accuracy.
- Event impact analysis identifies observed market movements around announcements; it does not establish causation.
- Recovery is measured against the IHSG closing price immediately before the event.
- D+20 analysis requires sufficient subsequent trading-day data.
- The recovery percentage measures how much of the initial decline has been recovered, not simply the cumulative return.

## Project Objective

This project demonstrates an end-to-end Data Engineering workflow, covering data ingestion, processing, warehousing, transformation, orchestration, data quality testing, and business intelligence.

It also demonstrates how structured financial data can be transformed into analytical insights that help explore the relationship between economic events and Indonesian stock market behavior.
