# IKEA Customer Analytics

An educational, end-to-end analytics project that takes the UCI Online Retail II transactions through SQL Server cleaning, Python RFM segmentation, and a Power BI report. It is intended as a learning and portfolio project—not as a report about the real IKEA business.

> **Attribution and disclaimer:** This project was created with reference to [the-mansi-goel/IKEA](https://github.com/the-mansi-goel/IKEA) and its [YouTube walkthrough](https://youtu.be/LQa0SiuZfhA). The files and report here are this project's adaptation. IKEA is not affiliated with, and does not endorse, this project.

## At a glance

| Stage | What happens | Main artifact |
| --- | --- | --- |
| SQL Server | Import both years, combine transactions, check data quality, and remove exact duplicate rows | `Main file/SQLQuery1.sql`–`SQLQuery5.sql` |
| Python | Calculate customer-level RFM values, quintile scores, segments, and a 90-day inactivity flag | `Dataset/ikea_customer_segmentation.ipynb` |
| Power BI | Explore customer and revenue trends across two report pages | [Power BI report](<Main file/PowerBI/dashboard themes and others/Power BI Dashboard.pbix>) |

The exported PDF currently reports **5,881 customers**, **$17.4M** in revenue, **50.86%** churn, and **2,954** average customer value. These are the values shown in the included report export, not current IKEA business figures.

## What you will explore

### Business Overview

- Filter by month, quarter, year, country, customer segment, and churn status.
- Compare total customers, total revenue, churn percentage, and average customer value.
- Switch the segment comparison between revenue and customers.
- Compare revenue by segment and see the revenue split between churned and non-churned customers by segment.
- Follow revenue trends at monthly, quarterly, and yearly levels.

### RFM Analysis

- Use the same time, country, segment, and churn filters as the Overview page.
- Compare each segment's customer count, revenue, and average Recency, Frequency, and Monetary scores in a summary table.
- Compare average customer value across segments.
- Follow churn percentage by month, quarter, and year.

The Power BI report has **two analytical pages: Business Overview and RFM Analysis**. The bundled PDF is a static preview; open the `.pbix` in Power BI Desktop to interact with the report.

### Screenshots

Dashboard screenshots are not included yet. Add your own captures at these paths when ready:

| Report page | Add screenshot as |
| --- | --- |
| Business Overview | `screenshots/overview.png` |
| RFM Analysis | `screenshots/rfm-analysis.png` |

Until then, use the [PDF preview](<Main file/PowerBI/dashboard themes and others/Ikea Dashboard as PDF.pdf>) or open the Power BI file. The existing welcome-page artwork below is included as a report asset; it is **not** a dashboard screenshot.

![Welcome-page artwork included with the Power BI project](<Main file/PowerBI/dashboard themes and others/Images/IKEA Home Page.png>)

## How the analysis works

The notebook keeps transactions with a known customer ID and positive quantity, then calculates these customer-level values using **2011-12-10** as its fixed snapshot date:

- **Recency:** days since the customer's most recent invoice; a smaller value is more recent.
- **Frequency:** number of distinct invoices.
- **Monetary:** sum of quantity multiplied by unit price.
- **Churn flag:** `IsChurned` is true when Recency is **greater than 90 days**.

Each R, F, and M value is divided into five quintile scores. Recency is reverse-scored (a recent purchase receives a higher score); Frequency and Monetary are scored from low to high. The notebook applies these segment rules in order:

| Segment | Rule |
| --- | --- |
| Champions | R ≥ 4, F ≥ 4, and M ≥ 4 |
| Loyal | R ≥ 3 and F ≥ 3 |
| At Risk | R ≤ 2 and F ≥ 3 |
| New | R ≥ 4 and F ≤ 2 |
| Needs Attention | R = 3 and F ≤ 2 |
| Lost | Any customer not matched by the earlier rules |

The source dataset records prices in pounds sterling, and this project does not convert currency. The current PDF visuals display a `$` symbol; treat it as the report's formatting, not evidence of a currency conversion.

## Get started

### 1. Download the source dataset

Download **Online Retail II** from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii). The dataset contains transactions from December 2009 through December 2011 and is licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

This repository does not include the downloaded archive or raw CSVs. Keep those files locally; they are large and are intentionally excluded from Git.

### 2. Prepare the data in SQL Server

Use SQL Server and SQL Server Management Studio (SSMS):

1. Run `Main file/SQLQuery1.sql` to create the `analytics` database, then select `analytics` as the active database in SSMS.
2. Import the dataset's two year sheets as tables named exactly `[Year 2009 - 2010]` and `[Year 2010 - 2011]`. If your import process uses different table names, update the SQL scripts to match.
3. Run `SQLQuery2.sql` to check the source row counts, then `SQLQuery3.sql` to combine the years and convert date and price values.
4. Run `SQLQuery4.sql` to inspect nulls, non-positive quantities, and exact duplicates. Then run `SQLQuery5.sql` to create the deduplicated `dbo.RetailCleaned` table.
5. Export `dbo.RetailCleaned` as a **CSV without a header row**, with columns in this order: `Invoice`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `Price`, `Customer_ID`, `Country`, `SourceSheet`. Save it as `Dataset/RetailCleaned.csv`.

The notebook reads the CSV with `header=None` and assigns those nine column names itself, so a header row will be treated as data.

### 3. Run the Python notebook

From the project root, create and activate a virtual environment in PowerShell, then install the dependencies:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
jupyter notebook
```

Open `Dataset/ikea_customer_segmentation.ipynb`. Set the notebook's working directory to `Dataset` (or update the input path in the notebook), ensure `RetailCleaned.csv` is there, and run the cells. The final cell creates `EcommerceDashboardData.xlsx` in the notebook's working directory.

### 4. Refresh the Power BI report

Open [the `.pbix` file](<Main file/PowerBI/dashboard themes and others/Power BI Dashboard.pbix>) in Power BI Desktop. If its saved data-source path does not match your machine, point it to the generated `EcommerceDashboardData.xlsx`, then refresh the report.

The theme and image resources used by the report are kept beside the `.pbix` in `Main file/PowerBI/dashboard themes and others/`. A static export is also available as [Ikea Dashboard as PDF.pdf](<Main file/PowerBI/dashboard themes and others/Ikea Dashboard as PDF.pdf>).

## Repository contents

```text
.
├── Dataset/
│   └── ikea_customer_segmentation.ipynb
├── Main file/
│   ├── SQLQuery1.sql ... SQLQuery5.sql
│   └── PowerBI/
│       └── dashboard themes and others/
│           ├── Power BI Dashboard.pbix
│           ├── Ikea Dashboard as PDF.pdf
│           ├── IKEA Project Theme.json
│           └── Images/
└── requirements.txt
```

Raw source data, `RetailCleaned.csv`, and the generated `EcommerceDashboardData.xlsx` are not committed. Run the workflow above to recreate them locally.

## Data citation and reuse

Chen, D. (2012). *Online Retail II* [Dataset]. UCI Machine Learning Repository. [https://doi.org/10.24432/C5CG6D](https://doi.org/10.24432/C5CG6D). Dataset license: [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/).

No repository-level `LICENSE` is included. The dataset's CC BY 4.0 license does not automatically license this project's code or tutorial-derived visual assets; check their applicable permissions before reusing them.
