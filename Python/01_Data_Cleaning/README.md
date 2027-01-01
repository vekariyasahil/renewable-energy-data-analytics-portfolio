# 01 – Data Cleaning & Quality Validation

## Scope
Processes all worksheets in the four supplied source workbooks: Production, Sales, Finance and Executive_CEO.

## Cleaning policy
- Drops completely blank rows and columns.
- Trims leading/trailing whitespace in text cells.
- Converts empty text strings to missing values.
- Parses clearly named date columns (`*_Date`, `Month_Start`, `Due_Date`, etc.).
- Preserves `Date_Key` as an identifier.
- Removes exact duplicate rows only.
- Does not fill missing financial, sales or production values.

## Run
From the `Python` directory:
```bash
python 01_Data_Cleaning/Scripts/data_cleaning.py
```
Outputs are written to `Dataset/Cleaned_Data/<Department>/` and `Reports/`.
