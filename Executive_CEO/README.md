# Executive / CEO Analytics – Renewable Energy Portfolio

## Overview
An independent Executive / CEO Analytics portfolio package for a synthetic renewable-energy business. It consolidates strategic financial, sales, production, working-capital and forecast indicators for management-level reporting.

## Included files
- `Dataset/Executive_Analytics_Dataset.xlsx` – original supplied workbook, preserved unchanged.
- `CSV_Tables/` – 11 selected Executive model fact and dimension exports.
- `SQL/06_Executive_Analytics.sql` – original Executive SQL file, preserved unchanged.
- `Data_Dictionary/Executive_Data_Dictionary.csv` – field-level inventory and detected types.
- `Screenshots/Executive_CEO_Dashboard.webp` – supplied CEO dashboard reference.
- `Screenshots/Data_Dictionary_Reference.webp` – supplied Data Dictionary reference screenshot.
- `Shared_PowerBI/Renewable_Energy.pbix` – supplied Power BI file, included as supplied.
- `QA_Report.json` – row profiles, key checks, relationship metadata and SQL review notes.

## Model summary
- Executive fact tables: `Fact_Executive_Summary`, `Fact_Executive_Scenarios`.
- Supporting management allocation fact: `Fact_Department_Performance`.
- Supporting dimensions: executive date, product, geography, plant, branch, customer type, scenario and department.
- Executive summary grain: Month × Product × Geography × Plant × Branch × Customer Type.
- Actual period: 2024–2025; planning / forecast period: 2026.
- Currency: INR; dashboard presentation may use Crores (Cr).

## Important modelling notes
- `Fact_Department_Performance` represents management allocation and should not be interpreted as statutory segment profit.
- Do not combine totals from `Fact_Executive_Summary` with detailed transaction facts in the same KPI; this can double count.
- Purchase and inventory metrics are included as CEO-level summary indicators only. This package does not create a separate Purchase & Inventory dashboard.

## SQL and Power BI validation
The original SQL is preserved and was not executed. Confirm the `pahal_executive` schema and table names before running it. The PBIX is included as supplied; packaging does not certify DAX, relationships, refresh, slicer behavior or visual calculations.
