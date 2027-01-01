# Production Analytics – Renewable Energy Portfolio

## Overview
This package contains the Production Analytics materials supplied for the **RENEWABLE ENERGY – DATA ANALYTICS PORTFOLIO**.

## Included files
- `Dataset/Production_Analytics_Dataset.xlsx` – source workbook with production fact, target, and dimension worksheets.
- `SQL/03_Production_Analytics.sql` – supplied Production Analytics SQL file (preserved as received).
- `Data_Dictionary/Production_Data_Dictionary.csv` – worksheet/column-level inventory with detected data types and null counts.
- `Screenshots/Production_Analytics_Dashboard.webp` – supplied Production Analytics dashboard screenshot.
- `Screenshots/Data_Dictionary_Reference.webp` – supplied data dictionary reference screenshot.
- `Shared_PowerBI/Renewable_Energy.pbix` – supplied Power BI file. It is placed in a shared-Power-BI subfolder because the portfolio is intended to use one master PBIX across departments.
- `QA_Report.json` – automated workbook profiling and static SQL review notes.

## Workbook structure
| Worksheet | Rows | Columns |
| `Fact_Production` | 10,000 | ['Production_Record_ID', 'Batch_ID', 'Production_Date', 'Production_Line_ID', 'Product_ID', 'Shift_ID', 'Machine_ID', 'Operator_ID', 'Planned_Production_MW', 'Actual_Production_MW', 'Good_Production_MW', 'Rejected_Production_MW', 'Machine_Downtime_Hours', 'Production_Cost_INR', 'Cost_per_Watt_INR', 'Batch_Status'] |
| `Dim_Date` | 731 | ['Date', 'Date_Key', 'Day', 'Day_Name', 'Week_Number', 'Month_Number', 'Month_Name', 'Month_Start', 'Quarter', 'Calendar_Year', 'Financial_Year'] |
| `Dim_Product` | 20 | ['Product_ID', 'Product_Name', 'Module_Wattage_W', 'Technology', 'Module_Type'] |
| `Dim_ProductionLine` | 5 | ['Production_Line_ID', 'Production_Line', 'Line_Type', 'Rated_Capacity_MW', 'Plant_Location'] |
| `Dim_Shift` | 3 | ['Shift_ID', 'Shift_Name', 'Shift_Timing', 'Shift_Duration_Hours'] |
| `Dim_Machine` | 15 | ['Machine_ID', 'Machine_Name', 'Machine_Type', 'Production_Line_ID', 'Machine_Status'] |
| `Dim_Operator` | 50 | ['Operator_ID', 'Operator_Name', 'Production_Line_ID', 'Primary_Shift', 'Supervisor', 'Employment_Status'] |
| `Fact_Production_Target` | 2,400 | ['Target_ID', 'Month_Start', 'Production_Line_ID', 'Product_ID', 'Planned_Production_MW'] |

## QA summary
The supplied workbook was profiled programmatically. See `QA_Report.json` for worksheet-level null counts, duplicate full-row counts, key checks, and date coverage.

The supplied SQL was not executed against a database. Static review identified items that should be verified before execution; these are documented in `QA_Report.json`. The original SQL file has not been modified.

## Important
- Dataset figures are treated as portfolio/demo data unless independently verified otherwise.
- The PBIX file is included as supplied; this package does not certify DAX correctness, relationship behavior, refresh success, or visual interactivity.
- This is a department package. The shared PBIX should appear only once in the final combined portfolio repository.
