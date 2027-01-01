# Finance Analytics – Renewable Energy Portfolio

## Overview
Finance Analytics package for the independent **RENEWABLE ENERGY – DATA ANALYTICS PORTFOLIO**.

## Included
- `Dataset/Finance_Analytics_Dataset.xlsx` – original supplied integrated Finance workbook, preserved unchanged.
- `CSV_Tables/` – 21 fact and dimension table exports for database/GitHub workflows.
- `SQL/05_Finance_Analytics.sql` – original Finance SQL file, preserved unchanged.
- `Data_Dictionary/Finance_Data_Dictionary.csv` – table/column inventory with detected types and null counts.
- `Screenshots/Finance_Analytics_Dashboard.webp` – supplied Finance dashboard reference.
- `Screenshots/Data_Dictionary_Reference.webp` – supplied Data Dictionary reference screenshot.
- `Shared_PowerBI/Renewable_Energy.pbix` – supplied Power BI file, placed in the shared PBIX folder.
- `QA_Report.json` – dataset profile, dimension-key checks, relationship metadata, and SQL review notes.

## Model summary
- Fact tables: 12
- Dimension tables: 9
- Total rows across Fact tables: 50,000
- Reporting period described in the workbook: 2024–2025 actuals and 2026 budget/forecast planning.
- Currency: INR.

## Data quality note – Dim_Date[Date_Key]
The original workbook has a formatting/storage issue: `Date_Key` values are YYYYMMDD integers but cells are formatted as dates. Spreadsheet readers therefore interpret them as errors/nulls. The original workbook has not been modified. The derived `CSV_Tables/Dim_Date.csv` reconstructs `Date_Key` as YYYYMMDD from the valid `Date` column. This repair is documented in `QA_Report.json`.

## SQL review
The SQL file is preserved unchanged and was not executed. Static review flagged a Working Capital CROSS JOIN that can multiply totals, `SELECT DISTINCT *` not guaranteeing unique invoice IDs, and repeated query numbering. Review `QA_Report.json` before execution.

## Power BI
PBIX included as supplied. Packaging does not certify DAX, model relationships, refresh, slicer behavior, or visual calculations. The final portfolio is designed to contain one shared master PBIX rather than duplicate department PBIX files.
