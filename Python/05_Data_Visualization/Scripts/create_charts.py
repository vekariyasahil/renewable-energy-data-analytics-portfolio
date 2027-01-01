import sys
from pathlib import Path
PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / 'common'))
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt
from portfolio_utils import load_sheets, output_dir

def bar(df,cat,val,title,path):
    if cat not in df or val not in df: return
    d=df[[cat,val]].copy(); d[val]=pd.to_numeric(d[val],errors="coerce")
    d=d.dropna().groupby(cat)[val].sum().sort_values(ascending=False).head(12)
    if d.empty:return
    plt.figure(figsize=(10,6)); d.sort_values().plot(kind="barh")
    plt.title(title); plt.xlabel(val); plt.tight_layout(); plt.savefig(path,dpi=160); plt.close()
def main():
    out=output_dir("05_Data_Visualization","Reports","Charts")
    _,sales=load_sheets("Sales")
    if "Fact_Sales" in sales:
        df=sales["Fact_Sales"]
        bar(df,"Region","Net_Revenue_INR","Net Revenue by Region",out/"sales_net_revenue_by_region.png")
        bar(df,"Product_ID","Gross_Profit_INR","Gross Profit by Product",out/"sales_gross_profit_by_product.png")
    _,prod=load_sheets("Production")
    if "Fact_Production" in prod:
        df=prod["Fact_Production"]
        if {"Production_Line_ID","Actual_Production_MW"}.issubset(df.columns):
            bar(df,"Production_Line_ID","Actual_Production_MW","Actual Production by Line",out/"production_actual_by_line.png")
        if {"Production_Line_ID","Planned_Production_MW"}.issubset(df.columns):
            bar(df,"Production_Line_ID","Planned_Production_MW","Planned Production by Line",out/"production_planned_by_line.png")
    _,fin=load_sheets("Finance")
    if "Fact_Operating_Expenses" in fin:
        bar(fin["Fact_Operating_Expenses"],"Expense_Category","Expense_Amount_INR","Operating Expenses by Category",out/"finance_expense_by_category.png")
    print("Charts written to",out)
if __name__=="__main__": main()
