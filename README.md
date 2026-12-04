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
PostgreSQL
    |
    v
Google BigQuery (Data Warehouse)
    |
    v
dbt (Data Transformation & Testing)
    |
    v
Metabase (Dashboard & Analytics)

Apache Airflow orchestrates the pipeline.
```

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data extraction and processing |
| PostgreSQL | Source database |
| Google BigQuery | Cloud data warehouse |
| dbt | Data transformation, modeling, and testing |
| Apache Airflow | Pipeline orchestration |
| Metabase | Data visualization and dashboard |
| Docker | Containerization |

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

| Model | Description |
|---|---|
| `fct_event_impact` | Measures IHSG performance and recovery around verified events. |
| `fct_market_day` | Provides daily market performance and rolling volatility metrics. |
| `dim_date` | Provides calendar attributes for date-based analysis. |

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

## Metabase Dashboard

![IHSG Event Impact Analysis Dashboard](docs/screenshots/ihsg_dashboard.png)

![IHSG Event Impact Analysis Dashboard - Part 2](docs/screenshots/ihsg_dashboard_2.png)

## Pipeline Orchestration

Apache Airflow orchestrates the daily pipeline through the following tasks:

1. Extract data from external sources.
2. Process and transform extracted data.
3. Load processed data into PostgreSQL.
4. Load data into Google BigQuery.
5. Execute dbt models and data quality tests.

The pipeline is containerized using Docker Compose.

## Important Considerations

- News articles are treated as potential event candidates, not automatically as independent market events.
- The event registry contains manually verified events to improve event classification and announcement-date accuracy.
- Event impact analysis identifies observed market movements around announcements; it does not establish causation.
- Recovery is measured against the IHSG closing price immediately before the event.
- D+20 analysis requires sufficient subsequent trading-day data.

## Project Objective

This project demonstrates an end-to-end Data Engineering workflow, covering data ingestion, processing, warehousing, transformation, orchestration, data quality testing, and business intelligence.

It also demonstrates how structured financial data can be transformed into analytical insights that help explore the relationship between economic events and Indonesian stock market behavior.