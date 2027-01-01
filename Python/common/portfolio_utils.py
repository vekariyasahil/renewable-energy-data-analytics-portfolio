from pathlib import Path
import pandas as pd
import re

PROJECT_ROOT = Path(__file__).resolve().parents[1]

def find_workbook(department):
    folder = PROJECT_ROOT / "01_Data_Cleaning" / "Dataset" / "Raw_Data" / department
    files = list(folder.glob("*.xlsx"))
    if not files:
        raise FileNotFoundError(f"No Excel workbook found in {folder}")
    return files[0]

def load_sheets(department):
    path = find_workbook(department)
    return path, pd.read_excel(path, sheet_name=None)

def safe_name(value):
    return re.sub(r"[^A-Za-z0-9_-]+", "_", str(value)).strip("_")

def output_dir(*parts):
    p = PROJECT_ROOT.joinpath(*parts)
    p.mkdir(parents=True, exist_ok=True)
    return p
