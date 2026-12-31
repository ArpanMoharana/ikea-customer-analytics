# Customer Analytics | SQL Server, Python & Power BI

[![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/sql-server)
[![SSMS](https://img.shields.io/badge/SSMS-Database%20tools-4479A1)](https://learn.microsoft.com/sql/ssms/)
[![Python](https://img.shields.io/badge/Python-3.11-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![pandas](https://img.shields.io/badge/pandas-Data%20analysis-150458?logo=pandas&logoColor=white)](https://pandas.pydata.org/)
[![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?logo=jupyter&logoColor=white)](https://jupyter.org/)
[![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?logo=powerbi&logoColor=black)](https://powerbi.microsoft.com/desktop/)

**Implemented by Arpan Moharana**

An end-to-end customer analytics project built with **SQL Server, Python, and Power BI**. It starts with public retail transactions, cleans and prepares them for analysis, calculates customer segments and churn indicators, and presents the results in an interactive two-page report.

> **Important:** The dataset is **Online Retail II**, a public dataset about an unnamed UK-based online retailer. It is not IKEA data. The IKEA-themed report and project name are for presentation only; this project is not affiliated with or endorsed by IKEA.

## Project pipeline

```mermaid
flowchart LR
    A["UCI Online Retail II<br/>two annual data sheets"] --> B["SQL Server + SSMS<br/>import, combine, validate,<br/>deduplicate"]
    B --> C["RetailCleaned.csv"]
    C --> D["Jupyter Notebook<br/>Python + pandas<br/>RFM, segments, churn"]
    D --> E["EcommerceDashboardData.xlsx"]
    E --> F["Power BI Desktop<br/>interactive report"]
```

| Stage | What it does | Output |
| --- | --- | --- |
| **SQL Server / SSMS** | Imports the two annual sheets, combines them, safely converts dates and prices, checks data quality, and removes exact duplicate rows. | `dbo.RetailCleaned`, exported as `RetailCleaned.csv` |
| **Python / pandas / Jupyter** | Filters eligible transactions, calculates customer-level RFM measures, assigns quintile scores and segments, flags 90-day inactivity, and joins the customer metrics back to transactions. | `EcommerceDashboardData.xlsx` |
| **Power BI Desktop** | Loads the prepared Excel data and presents customer, revenue, segment, country, and churn views. | Interactive report and included PDF preview |

## Power BI report

The report has **two pages**—Business Analysis Overview and RFM Analysis. Both pages include slicers for **Month, Day, Quarter, Year, Country, Segment, and IsChurned**, plus a **Clear all slicers** control.

### Business Analysis Overview

- KPI cards for total customers, total revenue, average customer value, and churned percentage.
- A **Revenue / Customers** bookmark switch changes the segment and retention visuals between revenue and customer counts.
- In Revenue view: total revenue by segment and revenue retention split by churn status.
- In Customers view: customer count by segment and customer retention by segment.
- Monthly, quarterly, and yearly trend charts switch between revenue and customer counts with the view.

![Business Overview: Revenue view](screenshots/overview-revenue.png)

![Business Overview: Customers view](screenshots/overview-customers.png)

### RFM Analysis

- A segment performance table compares customer totals, revenue, and average R, F, and M scores.
- A **Segment / Country** bookmark switch changes the table and value comparison from segment-level results to country-level results, including a top-five country view.
- Churn percentage is trended by month, quarter, and year.
- Conditional color formatting helps compare average scores in the summary table.

![RFM Analysis: Segment view](screenshots/rfm-segment.png)

![RFM Analysis: Country view](screenshots/rfm-country.png)

In Power BI Desktop's report-editing canvas, use **Ctrl+Click** on bookmark buttons to switch views. In Reading view or a published report, use a normal click. The PDF in the project folder is a static preview; open the `.pbix` file in Power BI Desktop for the interactive report.

## RFM and churn definitions

The notebook uses **2011-12-10** as its fixed snapshot date. It calculates RFM for transactions with a known customer ID and a positive quantity:

- **Recency (R):** days since the customer's most recent invoice. A lower number means the customer purchased more recently.
- **Frequency (F):** number of distinct invoices for the customer.
- **Monetary (M):** total quantity multiplied by unit price.
- **Churn flag:** `IsChurned` is true when Recency is **greater than 90 days**.

Each measure is divided into five quintile scores. Recency is reverse-scored so recent customers receive higher scores; Frequency and Monetary are scored from low to high. The notebook applies these rules in order:

| Segment | Rule |
| --- | --- |
| **Champions** | R ≥ 4, F ≥ 4, and M ≥ 4 |
| **Loyal** | R ≥ 3 and F ≥ 3 |
| **At Risk** | R ≤ 2 and F ≥ 3 |
| **New** | R ≥ 4 and F ≤ 2 |
| **Needs Attention** | R = 3 and F ≤ 2 |
| **Lost** | Does not match an earlier rule |

## Run the project

### 1. Download the source data

Download **Online Retail II** from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii). Extract the two annual sheets. The original archive and raw data files are not included in this repository.

### 2. Import and clean with SQL Server

You need SQL Server and SQL Server Management Studio (SSMS).

1. Open `Main file/SQLQuery1.sql` in SSMS and run it to create the `analytics` database. Select `analytics` as the active database.
2. Import the two source sheets as tables named `[Year 2009 - 2010]` and `[Year 2010 - 2011]`. If your table names differ, update the SQL scripts accordingly.
3. Run `SQLQuery2.sql` to check source row counts.
4. Run `SQLQuery3.sql` to combine the years and convert date and price values.
5. Run `SQLQuery4.sql` to inspect nulls, non-positive quantities, and exact duplicate rows.
6. Run `SQLQuery5.sql` to create the deduplicated `dbo.RetailCleaned` table.
7. Export `dbo.RetailCleaned` as a **headerless CSV** named `Dataset/RetailCleaned.csv` with columns in this exact order:

   `Invoice`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `Price`, `Customer_ID`, `Country`, `SourceSheet`

The notebook reads the CSV with `header=None` and assigns those column names itself, so keep the export headerless and in the listed order.

### 3. Calculate customer metrics with Python

From the project root, create a virtual environment and install the required packages in PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
jupyter notebook
```

Open `Dataset/ikea_customer_segmentation.ipynb`. Set the notebook's working directory to `Dataset` (or adjust the input path in the notebook), make sure `RetailCleaned.csv` is there, and run the cells from top to bottom. The final cell creates `EcommerceDashboardData.xlsx` in the notebook's working directory.

### 4. Explore the Power BI report

Open `Main file/PowerBI/dashboard themes and others/Power BI Dashboard.pbix` in Power BI Desktop. If the saved data-source path is not valid on your computer, point the report to the generated `EcommerceDashboardData.xlsx` and refresh it.

## Tools and project files

- **SQL Server and SSMS:** database creation, importing, data-quality checks, combining, and deduplication (`Main file/SQLQuery1.sql`–`SQLQuery5.sql`).
- **Python, pandas, Jupyter Notebook, and openpyxl:** RFM analysis, customer segmentation, churn flag, and Excel export (`Dataset/ikea_customer_segmentation.ipynb`).
- **Power BI Desktop:** interactive report, theme, image resources, and the PDF preview (`Main file/PowerBI/dashboard themes and others/`).

Large source and generated data files are excluded from Git: the downloaded archive and raw sheets, `RetailCleaned.csv`, and `EcommerceDashboardData.xlsx`. Recreate them by following the steps above.

## Data citation

Chen, D. (2012). *Online Retail II* [Dataset]. UCI Machine Learning Repository. [https://doi.org/10.24432/C5CG6D](https://doi.org/10.24432/C5CG6D). The dataset is licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).

## License and notices

The **MIT License** in [`LICENSE`](LICENSE) applies only to original code and documentation that the author has the right to license. It does not relicense the UCI dataset or the report's third-party branding, images, and theme assets; those remain subject to their respective source licenses or permissions. The UCI dataset's attribution and CC BY 4.0 terms are described above.

This project is a portfolio analysis of third-party retail data. It does not contain IKEA customer or transaction records and does not represent IKEA's business, customers, products, or performance. IKEA is not affiliated with or endorsing this project.
