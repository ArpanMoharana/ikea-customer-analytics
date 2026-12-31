# Customer Analytics | SQL Server, Python & Power BI

[![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/sql-server)
[![SSMS](https://img.shields.io/badge/SSMS-Database%20tools-4479A1)](https://learn.microsoft.com/sql/ssms/)
[![Python](https://img.shields.io/badge/Python-3.11-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![pandas](https://img.shields.io/badge/pandas-Data%20analysis-150458?logo=pandas&logoColor=white)](https://pandas.pydata.org/)
[![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?logo=jupyter&logoColor=white)](https://jupyter.org/)
[![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?logo=powerbi&logoColor=black)](https://powerbi.microsoft.com/desktop/)

**Implemented by Arpan Moharana**

An end-to-end customer analytics project built with **SQL Server, Python, and Power BI**. It takes public retail transactions through data cleaning, customer analysis, and interactive reporting.

> **Dataset notice:** The source is **Online Retail II**, a public dataset about an unnamed UK-based online retailer. It is not IKEA data. The IKEA-themed report is for presentation only; this project is not affiliated with or endorsed by IKEA.

---

## Project pipeline

```mermaid
flowchart LR
    A["UCI Online Retail II<br/>two annual data sheets"] --> B["SQL Server + SSMS<br/>import, combine, validate,<br/>deduplicate"]
    B --> C["RetailCleaned.csv"]
    C --> D["Jupyter Notebook<br/>Python + pandas<br/>RFM, segments, churn"]
    D --> E["EcommerceDashboardData.xlsx"]
    E --> F["Power BI Desktop<br/>interactive report"]
```

| Stage | Purpose | Output |
| --- | --- | --- |
| **SQL Server / SSMS** | Import and combine the two annual sheets; convert dates and prices; inspect data quality; remove exact duplicate transactions. | `dbo.RetailCleaned` → `RetailCleaned.csv` |
| **Python / pandas / Jupyter** | Calculate customer-level RFM measures and scores, assign segments, flag inactivity, and join customer metrics back to transactions. | `EcommerceDashboardData.xlsx` |
| **Power BI Desktop** | Explore customer, revenue, segment, country, and churn views. | Interactive two-page report and PDF preview |

---

## Power BI report

The report contains two pages: **Business Analysis Overview** and **RFM Analysis**. Both pages have slicers for **Month, Day, Quarter, Year, Country, Segment, and IsChurned**, plus a **Clear all slicers** button.

### 1. Business Analysis Overview

**Headline KPIs**

- Total customers
- Total revenue
- Average customer value
- Churned percentage

**Bookmark switch: Revenue ↔ Customers**

The bookmark buttons change the measure shown across the segment and retention visuals, as well as the monthly, quarterly, and yearly trends.

| Bookmark view | Main visuals |
| --- | --- |
| **Revenue** | Total revenue by segment; revenue contribution by segment; revenue trends by month, quarter, and year. |
| **Customers** | Customer count by segment; retained/churned customer counts by segment; customer trends by month, quarter, and year. |

**Revenue bookmark view**

![Business Overview — Revenue bookmark: revenue by segment, churn retention, and revenue trends](screenshots/overview-bookmark-revenue.png)

**Customers bookmark view**

![Business Overview — Customers bookmark: customer counts, retention, and customer trends](screenshots/overview-bookmark-customers.png)

### 2. RFM Analysis

**Bookmark switch: Segment ↔ Country**

The bookmark buttons change the summary table and comparison chart between customer segments and countries.

| Bookmark view | Main visuals |
| --- | --- |
| **Segment** | Segment performance table with customer count, revenue, and average R, F, and M scores; average customer value by segment. |
| **Country** | Country performance table with customer count, revenue, and average R, F, and M scores; top five countries by average customer value. |

Both bookmark views also show churn percentage by month, quarter, and year. Conditional colors in the performance tables help compare average RFM scores.

**Segment bookmark view**

![RFM Analysis — Segment bookmark: segment performance table, customer value, and churn trends](screenshots/rfm-bookmark-segment.png)

**Country bookmark view**

![RFM Analysis — Country bookmark: country performance table, top-five value chart, and churn trends](screenshots/rfm-bookmark-country.png)

> In Power BI Desktop's report-editing canvas, hold **Ctrl** while clicking a bookmark button. In Reading view or a published report, click normally. The `.pbix` is interactive; the included PDF is a static preview.

---

## RFM and churn

**RFM** means **Recency, Frequency, and Monetary value**. The notebook calculates these customer measures using a fixed snapshot date of **2011-12-10**. It includes transactions with a known customer ID and positive quantity.

| Measure | Meaning in this project |
| --- | --- |
| **Recency (R)** | Days since the customer's most recent invoice. Lower means more recent. |
| **Frequency (F)** | Number of distinct invoices. |
| **Monetary (M)** | Sum of quantity multiplied by unit price. |
| **Churn flag** | `IsChurned` is true when Recency is **greater than 90 days**. |

Each measure is scored in five quintiles. R is reverse-scored so recent purchases receive higher scores; F and M are scored low to high. The notebook assigns the first matching segment in this order:

| Segment | Rule |
| --- | --- |
| **Champions** | R ≥ 4, F ≥ 4, and M ≥ 4 |
| **Loyal** | R ≥ 3 and F ≥ 3 |
| **At Risk** | R ≤ 2 and F ≥ 3 |
| **New** | R ≥ 4 and F ≤ 2 |
| **Needs Attention** | R = 3 and F ≤ 2 |
| **Lost** | Does not match an earlier rule |

---

## Run the project

### Step 1 — Download the data

Download **Online Retail II** from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii) and extract its two annual sheets. The raw download is not included in this repository.

### Step 2 — Import and clean data with SQL Server

You need **SQL Server** and **SQL Server Management Studio (SSMS)**.

1. Open `Main file/SQLQuery1.sql` in SSMS and run it to create the `analytics` database. Select `analytics` as the active database.
2. Import the source sheets as tables named `[Year 2009 - 2010]` and `[Year 2010 - 2011]`. If you use different table names, update the SQL scripts to match.
3. Run `SQLQuery2.sql` to check source row counts.
4. Run `SQLQuery3.sql` to combine the years and convert date and price values.
5. Run `SQLQuery4.sql` to inspect nulls, non-positive quantities, and exact duplicate rows.
6. Run `SQLQuery5.sql` to create the deduplicated table `dbo.RetailCleaned`.
7. Export `dbo.RetailCleaned` as a **headerless CSV** at `Dataset/RetailCleaned.csv`, with columns in this order:

   `Invoice`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `Price`, `Customer_ID`, `Country`, `SourceSheet`

Keep the CSV headerless: the notebook reads it with `header=None` and assigns the column names itself.

### Step 3 — Calculate customer metrics with Python

From the project root, create a virtual environment and install the packages in PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
jupyter notebook
```

Open `Dataset/ikea_customer_segmentation.ipynb`. Set the notebook's working directory to `Dataset` (or adjust its input path), confirm `RetailCleaned.csv` is there, and run the cells from top to bottom. The final cell creates `EcommerceDashboardData.xlsx` in the notebook's working directory.

### Step 4 — Explore the report in Power BI

Open `Main file/PowerBI/dashboard themes and others/Power BI Dashboard.pbix` in Power BI Desktop. If its saved data-source path is unavailable on your computer, point it to the generated `EcommerceDashboardData.xlsx` and refresh.

---

## Tools and project files

| Tool | Used for | Project files |
| --- | --- | --- |
| **SQL Server / SSMS** | Importing, combining, validating, and deduplicating transaction data. | `Main file/SQLQuery1.sql`–`SQLQuery5.sql` |
| **Python / pandas / Jupyter / openpyxl** | RFM analysis, customer segmentation, churn flag, and Excel export. | `Dataset/ikea_customer_segmentation.ipynb`, `requirements.txt` |
| **Power BI Desktop** | Interactive report and PDF preview. | `Main file/PowerBI/dashboard themes and others/` |

The raw source files, `RetailCleaned.csv`, and `EcommerceDashboardData.xlsx` are excluded from Git because they are large and can be recreated using the steps above.

---

## Data source

Chen, D. (2012). *Online Retail II* [Dataset]. UCI Machine Learning Repository. [https://doi.org/10.24432/C5CG6D](https://doi.org/10.24432/C5CG6D). The dataset is licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).

---

## License and notices

The [MIT License](LICENSE) applies only to original code and documentation that the author has the right to license. It does not relicense the UCI dataset or third-party branding, images, and theme assets; those remain subject to their respective licenses or permissions. The UCI dataset's attribution and CC BY 4.0 terms are listed above.

This project analyzes third-party retail data. It contains no IKEA customer or transaction records and does not represent IKEA's business, customers, products, or performance. IKEA is not affiliated with or endorsing this project.
