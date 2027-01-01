# RENEWABLE ENERGY – DATA ANALYTICS PORTFOLIO

An independent, end-to-end renewable energy analytics portfolio demonstrating operational, sales, financial, and executive reporting with Microsoft Power BI, Excel, and SQL.

> **Project purpose:** Educational, portfolio, and skills-demonstration use. The datasets and reported values are synthetic/demo materials and are not actual company records. This project is not affiliated with or endorsed by any real company. See [DISCLAIMER.md](DISCLAIMER.md).

## Portfolio Dashboards

### 1. Production Analytics
Production output, planned versus actual, production-line performance, shift-wise output, rejection rate, capacity utilization, quality yield, and machine downtime.

### 2. Sales Analytics
Sales volume and revenue, order performance, distributor and salesperson analysis, technology/product mix, geography performance, targets, and average selling price.

### 3. Finance Analytics
Revenue, gross profit, EBITDA, net profit, margins, P&L, cash flow, working capital, budget-versus-actual, and forecast analysis.

### 4. Executive / CEO Analytics
Executive KPIs, revenue and profitability trends, department contribution, product performance, working capital, cash flow, budget-versus-actual, and selected operational indicators. Purchase/inventory indicators are included only where relevant to the executive summary; there is no separate Purchase & Inventory dashboard package.

## Technology Stack
- Microsoft Power BI – data modeling, DAX, report pages, and interactive visuals
- Microsoft Excel – source workbooks and data review
- SQL - analytical queries and data exploration
- Python - planned for data cleaning, exploratory data analysis, and automation
- CSV - table exports and portable data files
- GitHub - source/documentation versioning and portfolio presentation

## Repository Structure

```text
renewable-energy-data-analytics-portfolio/
├── README.md
├── LICENSE
├── DISCLAIMER.md
├── PowerBI/
│   └── Renewable_Energy_Master.pbix
├── Production/
│   ├── Dataset/
│   ├── SQL/
│   ├── Data_Dictionary/
│   ├── Screenshots/
│   ├── README.md
│   ├── DISCLAIMER.md
│   └── QA_Report.json
├── Sales/
│   ├── Dataset/
│   ├── SQL/
│   ├── Data_Dictionary/
│   ├── Screenshots/
│   ├── README.md
│   ├── DISCLAIMER.md
│   └── QA_Report.json
├── Finance/
│   ├── Dataset/
│   ├── CSV_Tables/
│   ├── SQL/
│   ├── Data_Dictionary/
│   ├── Screenshots/
│   ├── README.md
│   ├── DISCLAIMER.md
│   └── QA_Report.json
└── Executive_CEO/
    ├── Dataset/
    ├── CSV_Tables/
    ├── SQL/
    ├── Data_Dictionary/
    ├── Screenshots/
    ├── README.md
    ├── DISCLAIMER.md
    └── QA_Report.json
```

## How to Explore
1. Start with the department README and QA report.
2. Review the data dictionary to understand tables and fields.
3. Inspect the supplied Excel workbook, CSV exports, and SQL materials.
4. Open `PowerBI/Renewable_Energy_Master.pbix` in Power BI Desktop to explore the report.
5. View the dashboard screenshots in each department's `Screenshots/` folder.

## Validation Notes and Limitations
- Department QA reports describe the checks performed on each supplied workbook.
- SQL files are preserved as supplied and were not executed against a live database as part of packaging. Review the QA notes before execution.
- The PBIX is included as supplied. This packaging process does not certify DAX correctness, model relationships, refresh success, slicer behavior, or visual calculations.
- Executive summary measures may be modeled separately from detailed transaction facts. Do not combine totals across different grains unless reconciled.
- Finance CSV export documents a reconstructed `Dim_Date[Date_Key]` derived from the valid date field; the original Excel workbook is preserved unchanged.

## File Size Note
The Power BI PBIX and source workbooks may exceed GitHub's ordinary per-file upload limits. Use Git LFS for large files, or publish an appropriate external download link and document it here. Do not commit files larger than GitHub's supported ordinary Git limit.

## License
This repository is marked **All Rights Reserved**. See [LICENSE](LICENSE). Third-party software, trademarks, and assets remain subject to their respective owners' terms.

## Author
**Sahil Vekariya**  
RENEWABLE ENERGY – DATA ANALYTICS PORTFOLIO
