# 📊 Retail Sales Analytics Project (SQL + Power BI)

## ⚡ Quick Insight

**A small fraction of customers generates a disproportionately large share of revenue.**
That immediately shifts business focus: retention, loyalty, and targeted marketing beat broad acquisition in ROI.

This project was built to answer real business questions like that — using SQL first, Power BI second.

![Executive Overview](screenshots\DB1.png)


---

## 🧠 Why I Built This

* Raw messy transactional data
* SQL-driven data modeling & analysis
* Business problem solving (not just charts)
* Dashboard for decision-makers

**SQL = business logic → Power BI = communication layer.**

---

## 🗂️ Dataset

**Online Retail Dataset (Kaggle)**
Transactional e-commerce data including:

* Orders & invoices
* Products
* Customers
* Countries
* Prices & quantities

~500k+ rows before cleaning.

---

## 🔧 Data Preparation (SQL)

### Cleaning Steps

* Removed negative quantities & returns
* Removed null customers
* Standardized date formats
* Structured staging → fact/dimension model

### Data Model Created

* `fact_sales`
* `dim_customers`
* `dim_products`
* Analytical SQL views for BI consumption

This mirrors warehouse design used in production analytics teams.

![Executive Overview](screenshots\SQL_query.png)


---

## ❓ Core Business Questions Solved

### Revenue & Growth

* How is monthly revenue trending?
* Is growth stable or volatile?
* Where are revenue drops happening?

### Customer Value

* Who generates most revenue?
* New vs repeat customer behavior?
* Average order value trends?

### Product & Geography

* Which products drive sales?
* Which countries contribute most revenue?

These are common real-world executive questions.

---

## 🧮 Key SQL Techniques Used

* CTEs for structured queries
* Window functions (`LAG`, cumulative %)
* Time series aggregation (`DATE_TRUNC`)
* Pareto analysis logic (80/20 principle)
* Fact/dimension modeling
* Analytical SQL views for Power BI integration

---

## 📈 Dashboard Overview

### Executive Overview

* Total revenue, customers, AOV, growth
* Monthly revenue trend
* Customer retention insights
* Top product performance

### Customer Concentration

* Pareto analysis of revenue drivers
* Clear retention strategy implications

### Geography & Products

* Revenue distribution by country
* Product performance ranking

---

## 💡 Business Insights Generated

* Revenue heavily concentrated among top customers
* Customer retention likely higher ROI than acquisition
* Seasonal revenue volatility observed
* Specific products consistently drive revenue
* Geographic concentration suggests targeted expansion opportunity

These are actionable, not theoretical.

---

## 🛠 Tech Stack


* PostgreSQL (SQL analysis, modeling)
* Power BI (dashboard visualization)
* VS Code
* Kaggle dataset

---

## 📂 Repository Structure

```
01_create_tables.sql      → Data model
02_problems.sql           → Analytical queries
03_powerbi_views.sql      → BI-ready views
Retail_SQL_Dashboard.pbix → Power BI dashboard
Dataset CSV               → Raw data
```

---

## 👤 Author
 
**Atik Riad**  
📧 azrofficial20@gmail.com  
🔗 [LinkedIn](https://www.linkedin.com/in/atikzamanriad/)

