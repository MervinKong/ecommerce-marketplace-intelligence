
# E-Commerce Marketplace Intelligence

## Project Overview

An end-to-end data analytics project examining the performance
of Olist, a Brazilian e-commerce marketplace, using Python,
PostgreSQL, SQL and Power BI.

The project analyses approximately 100,000 historical orders
to identify business opportunities across sales, products,
customer behaviour, seller performance and logistics.

### Executive Overview
![Executive Overview](docs/screenshots/executive_overview.png)

## Technology Stack

- Python (Pandas, data processing and ETL)
- PostgreSQL (relational database management)
- SQL (data cleaning, validation and business analysis)
- Power BI (data modelling and interactive reporting)
- DAX (business metrics and dynamic calculations)
- Git and GitHub (version control and documentation)

## Dataset

Source: Brazilian E-Commerce Public Dataset by Olist

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The dataset contains anonymised commercial transaction data
from 2016 to 2018.

## Project Workflow

1. Data collection and exploratory analysis
2. Data cleaning and validation using Python
3. Relational database design in PostgreSQL
4. ETL pipeline development
5. Business analysis using SQL
6. Power BI data modelling and DAX calculations
7. Dashboard development
8. Cross-validation of dashboard metrics against SQL
9. Business recommendations

## Key Performance Indicators

| Metric | Result |
|---|---:|
| Total Orders | 99,441 |
| Delivered Orders | 96,478 |
| Delivered GMV | R$13,221,498.11 |
| Average Order Value | R$137.04 |
| Unique Delivered Customers | 93,358 |
| Repeat Customer Rate | 3.00% |
| Active Sellers | 2,970 |
| On-time Delivery Rate | 93.23% |
| Average Delivery Duration | 12.56 days |
| Cancellation Rate | 0.63% |

GMV represents merchandise value from delivered orders,
excluding freight, rather than Olist's own revenue.

## Power BI Report

The report consists of five interactive pages:

1. Executive Overview
2. Product Performance
3. Customer Intelligence
4. Seller Performance
5. Logistics Performance

- [Data Model Documentation](powerbi/model.md)
- [DAX Measures](powerbi/measures.dax)
- [SQL Analysis Scripts](sql/)
- [Python ETL Scripts](scripts/)

## Key Business Findings

- Only 3% of customers made multiple purchases during
  the observed period.
- Late orders received an average review score of 2.27,
  compared with 4.29 for on-time orders.
- The top 10 sellers contributed 13.27% of delivered GMV.
- Health and beauty was the highest-GMV product category,
  generating approximately R$1.23 million.
- Alagoas recorded a late delivery rate of 21.41%,
  compared with the overall rate of 6.77%.

## Business Recommendations

- Develop and test customer retention initiatives.
- Investigate delivery delays in underperforming regions.
- Improve proactive communication regarding late deliveries.
- Explore growth opportunities in high-performing categories.
- Monitor seller concentration and marketplace diversification.

## Limitations

- The analysis is based on historical data from 2016 to 2018.
- Repeat purchasing is measured within the observed period
  and is not a formal cohort retention rate.
- Associations between delivery performance and review scores
  do not establish causation.
- RFM customer segments are based on analyst-defined thresholds.
- GMV does not account for marketplace commissions or profitability.


## Reproducing the Project

### 1. Prerequisites

- Python
- PostgreSQL
- Power BI Desktop

### 2. Install Python dependencies

```bash
pip install -r requirements.txt
```

### 3. Download the dataset

Download the Olist dataset from Kaggle and extract the
nine CSV files into the `data/raw/` directory.

The raw dataset is not included in this repository.

### 4. Profile the data

```bash
py scripts/01_data_profiling.py
```

### 5. Create a PostgreSQL database

Create a new database named `ecommerce_analysis`.

```sql
CREATE DATABASE ecommerce_analysis;
```

### 6. Initialise the database schema

```bash
psql -U postgres -d ecommerce_analysis -v ON_ERROR_STOP=1 -f sql/01_create_tables.sql
psql -U postgres -d ecommerce_analysis -v ON_ERROR_STOP=1 -f sql/02_create_remaining_tables.sql
```

### 7. Load the datasets

```bash
py scripts/02_load_database.py
```

Enter your local PostgreSQL password when prompted.

### 8. Execute the analytical SQL scripts

Run SQL scripts 03 through 09 in numerical order
against the ecommerce_analysis database.

These scripts perform business analysis and create
the reporting views required by Power BI.

### 9. Build the Power BI report

Connect Power BI Desktop to the local PostgreSQL database
and import the following views:

- vw_bi_orders
- vw_bi_items
- vw_bi_calendar
- vw_customer_rfm

Configure the table relationships and DAX measures.

### 10. Validate the results

```bash
psql -U postgres -d ecommerce_analysis -v ON_ERROR_STOP=1 -f sql/10_dashboard_validation.sql
```

Compare the SQL results against the Power BI report.

Note: The `py` command is intended for Windows users.
Use `python` or `python3` on other operating systems.

## Dashboard Previews

### Product Performance
![Product Performance](docs/screenshots/product_performance.png)

### Customer Intelligence
![Customer Intelligence](docs/screenshots/customer_intelligence.png)

### Seller Performance
![Seller Performance](docs/screenshots/seller_performance.png)

### Logistics Performance
![Logistics Performance](docs/screenshots/logistics_performance.png)
