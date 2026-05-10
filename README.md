# EconomicPulse
### Regional Economic Indicators and Business Analytics Platform

A hybrid database platform that integrates structured economic time-series data with unstructured policy documents, enabling stakeholders to perform regional economic analysis, policy impact tracking, and recession risk assessment.

---

## Overview

EconomicPulse combines the strengths of relational and NoSQL databases to answer questions that neither alone can handle well - pairing hard metrics like GDP and employment rates with the qualitative context of Federal Reserve minutes, CBO reports, and state legislation.

**Built for three core use cases:**
- Regional economic health monitoring across states, counties, and metropolitan areas
- Policy impact analysis linking legislation to economic indicator shifts
- Recession risk prediction using multi-source data signals

---

## Architecture

```
MySQL (Structured)                  MongoDB (Unstructured)
- GDP indicators                    - FOMC meeting minutes
- Employment data                   - CBO reports
- Housing prices                    - State legislation
- NAICS industry hierarchy          - News articles
- 15 relational tables              - Sentiment scores
                                    - 3 collections

Both layers feed into the Python / Jupyter Analytics Layer
(SQL queries + Matplotlib visualizations)
```

Data Sources: FRED API, Bureau of Economic Analysis (BEA), Bureau of Labor Statistics (BLS)

---

## Tech Stack

| Layer | Technology |
|---|---|
| Relational Database | MySQL |
| NoSQL Database | MongoDB Atlas |
| Analytics & Visualization | Python, Jupyter Notebook, Matplotlib |
| Data Modeling | EER Diagrams, UML Class Diagrams (Lucidchart) |
| Schema Design | 15 normalized relational tables |

---

## Repository Structure

```
EconomicPulse/

README.md
mysql/
    schema.sql              # Full DDL - table creation, constraints, indexes
    queries.sql             # Analytical SQL queries
mongodb/
    collections.js          # Collection structure and sample documents
    queries.js              # Aggregation pipeline queries
notebooks/
    economicpulse_analytics.ipynb   # Python analytics application
diagrams/
    eer_diagram.png         # Enhanced Entity-Relationship diagram
    uml_class_diagram.png   # UML Class diagram
report/
    economicpulse_report.pdf        # Full project documentation
```

---

## Database Design Highlights

**MySQL (Relational)**
- 15 normalized tables covering regions, economic indicators, industries, and time-series measurements
- `REGION` entity specialized into `METROPOLITAN_AREA`, `COUNTY`, and `STATE` (disjoint, total specialization)
- `ECONOMIC_INDICATOR` specialized into `GDP_INDICATOR`, `EMPLOYMENT_INDICATOR`, and `HOUSING_INDICATOR`
- `ANALYTICS_TARGET` modeled as a union type (categorization) over `REGION` and `INDUSTRY`
- Self-referencing `INDUSTRY` entity for NAICS hierarchy (parent-child classification)

**MongoDB (NoSQL)**
- 3 collections: `policy_documents`, `news_articles`, `research_reports`
- Flexible schema accommodates nested metadata, array-based tags, and full-text fields
- Sentiment scores embedded directly in documents for fast filtering

---

## Python Analytics Application

The Jupyter notebook connects directly to MySQL and runs 5 analytical queries, generating visualizations to surface economic insights:

1. Regional GDP growth comparison across states
2. Employment trend analysis by industry sector
3. Housing price index movement over time
4. Correlation between policy events and indicator shifts
5. Recession risk signal aggregation

```python
import mysql.connector
import matplotlib.pyplot as plt

conn = mysql.connector.connect(
    host="localhost",
    port=3306,
    user="root",
    database="economicpulse"
)
```

---

## Getting Started

**Prerequisites**
- MySQL 8.0+
- MongoDB Atlas account (free tier sufficient)
- Python 3.8+ with `mysql-connector-python` and `matplotlib`

**Setup**
```bash
# 1. Clone the repo
git clone https://github.com/jaira26/EconomicPulse.git
cd EconomicPulse

# 2. Load MySQL schema and data
mysql -u root -p < mysql/schema.sql

# 3. Install Python dependencies
pip install mysql-connector-python matplotlib jupyter

# 4. Launch the analytics notebook
jupyter notebook notebooks/economicpulse_analytics.ipynb
```

For MongoDB setup, create a free cluster on [MongoDB Atlas](https://www.mongodb.com/atlas) and update the connection string in the notebook.

---

## Team

| Name | Role |
|---|---|
| Jairaghavendra Sridhar | Database Design, MySQL Implementation, Python Analytics |
| Raj Mehta | MongoDB Design, Data Modeling, Documentation |

**Course:** IE6700 - Data Management for Analytics
**Institution:** Northeastern University, Boston MA

---

## License

This project was developed as part of academic coursework at Northeastern University.
