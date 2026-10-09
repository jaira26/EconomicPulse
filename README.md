# EconomicPulse

### Regional Economic Indicators and Business Analytics Platform

A hybrid database platform that integrates structured economic time-series data with unstructured policy documents, enabling regional economic analysis, policy impact tracking, and recession risk assessment.

---

## Overview

EconomicPulse combines the strengths of relational and NoSQL databases to answer questions that neither handles well alone, pairing hard metrics like GDP and unemployment rates with the qualitative context of Federal Reserve minutes, CBO reports, and regional news.

**Designed to support three core use cases:**

- Regional economic health monitoring across states, counties, and metropolitan areas
- Policy impact analysis linking documents and their sentiment to economic indicators
- Recession risk assessment using multiple data signals

---

## Architecture

```
MySQL (Structured)                  MongoDB Atlas (Unstructured)
- GDP indicators                    - Policy documents (FOMC, CBO)
- Employment data                   - News articles
- Housing prices                    - Research papers
- NAICS industry hierarchy          - Sentiment scores
- 15 relational tables              - 3 collections

Both layers feed into the Python / Jupyter analytics layer
(SQL queries + Matplotlib visualizations)
```

Data: sample dataset modeled on indicators published by FRED, the Bureau of Economic Analysis (BEA), and the Bureau of Labor Statistics (BLS)

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| Relational Database | MySQL |
| NoSQL Database | MongoDB Atlas |
| Analytics & Visualization | Python, Jupyter Notebook, Matplotlib |
| Data Modeling | EER Diagrams, UML Class Diagrams |
| Schema Design | 15 normalized relational tables |

---

## Repository Structure

```
EconomicPulse/
|
|-- README.md
|-- economicpulse_setup.sql             # Creates the database, all 15 tables, constraints, and sample data
|-- economicpulse_queries.sql           # 13 analytical SQL queries
|-- economicpulse_mongodb_queries.txt   # 10 MongoDB queries, including a $group aggregation
|-- economicpulse_python_notebook.html  # Python analytics application (exported notebook)
|-- EER AND UML DIAGRAMS.docx           # EER and UML class diagrams
```

---

## Database Design Highlights

**MySQL (Relational)**

- 15 normalized tables covering regions, economic indicators, industries, documents, users, and time-series observations
- `REGION` specialized into `METROPOLITAN_AREA`, `COUNTY`, and `STATE` (disjoint, total specialization)
- `ECONOMIC_INDICATOR` specialized into `GDP_INDICATOR`, `EMPLOYMENT_INDICATOR`, and `HOUSING_INDICATOR`
- `ANALYTICS_TARGET` modeled as a union type over `REGION` and `INDUSTRY`, enforced with a `CHECK` constraint so each target is exactly one of the two
- Self-referencing `INDUSTRY` table for the NAICS hierarchy (parent-child classification)
- `DOCUMENT_REGION` resolves the many-to-many relationship between documents and the regions they reference

**MongoDB (NoSQL)**

- 3 collections: `policy_documents`, `news_articles`, `research_papers`
- Flexible schema accommodates nested objects (such as interest rate decisions) and array fields (such as regions mentioned)
- Sentiment scores embedded directly in documents for fast filtering

---

## SQL Queries

The 13 queries in `economicpulse_queries.sql` demonstrate a range of SQL techniques:

| Technique | Example |
| --- | --- |
| Multi-table joins with `CASE` | Classify each region as metro, county, or state |
| Aggregation with `GROUP BY` and `HAVING` | Documents referencing more than two regions |
| Self-join | Parent and child industries in the NAICS hierarchy |
| Correlated subquery | Latest housing value for each region |
| `COALESCE` across a union type | Show each analytics target as a region or an industry |
| `NOT EXISTS` | Users who have never run a risk query |
| `UNION` | Combined list of metro cities and state capitals |
| Scalar subquery and derived table | Each region's population as a percentage of the average |

---

## MongoDB Queries

The 10 queries in `economicpulse_mongodb_queries.txt` cover:

- Equality filters (all policy documents)
- Comparison operators `$gt` and `$lt` (positive and negative sentiment)
- Array field search (documents mentioning a specific region)
- Dot notation for nested fields (interest rate hold decisions)
- Multi-condition filters (document type, sentiment, and outlook together)
- A `$group` aggregation (document count and average sentiment by economic outlook)

---

## Python Analytics Application

The Jupyter notebook connects directly to MySQL, runs 5 embedded SQL queries, and performs analytics on the results:

1. Regional overview: population statistics and breakdown by region type
2. Unemployment trends: min, max, and average per region, with an improving/worsening trend label
3. Document sentiment by region: average policy and news sentiment, classified as positive, neutral, or negative
4. Housing market comparison: latest housing values per region, with highest and lowest
5. User activity: query patterns by user role, query type, and analytics target

The notebook also produces three charts: average unemployment by region, region type distribution, and document sentiment scores.

```python
import mysql.connector
import getpass

conn = mysql.connector.connect(
    host="localhost",
    port=3306,
    user="root",
    password=getpass.getpass("MySQL password: "),
    database="economicpulse"
)
```

---

## Getting Started

**Prerequisites**

- MySQL 8.0+
- MongoDB Atlas account (free tier is sufficient)
- Python 3.8+ with `mysql-connector-python` and `matplotlib`

**Setup**

```
# 1. Clone the repo
git clone https://github.com/jaira26/EconomicPulse.git
cd EconomicPulse

# 2. Create the MySQL database, tables, and sample data
mysql -u root -p < economicpulse_setup.sql

# 3. Run the analytical queries in MySQL Workbench
#    Open economicpulse_queries.sql and execute

# 4. Install Python dependencies
pip install mysql-connector-python matplotlib jupyter
```

For MongoDB, create a free cluster on [MongoDB Atlas](https://www.mongodb.com/atlas), create the three collections, and run the queries from `economicpulse_mongodb_queries.txt` in the Atlas filter and aggregation tabs.

---

## Author

**Jairaghavendra Sridhar**
MS Data Analytics Engineering, Northeastern University
[LinkedIn](https://linkedin.com/in/jairaghavendrasridhar26) | [GitHub](https://github.com/jaira26)

**Course:** IE6700 - Data Management for Analytics, Northeastern University
