from pathlib import Path
import subprocess, sys, datetime, json

ROOT=Path(__file__).resolve().parents[1]
STEPS=[
 ("01_Data_Cleaning",ROOT/"01_Data_Cleaning"/"Scripts"/"data_cleaning.py"),
 ("02_EDA",ROOT/"02_EDA"/"Scripts"/"run_eda.py"),
 ("03_Financial_Analysis",ROOT/"03_Financial_Analysis"/"Scripts"/"financial_analysis.py"),
 ("04_Sales_Analysis",ROOT/"04_Sales_Analysis"/"Scripts"/"sales_analysis.py"),
 ("05_Data_Visualization",ROOT/"05_Data_Visualization"/"Scripts"/"create_charts.py"),
]
def main():
    logs=ROOT/"06_Automation"/"Reports"; logs.mkdir(parents=True,exist_ok=True)
    results=[]
    for name,script in STEPS:
        start=datetime.datetime.now().isoformat(timespec="seconds")
        p=subprocess.run([sys.executable,str(script)],cwd=ROOT,text=True,capture_output=True)
        results.append({"step":name,"script":str(script.relative_to(ROOT)),"started":start,
                        "return_code":p.returncode,"stdout":p.stdout,"stderr":p.stderr})
        print(f"[{'OK' if p.returncode==0 else 'FAILED'}] {name}")
        if p.returncode:
            (logs/"pipeline_run.json").write_text(json.dumps(results,indent=2),encoding="utf-8")
            raise SystemExit(p.returncode)
    (logs/"pipeline_run.json").write_text(json.dumps(results,indent=2),encoding="utf-8")
    print("Pipeline completed. Run log:",logs/"pipeline_run.json")
if __name__=="__main__": main()
