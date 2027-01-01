import sys
from pathlib import Path
PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / 'common'))
from pathlib import Path
import pandas as pd
from portfolio_utils import load_sheets, output_dir

def total(df,col):
    return pd.to_numeric(df[col],errors="coerce").sum() if col in df.columns else None
def main():
    _,s=load_sheets("Finance"); out=output_dir("03_Financial_Analysis","Reports")
    rows=[]
    specs=[
      ("Fact_Sales","Net_Revenue_INR","Net Revenue"),
      ("Fact_Receivables","Outstanding_INR","Receivables Outstanding"),
      ("Fact_Payables","Outstanding_INR","Payables Outstanding"),
      ("Fact_Operating_Expenses","Expense_Amount_INR","Operating Expense"),
      ("Fact_CashFlow","Net_Operating_CashFlow_INR","Operating Cash Flow"),
      ("Fact_Production","Total_Production_Cost_INR","Total Production Cost"),
      ("Fact_Purchase","Net_Purchase_Value_INR","Net Purchase Value"),
    ]
    for sheet,col,kpi in specs:
        if sheet in s and col in s[sheet]:
            rows.append({"KPI":kpi,"Source_Sheet":sheet,"Source_Column":col,"Value_INR":total(s[sheet],col),"Status":"Calculated"})
        else: rows.append({"KPI":kpi,"Source_Sheet":sheet,"Source_Column":col,"Value_INR":None,"Status":"Not calculated – source field unavailable"})
    pd.DataFrame(rows).to_csv(out/"Finance_KPI_Summary.csv",index=False)
    # Department-period performance: retain source grain and do not merge with fact transactions.
    if "Fact_Department_Performance" in s:
        s["Fact_Department_Performance"].to_csv(out/"Department_Performance_Source_Grain.csv",index=False)
    print("Finance analysis written to",out)
if __name__=="__main__": main()
