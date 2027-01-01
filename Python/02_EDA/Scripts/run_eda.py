import sys
from pathlib import Path
PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / 'common'))
from pathlib import Path
import pandas as pd
from portfolio_utils import load_sheets, output_dir

DEPARTMENTS=["Production","Sales","Finance","Executive_CEO"]
def main():
    out=output_dir("02_EDA","Reports")
    profiles=[]; numeric=[]; trends=[]
    for dept in DEPARTMENTS:
        _, sheets=load_sheets(dept)
        for name,df in sheets.items():
            profiles.append({"department":dept,"sheet":name,"rows":len(df),"columns":len(df.columns),
                             "duplicate_rows":int(df.duplicated().sum()),"missing_cells":int(df.isna().sum().sum())})
            nums=df.select_dtypes(include="number")
            if not nums.empty:
                desc=nums.describe().T.reset_index().rename(columns={"index":"column"})
                desc.insert(0,"sheet",name); desc.insert(0,"department",dept); numeric.append(desc)
            date_cols=[c for c in df.columns if "date" in str(c).lower() and "key" not in str(c).lower()]
            if date_cols and not nums.empty:
                d=pd.to_datetime(df[date_cols[0]],errors="coerce")
                measure=nums.columns[0]
                temp=pd.DataFrame({"month":d.dt.to_period("M").astype(str),"value":pd.to_numeric(df[measure],errors="coerce")})
                agg=temp.dropna().groupby("month",as_index=False)["value"].sum()
                if len(agg):
                    agg.insert(0,"measure",measure); agg.insert(0,"sheet",name); agg.insert(0,"department",dept); trends.append(agg)
    pd.DataFrame(profiles).to_csv(out/"Sheet_Profile.csv",index=False)
    if numeric: pd.concat(numeric,ignore_index=True).to_csv(out/"Numeric_Summary.csv",index=False)
    if trends: pd.concat(trends,ignore_index=True).to_csv(out/"Monthly_Trend_Exploration.csv",index=False)
    print("EDA reports written to",out)
if __name__=="__main__": main()
