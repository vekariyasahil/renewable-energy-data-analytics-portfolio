
"""
RENEWABLE ENERGY DATA ANALYTICS PORTFOLIO
Project: 01 - Data Cleaning & Quality Validation

Purpose:
- Read original Production, Sales, Finance and Executive_CEO Excel files.
- Clean blank rows and columns.
- Trim unnecessary text whitespace.
- Parse valid date columns.
- Preserve Date_Key as an identifier.
- Remove exact duplicate rows only.
- Never invent or impute business values.
- Export cleaned CSV files and quality reports.

Original Excel files are never modified.
"""

from pathlib import Path
import re
import sys
import pandas as pd
import numpy as np


# ============================================================
# 1. PROJECT DIRECTORY CONFIGURATION
# ============================================================

# Current file:
# Python/01_Data_Cleaning/Scripts/data_cleaning.py

PROJECT_ROOT = Path(__file__).resolve().parents[1]

RAW_ROOT = PROJECT_ROOT / "Dataset" / "Raw_Data"

CLEAN_ROOT = PROJECT_ROOT / "Dataset" / "Cleaned_Data"

REPORT_ROOT = PROJECT_ROOT / "Reports"


# ============================================================
# 2. CLEANING CONFIGURATION
# ============================================================

SUPPORTED_EXTENSIONS = {".xlsx", ".xlsm"}

DATE_HINTS = (
    "date",
    "month_start",
    "due_date",
)

ID_EXCEPTIONS = {
    "date_key",
}


# ============================================================
# 3. HELPER FUNCTIONS
# ============================================================

def safe_filename(name):
    """Create a safe filename from an Excel worksheet name."""

    filename = re.sub(
        r"[^A-Za-z0-9_-]+",
        "_",
        str(name)
    )

    return filename.strip("_") or "Unnamed_Sheet"


def is_date_column(column_name):
    """Identify date columns while preserving Date_Key."""

    column_key = str(column_name).strip().lower()

    if column_key in ID_EXCEPTIONS:
        return False

    return any(
        hint in column_key
        for hint in DATE_HINTS
    )


def clean_frame(df):
    """Clean one worksheet and generate quality statistics."""

    original_rows = len(df)

    original_columns = len(df.columns)

    cleaned_df = df.copy()

    # --------------------------------------------------------
    # STEP 1: Remove fully blank rows and columns
    # --------------------------------------------------------

    blank_rows_removed = int(
        cleaned_df.isna().all(axis=1).sum()
    )

    blank_columns_removed = int(
        cleaned_df.isna().all(axis=0).sum()
    )

    cleaned_df = cleaned_df.dropna(
        axis=0,
        how="all"
    )

    cleaned_df = cleaned_df.dropna(
        axis=1,
        how="all"
    )

    # --------------------------------------------------------
    # STEP 2: Trim text whitespace
    # --------------------------------------------------------

    text_columns = cleaned_df.select_dtypes(
        include=["object", "string"]
    ).columns

    whitespace_values_cleaned = 0

    for column in text_columns:

        original_values = cleaned_df[column].copy()

        cleaned_values = original_values.map(
            lambda value:
                value.strip()
                if isinstance(value, str)
                else value
        )

        whitespace_values_cleaned += int(
            (
                original_values.notna()
                & original_values.ne(cleaned_values)
            ).sum()
        )

        cleaned_values = cleaned_values.replace(
            r"^\s*$",
            np.nan,
            regex=True
        )

        cleaned_df[column] = cleaned_values

    # --------------------------------------------------------
    # STEP 3: Parse date columns
    # --------------------------------------------------------

    date_parse_records = []

    for column in cleaned_df.columns:

        if not is_date_column(column):
            continue

        before_count = int(
            cleaned_df[column].notna().sum()
        )

        parsed_values = pd.to_datetime(
            cleaned_df[column],
            errors="coerce"
        )

        after_count = int(
            parsed_values.notna().sum()
        )

        failed_count = before_count - after_count

        cleaned_df[column] = parsed_values

        date_parse_records.append({
            "column": str(column),
            "non_null_before": before_count,
            "non_null_after": after_count,
            "failed_date_parses": failed_count
        })

    # --------------------------------------------------------
    # STEP 4: Remove exact duplicate rows
    # --------------------------------------------------------

    rows_before_deduplication = len(cleaned_df)

    cleaned_df = cleaned_df.drop_duplicates(
        keep="first"
    )

    duplicate_rows_removed = (
        rows_before_deduplication - len(cleaned_df)
    )

    # --------------------------------------------------------
    # STEP 5: Cleaning summary
    # --------------------------------------------------------

    cleaning_stats = {

        "rows_before": original_rows,

        "rows_after_blank_removal": (
            original_rows - blank_rows_removed
        ),

        "rows_after_cleaning": len(cleaned_df),

        "columns_before": original_columns,

        "columns_after": len(cleaned_df.columns),

        "blank_rows_removed": blank_rows_removed,

        "blank_columns_removed": blank_columns_removed,

        "whitespace_values_cleaned": (
            whitespace_values_cleaned
        ),

        "exact_duplicate_rows_removed": (
            duplicate_rows_removed
        ),

        "date_parse_details": str(
            date_parse_records
        )
    }

    # --------------------------------------------------------
    # STEP 6: Column quality profile
    # --------------------------------------------------------

    quality_records = []

    for column in cleaned_df.columns:

        missing_count = int(
            cleaned_df[column].isna().sum()
        )

        total_rows = len(cleaned_df)

        missing_percentage = (
            round(
                missing_count / total_rows * 100,
                2
            )
            if total_rows > 0
            else 0
        )

        quality_records.append({

            "column": str(column),

            "data_type": str(
                cleaned_df[column].dtype
            ),

            "total_rows": total_rows,

            "missing_count": missing_count,

            "missing_percentage": missing_percentage,

            "unique_values": int(
                cleaned_df[column].nunique(
                    dropna=True
                )
            )
        })

    # --------------------------------------------------------
    # STEP 7: Validation checks
    # --------------------------------------------------------

    validation = {

        "row_count_nonnegative": (
            len(cleaned_df) >= 0
        ),

        "unique_column_names": (
            cleaned_df.columns.is_unique
        ),

        "no_fully_blank_rows": (
            not cleaned_df.isna().all(axis=1).any()
        ),

        "no_fully_blank_columns": (
            not cleaned_df.isna().all(axis=0).any()
        ),

        "no_exact_duplicate_rows": (
            not cleaned_df.duplicated().any()
        ),

        "date_key_preserved": (
            "Date_Key" not in cleaned_df.columns
            or str(cleaned_df["Date_Key"].dtype)
            != "datetime64[ns]"
        )
    }

    return (
        cleaned_df,
        cleaning_stats,
        quality_records,
        validation
    )


# ============================================================
# 4. PROCESS EXCEL WORKBOOKS
# ============================================================

def main():

    print("\n" + "=" * 65)

    print("RENEWABLE ENERGY DATA CLEANING")

    print("=" * 65)

    # --------------------------------------------------------
    # STEP 1: Check Raw_Data folder
    # --------------------------------------------------------

    if not RAW_ROOT.exists():

        print("\nERROR: Raw_Data folder does not exist.")

        print(f"Expected path: {RAW_ROOT}")

        sys.exit(1)

    # --------------------------------------------------------
    # STEP 2: Create output directories
    # --------------------------------------------------------

    CLEAN_ROOT.mkdir(
        parents=True,
        exist_ok=True
    )

    REPORT_ROOT.mkdir(
        parents=True,
        exist_ok=True
    )

    summary_records = []

    quality_records = []

    validation_records = []

    processed_sheets = 0

    failed_sheets = 0

    # --------------------------------------------------------
    # STEP 3: Find department folders
    # --------------------------------------------------------

    department_folders = sorted(
        folder
        for folder in RAW_ROOT.iterdir()
        if folder.is_dir()
    )

    if not department_folders:

        print("\nERROR: No department folders found.")

        print(
            "Expected folders: Production, Sales, "
            "Finance and Executive_CEO."
        )

        sys.exit(1)

    # --------------------------------------------------------
    # STEP 4: Process department workbooks
    # --------------------------------------------------------

    for department_folder in department_folders:

        department = department_folder.name

        print(
            f"\nDepartment: {department}"
        )

        workbook_files = sorted(
            file
            for file in department_folder.iterdir()
            if (
                file.is_file()
                and file.suffix.lower()
                in SUPPORTED_EXTENSIONS
                and not file.name.startswith("~$")
            )
        )

        if not workbook_files:

            print(
                f"WARNING: No Excel workbook found "
                f"inside {department}."
            )

            continue

        for workbook in workbook_files:

            print(
                f"\nWorkbook: {workbook.name}"
            )

            try:

                workbook_sheets = pd.read_excel(
                    workbook,
                    sheet_name=None
                )

            except Exception as error:

                failed_sheets += 1

                validation_records.append({

                    "department": department,

                    "workbook": workbook.name,

                    "worksheet": "WORKBOOK_READ_ERROR",

                    "status": "FAILED",

                    "error": str(error)

                })

                print(
                    f"ERROR reading workbook: {error}"
                )

                continue

            for sheet_name, dataframe in workbook_sheets.items():

                print(
                    f"  Worksheet: {sheet_name}"
                )

                try:

                    (
                        cleaned_df,
                        stats,
                        column_quality,
                        validation
                    ) = clean_frame(dataframe)

                    # ----------------------------------------
                    # Save cleaned CSV
                    # ----------------------------------------

                    output_folder = (
                        CLEAN_ROOT / department
                    )

                    output_folder.mkdir(
                        parents=True,
                        exist_ok=True
                    )

                    output_filename = (
                        safe_filename(sheet_name)
                        + ".csv"
                    )

                    output_path = (
                        output_folder / output_filename
                    )

                    cleaned_df.to_csv(
                        output_path,
                        index=False,
                        encoding="utf-8-sig"
                    )

                    # ----------------------------------------
                    # Store before/after summary
                    # ----------------------------------------

                    summary_records.append({

                        "department": department,

                        "workbook": workbook.name,

                        "worksheet": sheet_name,

                        **stats,

                        "output_file": str(
                            output_path.relative_to(
                                PROJECT_ROOT
                            )
                        )
                    })

                    # ----------------------------------------
                    # Store column quality records
                    # ----------------------------------------

                    for quality in column_quality:

                        quality_records.append({

                            "department": department,

                            "workbook": workbook.name,

                            "worksheet": sheet_name,

                            **quality
                        })

                    # ----------------------------------------
                    # Verify exported CSV
                    # ----------------------------------------

                    exported_df = pd.read_csv(
                        output_path
                    )

                    validation["output_exists"] = (
                        output_path.exists()
                    )

                    validation["output_row_count_matches"] = (
                        len(exported_df) == len(cleaned_df)
                    )

                    validation["output_column_count_matches"] = (
                        len(exported_df.columns)
                        == len(cleaned_df.columns)
                    )

                    validation_passed = all(
                        validation.values()
                    )

                    validation_records.append({

                        "department": department,

                        "workbook": workbook.name,

                        "worksheet": sheet_name,

                        **validation,

                        "status": (
                            "PASSED"
                            if validation_passed
                            else "FAILED"
                        )
                    })

                    if validation_passed:

                        processed_sheets += 1

                    else:

                        failed_sheets += 1

                    print(
                        f"  Status: "
                        f"{'PASSED' if validation_passed else 'FAILED'}"
                    )

                except Exception as error:

                    failed_sheets += 1

                    validation_records.append({

                        "department": department,

                        "workbook": workbook.name,

                        "worksheet": sheet_name,

                        "status": "FAILED",

                        "error": str(error)
                    })

                    print(
                        f"  ERROR: {error}"
                    )

    # ========================================================
    # 5. EXPORT REPORTS
    # ========================================================

    summary_df = pd.DataFrame(
        summary_records
    )

    quality_df = pd.DataFrame(
        quality_records
    )

    validation_df = pd.DataFrame(
        validation_records
    )

    summary_df.to_csv(
        REPORT_ROOT / "Before_After_Summary.csv",
        index=False,
        encoding="utf-8-sig"
    )

    quality_df.to_csv(
        REPORT_ROOT / "Column_Quality_Profile.csv",
        index=False,
        encoding="utf-8-sig"
    )

    validation_df.to_csv(
        REPORT_ROOT / "Validation_Report.csv",
        index=False,
        encoding="utf-8-sig"
    )

    # ========================================================
    # 6. FINAL EXECUTION SUMMARY
    # ========================================================

    print("\n" + "=" * 65)

    print("FINAL EXECUTION SUMMARY")

    print("=" * 65)

    print(
        f"Successfully processed worksheets: "
        f"{processed_sheets}"
    )

    print(
        f"Failed worksheets: {failed_sheets}"
    )

    print(
        f"Total worksheet attempts: "
        f"{processed_sheets + failed_sheets}"
    )

    print(
        f"\nReports saved at:\n{REPORT_ROOT}"
    )

    print("\nGenerated reports:")

    print("1. Before_After_Summary.csv")

    print("2. Column_Quality_Profile.csv")

    print("3. Validation_Report.csv")

    print("=" * 65)

    if failed_sheets > 0:

        print(
            "\nWARNING: Review Validation_Report.csv "
            "for failed worksheets."
        )

        sys.exit(1)

    print(
        "\nSUCCESS: Data cleaning process completed."
    )


# ============================================================
# 7. RUN SCRIPT
# ============================================================

if __name__ == "__main__":

    main()
