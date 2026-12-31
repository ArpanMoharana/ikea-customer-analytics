# IKEA Customer Analytics

[![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/sql-server)
[![SSMS](https://img.shields.io/badge/SSMS-Database%20tools-4479A1)](https://learn.microsoft.com/sql/ssms/)
[![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![pandas](https://img.shields.io/badge/pandas-Data%20analysis-150458?logo=pandas&logoColor=white)](https://pandas.pydata.org/)
[![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?logo=jupyter&logoColor=white)](https://jupyter.org/)
[![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?logo=powerbi&logoColor=black)](https://powerbi.microsoft.com/desktop/)

An educational customer analytics project using **SQL Server, Python, and Power BI**. It cleans transaction data, groups customers using Recency, Frequency, and Monetary value (RFM), and presents customer and revenue trends in an interactive report.

> This educational project is not affiliated with or endorsed by IKEA.

## Project workflow

1. **SQL Server / SSMS:** import the two Online Retail II year files, combine them, check data quality, and remove exact duplicate transactions.
2. **Python / pandas:** calculate customer-level RFM measures and quintile scores, assign segments, flag customers inactive for more than 90 days, and export a Power BI-ready Excel file.
3. **Power BI Desktop:** refresh the report from the exported data and explore the Overview and RFM Analysis pages.

## Dashboard

The Power BI report contains **two analytical pages**. Open the [Power BI file](<Main file/PowerBI/dashboard themes and others/Power BI Dashboard.pbix>) in Power BI Desktop to interact with the filters and visuals. The [PDF export](<Main file/PowerBI/dashboard themes and others/Ikea Dashboard as PDF.pdf>) is a static preview.

### Business Overview

- Filter by month, quarter, year, country, segment, and churn status.
- View total customers, total revenue, churn percentage, and average customer value.
- Switch the segment comparison between revenue and customer count.
- Compare revenue by segment and churn status, and review monthly, quarterly, and yearly revenue trends.

**Screenshot placeholder:** add a capture of this report page at `screenshots/overview.png`.

### RFM Analysis

- View customer count, revenue, and average R, F, and M scores for each segment.
- Compare average customer value by segment.
- Review churn percentage by month, quarter, and year.
- Use the same month, quarter, year, country, segment, and churn filters.

**Screenshot placeholder:** add a capture of this report page at `screenshots/rfm-analysis.png`.

Screenshots are not included yet; add your own captures at the paths above when ready.

## RFM and customer segments

The notebook filters to transactions with a known customer ID and positive quantity. Its fixed snapshot date is **2011-12-10**:

- **Recency:** days since the customer's latest purchase; lower is more recent.
- **Frequency:** distinct invoices per customer.
- **Monetary:** total quantity multiplied by unit price.
- **Churn flag:** `IsChurned` is true when Recency is **greater than 90 days**.

Each R, F, and M measure is scored into five quintiles. Recency is reverse-scored so more recent customers receive higher R scores; Frequency and Monetary are scored low to high. The notebook assigns segments in this order:

| Segment | Rule |
| --- | --- |
| Champions | R ≥ 4, F ≥ 4, and M ≥ 4 |
| Loyal | R ≥ 3 and F ≥ 3 |
| At Risk | R ≤ 2 and F ≥ 3 |
| New | R ≥ 4 and F ≤ 2 |
| Needs Attention | R = 3 and F ≤ 2 |
| Lost | Does not match any earlier rule |

The UCI source data lists prices in pounds sterling. The report currently formats its revenue visuals with `$`; the project does not convert currency.

## Setup and run

### 1. Download the data

Download **Online Retail II** from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii) and extract its two year files. The raw dataset is not included in this repository.

### 2. Clean the data in SQL Server

Using SQL Server and SSMS:

1. Run `Main file/SQLQuery1.sql` to create the `analytics` database, then select that database.
2. Import the two year files as tables named `[Year 2009 - 2010]` and `[Year 2010 - 2011]`. If your imported table names differ, update the SQL scripts to match.
3. Run `SQLQuery2.sql` to check row counts, then `SQLQuery3.sql` to combine the years and safely convert dates and prices.
4. Run `SQLQuery4.sql` to inspect data quality and exact duplicates. Run `SQLQuery5.sql` to create `dbo.RetailCleaned`.
5. Export `dbo.RetailCleaned` as a **CSV without a header row** to `Dataset/RetailCleaned.csv`, with columns in this order: `Invoice`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `Price`, `Customer_ID`, `Country`, `SourceSheet`.

### 3. Run the Python notebook

From the project root, create a virtual environment and install the project dependencies in PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
jupyter notebook
```

Open `Dataset/ikea_customer_segmentation.ipynb`. Set the notebook's working directory to `Dataset` (or adjust its input path), then run the cells. The notebook reads the headerless `RetailCleaned.csv` and creates `EcommerceDashboardData.xlsx` in its working directory.

### 4. Refresh Power BI

Open `Main file/PowerBI/dashboard themes and others/Power BI Dashboard.pbix` in Power BI Desktop. If needed, update its data source to the generated `EcommerceDashboardData.xlsx`, then refresh.

## Tools

- SQL Server and SQL Server Management Studio (SSMS)
- Python, pandas, Jupyter Notebook, and openpyxl
- Power BI Desktop

## Data source

Chen, D. (2012). *Online Retail II* [Dataset]. UCI Machine Learning Repository. [https://doi.org/10.24432/C5CG6D](https://doi.org/10.24432/C5CG6D). The dataset is licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).

## Repository files

- `Main file/SQLQuery1.sql`–`SQLQuery5.sql` — database creation, checks, combination, and cleaning.
- `Dataset/ikea_customer_segmentation.ipynb` — RFM scoring, segmentation, churn flag, and Excel export.
- `Main file/PowerBI/dashboard themes and others/` — Power BI report, PDF preview, theme, and image resources.
- `requirements.txt` — Python packages used by the notebook.

Raw source files, `RetailCleaned.csv`, and the generated Excel export are excluded because they are large and can be recreated by following the steps above.
