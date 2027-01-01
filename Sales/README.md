# Sales Analytics – Renewable Energy Portfolio

## Overview
This package contains the Sales Analytics materials supplied for the **RENEWABLE ENERGY – DATA ANALYTICS PORTFOLIO**.

## Included files
- `Dataset/Sales_Analytics_Dataset.xlsx` – supplied Sales workbook with fact and dimension worksheets.
- `SQL/04_Sales_Analytics.sql` – original Sales Analytics SQL file, preserved unchanged.
- `Data_Dictionary/Sales_Data_Dictionary.csv` – worksheet and column inventory with detected data types and null counts.
- `Screenshots/Sales_Analytics_Dashboard.webp` – supplied Sales Analytics dashboard screenshot.
- `Screenshots/Data_Dictionary_Reference.webp` – supplied data dictionary reference screenshot.
- `Shared_PowerBI/Renewable_Energy.pbix` – supplied Power BI file, placed in a shared-Power-BI folder because the final portfolio is intended to contain one master PBIX.
- `QA_Report.json` – automated workbook profile and static SQL review notes.

## Workbook structure

| Worksheet | Rows | Columns |
|---|---:|---:|
| `Fact_Sales` | 10,000 | 26 |
| `Dim_Date` | 731 | 11 |
| `Dim_Geography` | 52 | 5 |
| `Dim_Distributor` | 300 | 11 |
| `Dim_Branch` | 50 | 9 |
| `Dim_Product` | 20 | 6 |
| `Dim_Salesperson` | 100 | 7 |
| `Fact_Sales_Target` | 1,200 | 10 |

## QA and validation
See `QA_Report.json` for worksheet-level null counts, duplicate full-row counts, key checks, and order-date coverage.

The SQL file was not executed against a database. Static review observations are recorded in `QA_Report.json`; the supplied SQL has not been silently corrected or rewritten.

## Important
- Dataset figures are treated as portfolio/demo data unless independently verified otherwise.
- The PBIX is included as supplied. This packaging process does not certify DAX correctness, relationships, refresh success, or visual interactivity.
- The final combined portfolio should contain only one shared Master PBIX. Do not keep duplicate department PBIX files in the final repository.
