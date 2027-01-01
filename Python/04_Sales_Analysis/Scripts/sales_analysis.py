import sys
from pathlib import Path
PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / 'common'))
from pathlib import Path
import pandas as pd
from portfolio_utils import load_sheets, output_dir

def nsum(df,c): return pd.to_numeric(df[c],errors="coerce").sum() if c in df else None
def main():
    _,s=load_sheets("Sales"); out=output_dir("04_Sales_Analysis","Reports")
    if "Fact_Sales" not in s: raise KeyError("Fact_Sales sheet missing")
    df=s["Fact_Sales"]
    metrics=[
      ("Gross Revenue (INR)","Gross_Revenue_INR"),
      ("Discount (INR)","Discount_INR"),
      ("Net Revenue (INR)","Net_Revenue_INR"),
      ("Product Cost (INR)","Product_Cost_INR"),
      ("Gross Profit (INR)","Gross_Profit_INR"),
      ("Collections (INR)","Collection_Amount_INR"),
      ("Pending Amount (INR)","Pending_Amount_INR"),
      ("Order Quantity (MW)","Order_Qty_MW")]
    result=[{"Metric":label,"Source_Column":col,"Value":nsum(df,col),
             "Status":"Calculated" if col in df else "Source field unavailable"} for label,col in metrics]
    pd.DataFrame(result).to_csv(out/"Sales_KPI_Summary.csv",index=False)
    dims=["Region","State","City","Sales_Channel","Order_Status","Payment_Status","Product_ID","Distributor_ID","Salesperson_ID"]
    for col in dims:
        if col in df:
            tmp=df.groupby(col,dropna=False).agg(Orders=("Sales_ID","count"),
                Net_Revenue_INR=("Net_Revenue_INR","sum") if "Net_Revenue_INR" in df else ("Sales_ID","count")).reset_index()
            tmp.to_csv(out/f"Sales_by_{col}.csv",index=False)
    if "Fact_Sales_Target" in s:
        s["Fact_Sales_Target"].to_csv(out/"Sales_Target_Source_Grain.csv",index=False)
    print("Sales analysis written to",out)
if __name__=="__main__": main()
