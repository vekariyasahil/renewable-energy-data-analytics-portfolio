# Python Development – Renewable Energy Data Analytics Portfolio

This folder contains six practical Python workstreams built around the portfolio's supplied Production, Sales, Finance and Executive_CEO Excel workbooks.

## Workstreams
1. `01_Data_Cleaning` – reproducible cleaning, profiling, quality checks and CSV exports.
2. `02_EDA` – descriptive statistics, distributions, trends and exploratory findings.
3. `03_Financial_Analysis` – finance KPIs calculated from the supplied Finance workbook with explicit definitions and caveats.
4. `04_Sales_Analysis` – revenue, profitability, collections and target analysis from the supplied Sales workbook.
5. `05_Data_Visualization` – charts generated from actual workbook data and analysis outputs.
6. `06_Automation` – repeatable pipeline runner, logging and output refresh.

## Run
From this `Python` directory:
```bash
python -m pip install -r requirements.txt
python 06_Automation/run_pipeline.py
```
Or run each workstream's script directly. Paths are resolved relative to this project, not the current terminal directory.

## Data integrity
- The original workbooks in each `01_Data_Cleaning/Dataset/Raw_Data/` folder are source copies. They are not overwritten.
- Cleaning only removes fully blank rows and exact duplicate rows, trims surrounding whitespace in text fields, and parses clearly named date columns. It does not impute missing business values.
- `Date_Key` is preserved as an identifier; it is not treated as a date. Reports document missing values and type/parse issues.
- KPI formulas are documented in each analysis folder. Where the source workbook does not provide a suitable denominator or matching grain, the KPI is omitted or marked as not calculated.
- The Executive_CEO summary and detailed transaction facts can have different grains. Do not add them together.
- SQL and Power BI files are not executed or certified by this Python package.

## Folder structure
Each workstream has its own `README.md`, `Scripts/`, `Notebooks/` where applicable, and `Reports/` or `Outputs/`.
