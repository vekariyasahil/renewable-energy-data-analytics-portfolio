"""
Reproducible Excel data cleaning and quality profiling.
Conservative rules: no business-value imputation, no fuzzy deduplication.
"""
from pathlib import Path
import pandas as pd
import numpy as np
import json, re, sys

PROJECT_ROOT = Path(__file__).resolve().parents[2]
RAW_ROOT = PROJECT_ROOT / "01_Data_Cleaning" / "Dataset" / "Raw_Data"
CLEAN_ROOT = PROJECT_ROOT / "01_Data_Cleaning" / "Dataset" / "Cleaned_Data"
REPORT_ROOT = PROJECT_ROOT / "01_Data_Cleaning" / "Reports"

DATE_HINTS = ("date", "month_start", "due_date")
ID_EXCEPTIONS = {"date_key"}  # YYYYMMDD key is an identifier, not a timestamp

def clean_frame(df):
    original_rows, original_cols = df.shape
    x = df.copy()
    # Remove rows/columns that are completely empty; do not remove partially populated rows.
    x = x.dropna(axis=0, how="all").dropna(axis=1, how="all")
    # Normalize text whitespace without changing labels or categories otherwise.
    for col in x.select_dtypes(include=["object", "string"]).columns:
        x[col] = x[col].map(lambda v: v.strip() if isinstance(v, str) else v)
        x[col] = x[col].replace("", np.nan)
    # Parse columns that are clearly dates. Never parse Date_Key.
    parse_notes = []
    for col in x.columns:
        key = str(col).lower()
        if key in ID_EXCEPTIONS:
            continue
        if any(h in key for h in DATE_HINTS):
            before_nonnull = int(x[col].notna().sum())
            parsed = pd.to_datetime(x[col], errors="coerce")
            after_nonnull = int(parsed.notna().sum())
            x[col] = parsed
            parse_notes.append(f"{col}: {before_nonnull-after_nonnull} non-null values failed date parsing")
    before_dedup = len(x)
    x = x.drop_duplicates(keep="first")
    stats = {
        "rows_before": int(original_rows), "rows_after_blank_removal": int(len(df.dropna(how="all"))),
        "rows_after_cleaning": int(len(x)), "columns_before": int(original_cols),
        "columns_after": int(x.shape[1]), "exact_duplicate_rows_removed": int(before_dedup-len(x)),
        "fully_blank_rows_removed": int(original_rows-len(df.dropna(how="all"))),
        "date_parse_notes": "; ".join(parse_notes)
    }
    return x, stats

def main():
    CLEAN_ROOT.mkdir(parents=True, exist_ok=True)
    REPORT_ROOT.mkdir(parents=True, exist_ok=True)
    summary, quality, validations = [], [], []
    for dept_dir in sorted(p for p in RAW_ROOT.iterdir() if p.is_dir()):
        dept = dept_dir.name
        for book in sorted(dept_dir.glob("*.xlsx")):
            sheets = pd.read_excel(book, sheet_name=None)
            for sheet, df in sheets.items():
                cleaned, stats = clean_frame(df)
                out = CLEAN_ROOT / dept
                out.mkdir(parents=True, exist_ok=True)
                csv_path = out / (re.sub(r"[^A-Za-z0-9_-]+", "_", sheet) + ".csv")
                cleaned.to_csv(csv_path, index=False, encoding="utf-8-sig")
                summary.append({"department":dept,"workbook":book.name,"sheet":sheet,
                                **stats,"output_csv":str(csv_path.relative_to(PROJECT_ROOT))})
                for col in cleaned.columns:
                    quality.append({
                        "department":dept,"sheet":sheet,"column":col,
                        "dtype_after_cleaning":str(cleaned[col].dtype),
                        "row_count":len(cleaned),"missing_count":int(cleaned[col].isna().sum()),
                        "missing_pct":round(float(cleaned[col].isna().mean()*100),2),
                        "unique_non_null":int(cleaned[col].nunique(dropna=True))
                    })
                validations.append({
                    "department":dept,"sheet":sheet,
                    "row_count_nonnegative":len(cleaned)>=0,
                    "column_names_unique":cleaned.columns.is_unique,
                    "output_exists":csv_path.exists(),
                    "output_rows_match":len(pd.read_csv(csv_path))==len(cleaned)
                })
    pd.DataFrame(summary).to_csv(REPORT_ROOT/"Before_After_Summary.csv",index=False)
    pd.DataFrame(quality).to_csv(REPORT_ROOT/"Column_Quality_Profile.csv",index=False)
    pd.DataFrame(validations).to_csv(REPORT_ROOT/"Validation_Report.csv",index=False)
    print(f"Cleaning complete: {len(summary)} sheets processed.")
    print(f"Reports: {REPORT_ROOT}")

if __name__ == "__main__":
    main()
