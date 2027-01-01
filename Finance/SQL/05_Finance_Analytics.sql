-- Query 1 – Monthly Net Revenue Analysis
-- Purpose: Monthly Gross Revenue, Discount & Returns અને Net Revenueનું Analysis.

USE pahal_finance;

SELECT DATE_FORMAT(Invoice_Date,'%Y-%m') AS month,
       ROUND(SUM(Gross_Revenue_INR),2) AS gross_revenue_inr,
       ROUND(SUM(Discount_Returns_INR),2) AS discount_returns_inr,
       ROUND(SUM(Net_Revenue_INR),2) AS net_revenue_inr
FROM Fact_Sales
GROUP BY DATE_FORMAT(Invoice_Date,'%Y-%m')
ORDER BY month;

-- Query 2 – Accounts Receivable Ageing
-- Purpose: Due Date પ્રમાણે Outstanding Receivablesનું Ageing Analysis.

USE pahal_finance;

SELECT CASE
         WHEN DATEDIFF(CURDATE(),Due_Date)<=0 THEN 'Not Due'
         WHEN DATEDIFF(CURDATE(),Due_Date)<=30 THEN '1-30 Days'
         WHEN DATEDIFF(CURDATE(),Due_Date)<=60 THEN '31-60 Days'
         WHEN DATEDIFF(CURDATE(),Due_Date)<=90 THEN '61-90 Days'
         ELSE '90+ Days' END AS ageing_bucket,
       ROUND(SUM(Outstanding_INR),2) AS outstanding_inr,
       COUNT(*) AS invoice_count
FROM Fact_Receivables
WHERE Outstanding_INR>0
GROUP BY ageing_bucket
ORDER BY MIN(DATEDIFF(CURDATE(),Due_Date));

-- Query 3 – Supplier-wise Accounts Payable
--  Purpose: Supplier પ્રમાણે Outstanding Payablesનું Analysis.

USE pahal_finance;

SELECT s.Supplier_Name, ROUND(SUM(a.Outstanding_INR),2) AS outstanding_inr
FROM Fact_Payables a
LEFT JOIN Dim_Supplier s ON s.Supplier_ID=a.Supplier_ID
GROUP BY s.Supplier_Name
ORDER BY outstanding_inr DESC;

-- Query 4 – Inventory Value & Ageing
--  Purpose: Inventory Age Bucket પ્રમાણે Stock Value અને Average Stock Age

USE pahal_finance;

SELECT Age_Bucket, COUNT(*) AS snapshots,
       ROUND(SUM(Inventory_Value_INR),2) AS inventory_value_inr,
       ROUND(AVG(Stock_Age_Days),1) AS avg_stock_age_days
FROM Fact_Inventory
GROUP BY Age_Bucket
ORDER BY avg_stock_age_days DESC;

-- Query 5 – Monthly Operating Cash Flow
-- Purpose: Monthly Cash Inflow, Outflow અને Net Operating Cash Flow.

USE pahal_finance;

SELECT DATE_FORMAT(Period_Date,'%Y-%m') AS month,
       ROUND(SUM(Operating_Cash_Inflow_INR),2) AS inflow_inr,
       ROUND(SUM(Operating_Cash_Outflow_INR),2) AS outflow_inr,
       ROUND(SUM(Net_Operating_CashFlow_INR),2) AS net_operating_cashflow_inr
FROM Fact_CashFlow
GROUP BY DATE_FORMAT(Period_Date,'%Y-%m')
ORDER BY month;

-- Query 6 – Department-wise Budget & Forecast Analysis
--  Purpose: Department પ્રમાણે Budget અને Scenario પ્રમાણે Forecast Revenue, Cost અને Profit.
USE pahal_finance;

SELECT Department_Name,
       ROUND(SUM(Revenue_Budget_INR),2) AS revenue_budget_inr,
       ROUND(SUM(Cost_Budget_INR),2) AS cost_budget_inr
FROM Fact_Budget
GROUP BY Department_Name
ORDER BY Department_Name;

SELECT Department_Name, Scenario,
       ROUND(SUM(Forecast_Revenue_INR),2) AS forecast_revenue_inr,
       ROUND(SUM(Forecast_Cost_INR),2) AS forecast_cost_inr,
       ROUND(SUM(Forecast_Profit_INR),2) AS forecast_profit_inr
FROM Fact_Forecast
GROUP BY Department_Name, Scenario
ORDER BY Department_Name, Scenario;

-- Query 7 – GL Debit-Credit Control
--  Purpose: Journal Type પ્રમાણે Debit અને Creditનું Reconciliation.

USE pahal_finance;

SELECT Journal_Type, ROUND(SUM(Debit_INR),2) AS debit_inr,
       ROUND(SUM(Credit_INR),2) AS credit_inr,
       ROUND(SUM(Debit_INR)-SUM(Credit_INR),2) AS difference_inr
FROM Fact_GL_Transactions
GROUP BY Journal_Type;

-- Query 8 – Database Table Verification
-- Purpose: Finance Databaseમાં ઉપલબ્ધ Tables તપાસવા.

USE pahal_finance;

SHOW TABLES;

--- Query 9–18: Database & Sales Data Verification
-- Query 9 – Sales Table Structure Verification
-- Purpose: fact_sales ના Column Names અને Data Types તપાસવા.

USE pahal_finance;

DESCRIBE fact_sales;

-- Query 10 – Sales Data Validation
-- Purpose: Total Records, Unique Invoices, NULL Values અને Revenue Totals તપાસવા.

USE pahal_finance;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT Sales_Invoice_ID) AS unique_invoices,
    COUNT(*) - COUNT(Sales_Invoice_ID) AS null_invoice_ids,
    COUNT(*) - COUNT(Invoice_Date) AS null_invoice_dates,
    ROUND(SUM(Gross_Revenue_INR), 2) AS gross_revenue_inr,
    ROUND(SUM(Discount_Returns_INR), 2) AS discount_returns_inr,
    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr
FROM fact_sales;

-- Query 11 – Sales Database Revenue Check
-- Purpose: pahal_sales માં Sales Records અને Net Revenue તપાસવા.

USE pahal_sales;

SELECT
    COUNT(*) AS total_records,
    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr
FROM fact_sales;

--  Query 12 – Sales Database Table Record Count
--  Purpose: Sales Database ની Tables અને Estimated Record Counts તપાસવા.

USE pahal_sales;

SELECT
    TABLE_NAME,
    TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'pahal_sales'
ORDER BY TABLE_NAME;


-- Query 13 – Sales Sample Data Inspection
-- Purpose: Sales Table ના પ્રથમ પાંચ Records તપાસવા.

USE pahal_sales;

SELECT *
FROM fact_sales
LIMIT 5;

--- Query 14 – Active Database Verification
 -- Purpose: હાલમાં Selected Database તપાસવો.
 
 USE pahal_sales;

SELECT DATABASE();

-- Query 15 – Sales Target Validation
-- Purpose: Total Sales Target MW અને Revenue Target INR તપાસવા

USE pahal_sales;

SELECT
    COUNT(*) AS actual_target_records,
    ROUND(SUM(Sales_Target_MW), 3) AS total_sales_target_mw,
    ROUND(SUM(Revenue_Target_INR), 2) AS total_revenue_target_inr
FROM fact_sales_target;


--  Query 16 – Sales Data Summary
-- Purpose: Sales Records, Unique Invoices, Sales Volume અને Net Revenue તપાસવા.

USE pahal_sales;

SELECT
    COUNT(*) AS actual_sales_records,
    COUNT(DISTINCT Sales_Invoice_ID) AS unique_invoices,
    ROUND(SUM(Sales_Qty_MW), 3) AS total_sales_volume_mw,
    ROUND(SUM(Net_Revenue_INR), 2) AS total_net_revenue_inr
FROM fact_sales;

-- Query 17 – Sales Column Structure Check
-- Purpose: fact_sales ના Actual Column Names અને Data Types તપાસવા.

USE pahal_sales;

DESCRIBE fact_sales;

-- Query 18 – Finance Database Table Inventory
-- Purpose: Finance Database માં Tables અને Estimated Record Counts તપાસવા.

USE pahal_finance;

SELECT
    TABLE_NAME,
    TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'pahal_finance'
  AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- Query 19–26: Finance Database Audit
-- Query 19 – Finance Column Metadata
-- Purpose: બધા Columns ના Names, Data Types, NULL Settings અને Keys તપાસવા.

USE pahal_finance;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    COLUMN_TYPE,
    IS_NULLABLE,
    COLUMN_KEY
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'pahal_finance'
ORDER BY TABLE_NAME, ORDINAL_POSITION;


--  Query 20 – Primary & Foreign Key Verification
-- Purpose: Database માં Primary Key અને Foreign Key Relationships તપાસવા.


USE pahal_finance;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'pahal_finance'
ORDER BY TABLE_NAME, COLUMN_NAME;


-- Query 21 – Exact Finance Table Record Count
-- Purpose: Finance Database ની 21 Tables ના Exact Records ગણવા

USE pahal_finance;

SELECT 'dim_account' AS table_name, COUNT(*) AS total_records FROM dim_account
UNION ALL SELECT 'dim_customer', COUNT(*) FROM dim_customer
UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL SELECT 'dim_department', COUNT(*) FROM dim_department
UNION ALL SELECT 'dim_geography', COUNT(*) FROM dim_geography
UNION ALL SELECT 'dim_material', COUNT(*) FROM dim_material
UNION ALL SELECT 'dim_product', COUNT(*) FROM dim_product
UNION ALL SELECT 'dim_supplier', COUNT(*) FROM dim_supplier
UNION ALL SELECT 'dim_warehouse', COUNT(*) FROM dim_warehouse
UNION ALL SELECT 'fact_budget', COUNT(*) FROM fact_budget
UNION ALL SELECT 'fact_cashflow', COUNT(*) FROM fact_cashflow
UNION ALL SELECT 'fact_department_performance', COUNT(*) FROM fact_department_performance
UNION ALL SELECT 'fact_forecast', COUNT(*) FROM fact_forecast
UNION ALL SELECT 'fact_gl_transactions', COUNT(*) FROM fact_gl_transactions
UNION ALL SELECT 'fact_inventory', COUNT(*) FROM fact_inventory
UNION ALL SELECT 'fact_operating_expenses', COUNT(*) FROM fact_operating_expenses
UNION ALL SELECT 'fact_payables', COUNT(*) FROM fact_payables
UNION ALL SELECT 'fact_production', COUNT(*) FROM fact_production
UNION ALL SELECT 'fact_purchase', COUNT(*) FROM fact_purchase
UNION ALL SELECT 'fact_receivables', COUNT(*) FROM fact_receivables
UNION ALL SELECT 'fact_sales', COUNT(*) FROM fact_sales
ORDER BY table_name;

-- Query 22 – Complete Finance Column Structure
-- Purpose: દરેક Table ના Columns અને Data Types એકસાથે તપાસવા.

USE pahal_finance;

SET SESSION group_concat_max_len = 1000000;

SELECT
    TABLE_NAME,
    COUNT(*) AS total_columns,
    GROUP_CONCAT(
        CONCAT(
            COLUMN_NAME,
            ' (',
            COLUMN_TYPE,
            ', Nullable: ',
            IS_NULLABLE,
            ', Key: ',
            COLUMN_KEY,
            ')'
        )
        ORDER BY ORDINAL_POSITION
        SEPARATOR ' | '
    ) AS complete_column_structure
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'pahal_finance'
  AND TABLE_NAME NOT IN (
      'dashboard_visual_mapping',
      'data_dictionary',
      'dax_measures',
      'kpi_definitions',
      'model_relationships',
      'read_me',
      'validation_summary'
  )
GROUP BY TABLE_NAME
ORDER BY TABLE_NAME;


-- Query 23 – Detailed Column Metadata
-- Purpose: Column Order, Data Type, NULL, Key, Default અને Extra તપાસવા.

USE pahal_finance;

SELECT
    TABLE_NAME,
    ORDINAL_POSITION,
    COLUMN_NAME,
    COLUMN_TYPE,
    IS_NULLABLE,
    COLUMN_KEY,
    COLUMN_DEFAULT,
    EXTRA
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'pahal_finance'
  AND TABLE_NAME NOT IN (
      'dashboard_visual_mapping',
      'data_dictionary',
      'dax_measures',
      'kpi_definitions',
      'model_relationships',
      'read_me',
      'validation_summary'
  )
ORDER BY
    TABLE_NAME,
    ORDINAL_POSITION;
    
    
    
-- Query 24 – Finance Table Record Count Recheck
-- Purpose: તમામ Finance Tables ના Exact Records ફરીથી Verify કરવા.

 USE pahal_finance;

SELECT 'dim_account' AS table_name, COUNT(*) AS total_records FROM dim_account
UNION ALL SELECT 'dim_customer', COUNT(*) FROM dim_customer
UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL SELECT 'dim_department', COUNT(*) FROM dim_department
UNION ALL SELECT 'dim_geography', COUNT(*) FROM dim_geography
UNION ALL SELECT 'dim_material', COUNT(*) FROM dim_material
UNION ALL SELECT 'dim_product', COUNT(*) FROM dim_product
UNION ALL SELECT 'dim_supplier', COUNT(*) FROM dim_supplier
UNION ALL SELECT 'dim_warehouse', COUNT(*) FROM dim_warehouse
UNION ALL SELECT 'fact_budget', COUNT(*) FROM fact_budget
UNION ALL SELECT 'fact_cashflow', COUNT(*) FROM fact_cashflow
UNION ALL SELECT 'fact_department_performance', COUNT(*) FROM fact_department_performance
UNION ALL SELECT 'fact_forecast', COUNT(*) FROM fact_forecast
UNION ALL SELECT 'fact_gl_transactions', COUNT(*) FROM fact_gl_transactions
UNION ALL SELECT 'fact_inventory', COUNT(*) FROM fact_inventory
UNION ALL SELECT 'fact_operating_expenses', COUNT(*) FROM fact_operating_expenses
UNION ALL SELECT 'fact_payables', COUNT(*) FROM fact_payables
UNION ALL SELECT 'fact_production', COUNT(*) FROM fact_production
UNION ALL SELECT 'fact_purchase', COUNT(*) FROM fact_purchase
UNION ALL SELECT 'fact_receivables', COUNT(*) FROM fact_receivables
UNION ALL SELECT 'fact_sales', COUNT(*) FROM fact_sales
ORDER BY table_name;


-- Query 25 – NULL & Duplicate ID Validation
-- Purpose: દરેક Table માં NULL IDs અને Duplicate IDs શોધવા.

USE pahal_finance;

SELECT 'dim_account' AS table_name, COUNT(*) AS total_records,
       SUM(Account_ID IS NULL) AS null_ids,
       (SELECT COUNT(*) FROM (SELECT Account_ID FROM dim_account WHERE Account_ID IS NOT NULL GROUP BY Account_ID HAVING COUNT(*) > 1) x) AS duplicate_ids
FROM dim_account
UNION ALL
SELECT 'dim_customer', COUNT(*), SUM(Customer_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Customer_ID FROM dim_customer WHERE Customer_ID IS NOT NULL GROUP BY Customer_ID HAVING COUNT(*) > 1) x)
FROM dim_customer
UNION ALL
SELECT 'dim_date', COUNT(*), SUM(Date IS NULL),
       (SELECT COUNT(*) FROM (SELECT Date FROM dim_date WHERE Date IS NOT NULL GROUP BY Date HAVING COUNT(*) > 1) x)
FROM dim_date
UNION ALL
SELECT 'dim_department', COUNT(*), SUM(Department_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Department_ID FROM dim_department WHERE Department_ID IS NOT NULL GROUP BY Department_ID HAVING COUNT(*) > 1) x)
FROM dim_department
UNION ALL
SELECT 'dim_geography', COUNT(*), SUM(Geography_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Geography_ID FROM dim_geography WHERE Geography_ID IS NOT NULL GROUP BY Geography_ID HAVING COUNT(*) > 1) x)
FROM dim_geography
UNION ALL
SELECT 'dim_material', COUNT(*), SUM(Material_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Material_ID FROM dim_material WHERE Material_ID IS NOT NULL GROUP BY Material_ID HAVING COUNT(*) > 1) x)
FROM dim_material
UNION ALL
SELECT 'dim_product', COUNT(*), SUM(Product_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Product_ID FROM dim_product WHERE Product_ID IS NOT NULL GROUP BY Product_ID HAVING COUNT(*) > 1) x)
FROM dim_product
UNION ALL
SELECT 'dim_supplier', COUNT(*), SUM(Supplier_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Supplier_ID FROM dim_supplier WHERE Supplier_ID IS NOT NULL GROUP BY Supplier_ID HAVING COUNT(*) > 1) x)
FROM dim_supplier
UNION ALL
SELECT 'dim_warehouse', COUNT(*), SUM(Warehouse_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Warehouse_ID FROM dim_warehouse WHERE Warehouse_ID IS NOT NULL GROUP BY Warehouse_ID HAVING COUNT(*) > 1) x)
FROM dim_warehouse
UNION ALL
SELECT 'fact_budget', COUNT(*), SUM(Budget_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Budget_ID FROM fact_budget WHERE Budget_ID IS NOT NULL GROUP BY Budget_ID HAVING COUNT(*) > 1) x)
FROM fact_budget
UNION ALL
SELECT 'fact_cashflow', COUNT(*), SUM(CashFlow_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT CashFlow_ID FROM fact_cashflow WHERE CashFlow_ID IS NOT NULL GROUP BY CashFlow_ID HAVING COUNT(*) > 1) x)
FROM fact_cashflow
UNION ALL
SELECT 'fact_department_performance', COUNT(*), SUM(Department_Period_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Department_Period_ID FROM fact_department_performance WHERE Department_Period_ID IS NOT NULL GROUP BY Department_Period_ID HAVING COUNT(*) > 1) x)
FROM fact_department_performance
UNION ALL
SELECT 'fact_forecast', COUNT(*), SUM(Forecast_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Forecast_ID FROM fact_forecast WHERE Forecast_ID IS NOT NULL GROUP BY Forecast_ID HAVING COUNT(*) > 1) x)
FROM fact_forecast
UNION ALL
SELECT 'fact_gl_transactions', COUNT(*), SUM(GL_Line_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT GL_Line_ID FROM fact_gl_transactions WHERE GL_Line_ID IS NOT NULL GROUP BY GL_Line_ID HAVING COUNT(*) > 1) x)
FROM fact_gl_transactions
UNION ALL
SELECT 'fact_inventory', COUNT(*), SUM(Inventory_Snapshot_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Inventory_Snapshot_ID FROM fact_inventory WHERE Inventory_Snapshot_ID IS NOT NULL GROUP BY Inventory_Snapshot_ID HAVING COUNT(*) > 1) x)
FROM fact_inventory
UNION ALL
SELECT 'fact_operating_expenses', COUNT(*), SUM(Expense_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Expense_ID FROM fact_operating_expenses WHERE Expense_ID IS NOT NULL GROUP BY Expense_ID HAVING COUNT(*) > 1) x)
FROM fact_operating_expenses
UNION ALL
SELECT 'fact_payables', COUNT(*), SUM(AP_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT AP_ID FROM fact_payables WHERE AP_ID IS NOT NULL GROUP BY AP_ID HAVING COUNT(*) > 1) x)
FROM fact_payables
UNION ALL
SELECT 'fact_production', COUNT(*), SUM(Production_Batch_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Production_Batch_ID FROM fact_production WHERE Production_Batch_ID IS NOT NULL GROUP BY Production_Batch_ID HAVING COUNT(*) > 1) x)
FROM fact_production
UNION ALL
SELECT 'fact_purchase', COUNT(*), SUM(Purchase_Line_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Purchase_Line_ID FROM fact_purchase WHERE Purchase_Line_ID IS NOT NULL GROUP BY Purchase_Line_ID HAVING COUNT(*) > 1) x)
FROM fact_purchase
UNION ALL
SELECT 'fact_receivables', COUNT(*), SUM(AR_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT AR_ID FROM fact_receivables WHERE AR_ID IS NOT NULL GROUP BY AR_ID HAVING COUNT(*) > 1) x)
FROM fact_receivables
UNION ALL
SELECT 'fact_sales', COUNT(*), SUM(Sales_Invoice_ID IS NULL),
       (SELECT COUNT(*) FROM (SELECT Sales_Invoice_ID FROM fact_sales WHERE Sales_Invoice_ID IS NOT NULL GROUP BY Sales_Invoice_ID HAVING COUNT(*) > 1) x)
FROM fact_sales;




-- Query 26 – Duplicate Sales Invoice Identification
-- Purpose: Duplicate Sales Invoice IDs શોધવા.

USE pahal_finance;

SELECT
    Sales_Invoice_ID,
    COUNT(*) AS invoice_occurrences
FROM fact_sales
GROUP BY Sales_Invoice_ID
HAVING COUNT(*) > 1
ORDER BY invoice_occurrences DESC
LIMIT 30;

-- Query 27 – Individual Duplicate Invoice Inspection
-- Purpose: SI004964 Invoice ના Records તપાસવા.

USE pahal_finance;

SELECT *
FROM fact_sales
WHERE Sales_Invoice_ID = 'SI004964';

-- Query 28 – Exact Duplicate Sales Record Analysis
-- Purpose: સંપૂર્ણપણે સમાન Sales Rows અને Excess Duplicate Records ગણવા.

USE pahal_finance;

SELECT
    COUNT(*) AS duplicate_groups,
    SUM(invoice_count) AS total_duplicate_rows,
    SUM(invoice_count - 1) AS excess_duplicate_rows
FROM (
    SELECT
        Sales_Invoice_ID,
        Invoice_Date,
        Customer_ID,
        Product_ID,
        Geography_ID,
        Sales_Qty_MW,
        Gross_Revenue_INR,
        Discount_Returns_INR,
        Net_Revenue_INR,
        Sales_Channel,
        COUNT(*) AS invoice_count
    FROM fact_sales
    GROUP BY
        Sales_Invoice_ID,
        Invoice_Date,
        Customer_ID,
        Product_ID,
        Geography_ID,
        Sales_Qty_MW,
        Gross_Revenue_INR,
        Discount_Returns_INR,
        Net_Revenue_INR,
        Sales_Channel
    HAVING COUNT(*) > 1
) AS duplicates;


-- Query 29 – Sales Column Verification
-- Purpose: fact_sales ના બધા Actual Columns તપાસવા.

USE pahal_finance;

SHOW COLUMNS FROM fact_sales;


-- Query 30 – Sales Invoice Duplicate Summary
-- Purpose: Total Records, Unique Invoice IDs, NULL અને Duplicate Invoice Records ગણવા.

USE pahal_finance;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT Sales_Invoice_ID) AS unique_invoice_ids,
    SUM(Sales_Invoice_ID IS NULL) AS null_invoice_ids,
    COUNT(*) - COUNT(DISTINCT Sales_Invoice_ID)
        - SUM(Sales_Invoice_ID IS NULL) AS duplicate_invoice_records
FROM fact_sales;



--  Query 31–38: Clean Sales Analytics
-- Query 31 – Clean Sales View Creation
-- Purpose: SELECT DISTINCT થી Clean Sales View બનાવવું.

USE pahal_finance;

CREATE OR REPLACE VIEW vw_fact_sales_clean AS
SELECT DISTINCT *
FROM fact_sales;


-- Query 32 – Clean Sales Data Validation
-- Purpose: Clean Sales Records અને Unique Invoice IDs તપાસવા.

USE pahal_finance;

SELECT
    COUNT(*) AS clean_sales_records,
    COUNT(DISTINCT Sales_Invoice_ID) AS unique_invoice_ids
FROM vw_fact_sales_clean;


-- Query 33 – Clean Sales View Re-creation
-- Purpose: Clean Sales View ફરી Create અથવા Replace કરવું.

USE pahal_finance;

CREATE OR REPLACE VIEW vw_fact_sales_clean AS
SELECT DISTINCT *
FROM fact_sales;


-- Query 34 – Sales Revenue Reconciliation
-- Purpose: Gross Revenue, Discount & Returns અને Net Revenueનું Reconciliation.

USE pahal_finance;

SELECT
    COUNT(*) AS total_sales_records,
    ROUND(SUM(Sales_Qty_MW), 3) AS total_sales_volume_mw,
    ROUND(SUM(Gross_Revenue_INR), 2) AS gross_revenue_inr,
    ROUND(SUM(Discount_Returns_INR), 2) AS discount_returns_inr,
    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,
    ROUND(
        SUM(Gross_Revenue_INR)
        - SUM(Discount_Returns_INR)
        - SUM(Net_Revenue_INR), 2
    ) AS reconciliation_difference_inr
FROM vw_fact_sales_clean;


-- Query 35 – Sales Channel Performance
-- Purpose: Sales Channel પ્રમાણે Sales Records, Sales Volume, Net Revenue અને Revenue per MW.

USE pahal_finance;

SELECT
    Sales_Channel,
    COUNT(*) AS sales_records,
    ROUND(SUM(Sales_Qty_MW), 3) AS sales_volume_mw,
    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,
    ROUND(
        SUM(Net_Revenue_INR) / NULLIF(SUM(Sales_Qty_MW), 0), 2
    ) AS revenue_per_mw
FROM vw_fact_sales_clean
GROUP BY Sales_Channel
ORDER BY net_revenue_inr DESC;


-- Query 36 – Customer Segment Performance
-- Purpose: Customer Segment પ્રમાણે Records, Unique Customers, Sales Volume અને Revenue.

USE pahal_finance;

SELECT
    c.Customer_Segment,
    COUNT(*) AS sales_records,
    COUNT(DISTINCT s.Customer_ID) AS unique_customers,
    ROUND(SUM(s.Sales_Qty_MW), 3) AS sales_volume_mw,
    ROUND(SUM(s.Net_Revenue_INR), 2) AS net_revenue_inr
FROM vw_fact_sales_clean s
LEFT JOIN dim_customer c
    ON s.Customer_ID = c.Customer_ID
GROUP BY c.Customer_Segment
ORDER BY net_revenue_inr DESC;


-- Query 37 – Product-wise Sales Performance
-- Purpose: Product પ્રમાણે Sales Records, Sales Volume અને Net Revenue.

USE pahal_finance;

SELECT
    s.Product_ID,
    p.Product_Name,
    COUNT(*) AS sales_records,
    ROUND(SUM(s.Sales_Qty_MW), 3) AS sales_volume_mw,
    ROUND(SUM(s.Net_Revenue_INR), 2) AS net_revenue_inr
FROM vw_fact_sales_clean s
LEFT JOIN dim_product p
    ON s.Product_ID = p.Product_ID
GROUP BY
    s.Product_ID,
    p.Product_Name
ORDER BY net_revenue_inr DESC;

-- Query 38 – Region-wise Sales Performance
-- Purpose: Region પ્રમાણે Sales Records, Unique Customers, Sales Volume અને Net Revenue.

USE pahal_finance;

SELECT
    g.Region,
    COUNT(*) AS sales_records,
    COUNT(DISTINCT s.Customer_ID) AS unique_customers,
    ROUND(SUM(s.Sales_Qty_MW), 3) AS sales_volume_mw,
    ROUND(SUM(s.Net_Revenue_INR), 2) AS net_revenue_inr
FROM vw_fact_sales_clean s
LEFT JOIN dim_geography g
    ON s.Geography_ID = g.Geography_ID
GROUP BY g.Region
ORDER BY net_revenue_inr DESC;




-- QUERY NUMBER: 08
-- QUERY NAME: Revenue Growth Analysis
-- PURPOSE: Monthly Revenue Growth અને Previous Month સાથે Revenue Comparison કરવું.

USE pahal_finance;

WITH Monthly_Revenue AS (
    SELECT
        DATE_FORMAT(Invoice_Date, '%Y-%m') AS sales_month,
        SUM(Net_Revenue_INR) AS net_revenue_inr
    FROM vw_fact_sales_clean
    GROUP BY DATE_FORMAT(Invoice_Date, '%Y-%m')
),
Revenue_Comparison AS (
    SELECT
        sales_month,
        net_revenue_inr,
        LAG(net_revenue_inr) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM Monthly_Revenue
)
SELECT
    sales_month,
    ROUND(net_revenue_inr, 2) AS current_month_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (net_revenue_inr - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) * 100,
        2
    ) AS revenue_growth_percentage
FROM Revenue_Comparison
ORDER BY sales_month;


USE pahal_finance;

DESCRIBE fact_department_performance;



-- QUERY NUMBER: 09
-- QUERY NAME: Department-wise Gross Profit Analysis
-- PURPOSE: દરેક Department ની Allocated Revenue, Allocated Cost અને Department Contributionનું વિશ્લેષણ કરીને Department-wise Profitability સમજવી.

USE pahal_finance;

SELECT
    Department_Name,
    ROUND(SUM(Allocated_Revenue_INR), 2) AS allocated_revenue_inr,
    ROUND(SUM(Allocated_Cost_INR), 2) AS allocated_cost_inr,
    ROUND(SUM(Department_Contribution_INR), 2) AS gross_profit_inr,
    ROUND(
        SUM(Department_Contribution_INR)
        / NULLIF(SUM(Allocated_Revenue_INR), 0) * 100,
        2
    ) AS gross_profit_margin_percentage
FROM fact_department_performance
GROUP BY Department_Name
ORDER BY gross_profit_inr DESC;

---------------------------------------------

USE pahal_finance;

DESCRIBE fact_operating_expenses;


-- QUERY NUMBER: 10
-- QUERY NAME: EBITDA Analysis - GL Column Verification
-- PURPOSE: EBITDA Calculation માટે GL Transactions માં જરૂરી Financial Account અને Amount Columns તપાસવા.

USE pahal_finance;

DESCRIBE fact_gl_transactions;


-- QUERY NUMBER: 10
-- QUERY NAME: EBITDA Analysis - Account Verification
-- PURPOSE: EBITDA Calculation માટે Account Name અને Account Classification તપાસવી.

USE pahal_finance;

DESCRIBE dim_account;


-- QUERY NUMBER: 10
-- QUERY NAME: EBITDA Analysis - Account Classification Verification
-- PURPOSE: Account_Group અને Statement_Type પ્રમાણે Debit અને Credit તપાસીને EBITDA Calculation માટે જરૂરી Revenue અને Expense Accounts ઓળખવા.

USE pahal_finance;

SELECT
    a.Account_Group,
    a.Statement_Type,
    a.Normal_Balance,
    COUNT(DISTINCT a.Account_ID) AS total_accounts,
    ROUND(SUM(g.Debit_INR), 2) AS total_debit_inr,
    ROUND(SUM(g.Credit_INR), 2) AS total_credit_inr
FROM fact_gl_transactions g
LEFT JOIN dim_account a
    ON g.Account_ID = a.Account_ID
GROUP BY
    a.Account_Group,
    a.Statement_Type,
    a.Normal_Balance
ORDER BY
    a.Statement_Type,
    a.Account_Group;
    
    
    
-- QUERY NUMBER: 10
-- QUERY NAME: EBITDA Analysis
-- PURPOSE: Revenue માંથી Contra Revenue, COGS અને Operating Expenses બાદ કરીને EBITDA અને EBITDA Margin Percentage calculate કરવું. Depreciation અને Finance Cost ને EBITDA Calculation માંથી exclude કરવું.

USE pahal_finance;

SELECT
    ROUND(
        SUM(CASE
            WHEN a.Account_Group = 'Revenue'
            THEN g.Credit_INR - g.Debit_INR
            ELSE 0
        END)
        -
        SUM(CASE
            WHEN a.Account_Group = 'Contra Revenue'
            THEN g.Debit_INR - g.Credit_INR
            ELSE 0
        END)
        -
        SUM(CASE
            WHEN a.Account_Group = 'COGS'
            THEN g.Debit_INR - g.Credit_INR
            ELSE 0
        END)
        -
        SUM(CASE
            WHEN a.Account_Group = 'Operating Expense'
            THEN g.Debit_INR - g.Credit_INR
            ELSE 0
        END),
        2
    ) AS ebitda_inr,

    ROUND(
        (
            SUM(CASE
                WHEN a.Account_Group = 'Revenue'
                THEN g.Credit_INR - g.Debit_INR
                ELSE 0
            END)
            -
            SUM(CASE
                WHEN a.Account_Group = 'Contra Revenue'
                THEN g.Debit_INR - g.Credit_INR
                ELSE 0
            END)
            -
            SUM(CASE
                WHEN a.Account_Group = 'COGS'
                THEN g.Debit_INR - g.Credit_INR
                ELSE 0
            END)
            -
            SUM(CASE
                WHEN a.Account_Group = 'Operating Expense'
                THEN g.Debit_INR - g.Credit_INR
                ELSE 0
            END)
        )
        /
        NULLIF(
            SUM(CASE
                WHEN a.Account_Group = 'Revenue'
                THEN g.Credit_INR - g.Debit_INR
                ELSE 0
            END)
            -
            SUM(CASE
                WHEN a.Account_Group = 'Contra Revenue'
                THEN g.Debit_INR - g.Credit_INR
                ELSE 0
            END),
            0
        ) * 100,
        2
    ) AS ebitda_margin_percentage

FROM fact_gl_transactions g
LEFT JOIN dim_account a
    ON g.Account_ID = a.Account_ID
WHERE a.Statement_Type = 'P&L';



-- QUERY NUMBER: 11
-- QUERY NAME: Net Profit Analysis - Account Verification
-- PURPOSE: Net Profit Calculation માટે P&L Account Groups અને Debit-Credit Balances તપાસવા.

USE pahal_finance;

SELECT
    a.Account_Group,
    a.Statement_Type,
    a.Normal_Balance,
    COUNT(DISTINCT a.Account_ID) AS total_accounts,
    ROUND(SUM(g.Debit_INR), 2) AS total_debit_inr,
    ROUND(SUM(g.Credit_INR), 2) AS total_credit_inr
FROM fact_gl_transactions g
LEFT JOIN dim_account a
    ON g.Account_ID = a.Account_ID
WHERE a.Statement_Type = 'P&L'
GROUP BY
    a.Account_Group,
    a.Statement_Type,
    a.Normal_Balance
ORDER BY a.Account_Group;




-- QUERY NUMBER: 11
-- QUERY NAME: Net Profit Analysis
-- PURPOSE: Revenue માંથી Contra Revenue, COGS, Operating Expenses, Depreciation, Finance Cost અને Tax બાદ કરીને Net Profit અને Net Profit Margin Percentage calculate કરવું.

USE pahal_finance;

SELECT
    ROUND(
        SUM(CASE
            WHEN a.Account_Group = 'Revenue'
            THEN g.Credit_INR - g.Debit_INR
            ELSE 0
        END)
        -
        SUM(CASE
            WHEN a.Account_Group IN (
                'Contra Revenue',
                'COGS',
                'Operating Expense',
                'Depreciation',
                'Finance Cost',
                'Tax'
            )
            THEN g.Debit_INR - g.Credit_INR
            ELSE 0
        END),
        2
    ) AS net_profit_inr,

    ROUND(
        (
            SUM(CASE
                WHEN a.Account_Group = 'Revenue'
                THEN g.Credit_INR - g.Debit_INR
                ELSE 0
            END)
            -
            SUM(CASE
                WHEN a.Account_Group IN (
                    'Contra Revenue',
                    'COGS',
                    'Operating Expense',
                    'Depreciation',
                    'Finance Cost',
                    'Tax'
                )
                THEN g.Debit_INR - g.Credit_INR
                ELSE 0
            END)
        )
        /
        NULLIF(
            SUM(CASE
                WHEN a.Account_Group = 'Revenue'
                THEN g.Credit_INR - g.Debit_INR
                ELSE 0
            END)
            -
            SUM(CASE
                WHEN a.Account_Group = 'Contra Revenue'
                THEN g.Debit_INR - g.Credit_INR
                ELSE 0
            END),
            0
        ) * 100,
        2
    ) AS net_profit_margin_percentage

FROM fact_gl_transactions g
LEFT JOIN dim_account a
    ON g.Account_ID = a.Account_ID
WHERE a.Statement_Type = 'P&L';



-- QUERY NUMBER: 12
-- QUERY NAME: Operating Expense Analysis
-- PURPOSE: Department-wise અને Expense Category-wise Operating Expensesનું વિશ્લેષણ કરીને કયા Department અને Expense Categoryમાં સૌથી વધુ ખર્ચ થાય છે તે ઓળખવું.

USE pahal_finance;

SELECT
    d.Department_Name,
    o.Expense_Category,
    COUNT(o.Expense_ID) AS total_expense_records,
    ROUND(SUM(o.Expense_Amount_INR), 2) AS total_operating_expense_inr
FROM fact_operating_expenses o
LEFT JOIN dim_department d
    ON o.Department_ID = d.Department_ID
GROUP BY
    d.Department_Name,
    o.Expense_Category
ORDER BY total_operating_expense_inr DESC;




-- QUERY NUMBER: 13
-- QUERY NAME: Expense Category-wise Analysis
-- PURPOSE: દરેક Expense Category નો Total Expense, Expense Records અને Percentage Contribution શોધીને Company ના કયા Expense Category માં સૌથી વધુ ખર્ચ થાય છે તેનું વિશ્લેષણ કરવું.

USE pahal_finance;

SELECT
    Expense_Category,
    COUNT(Expense_ID) AS total_expense_records,
    ROUND(
        SUM(Expense_Amount_INR), 2
    ) AS total_expense_inr,
    ROUND(
        SUM(Expense_Amount_INR)
        / NULLIF(
            (SELECT SUM(Expense_Amount_INR)
             FROM fact_operating_expenses), 0
        ) * 100,
        2
    ) AS expense_contribution_percentage
FROM fact_operating_expenses
GROUP BY Expense_Category
ORDER BY total_expense_inr DESC;





-- QUERY NUMBER: 14
-- QUERY NAME: Department-wise Cost Variance Analysis
-- PURPOSE: દરેક Department ના Budgeted Cost અને Actual Operating Expense ની સરખામણી કરીને Cost Variance અને Cost Variance Percentage શોધવું.

USE pahal_finance;

SELECT
    b.Department_Name,

    ROUND(
        SUM(b.Cost_Budget_INR), 2
    ) AS budgeted_cost_inr,

    ROUND(
        COALESCE(MAX(a.actual_cost_inr), 0), 2
    ) AS actual_cost_inr,

    ROUND(
        COALESCE(MAX(a.actual_cost_inr), 0)
        - SUM(b.Cost_Budget_INR),
        2
    ) AS cost_variance_inr,

    ROUND(
        (
            COALESCE(MAX(a.actual_cost_inr), 0)
            - SUM(b.Cost_Budget_INR)
        ) / NULLIF(SUM(b.Cost_Budget_INR), 0) * 100,
        2
    ) AS cost_variance_percentage

FROM fact_budget b

LEFT JOIN (
    SELECT
        Department_ID,
        SUM(Expense_Amount_INR) AS actual_cost_inr
    FROM fact_operating_expenses
    GROUP BY Department_ID
) a
    ON b.Department_ID = a.Department_ID

GROUP BY
    b.Department_ID,
    b.Department_Name

ORDER BY cost_variance_inr DESC;



-- QUERY NUMBER: 15
-- QUERY NAME: Working Capital Analysis - Column Verification
-- PURPOSE: Working Capital Calculation માટે Accounts Receivable અને Accounts Payable ના જરૂરી columns તપાસવા.

USE pahal_finance;

DESCRIBE fact_receivables;

DESCRIBE fact_payables;


-- QUERY NUMBER: 15
-- QUERY NAME: Working Capital Analysis - Receivables Verification
-- PURPOSE: Working Capital Calculation માટે Accounts Receivable ના Columns તપાસવા.

USE pahal_finance;

DESCRIBE fact_receivables;





-- QUERY NUMBER: 15
-- QUERY NAME: Working Capital Analysis
-- PURPOSE: Accounts Receivable, Accounts Payable અને Net Working Capital ની રકમ Indian Number Format માં દર્શાવીને Working Capital Position સમજવી.

USE pahal_finance;

SELECT
    CONCAT(
        '₹',
        FORMAT(SUM(ar.Outstanding_INR), 2, 'en_IN')
    ) AS accounts_receivable_inr,

    CONCAT(
        '₹',
        FORMAT(SUM(ap.Outstanding_INR), 2, 'en_IN')
    ) AS accounts_payable_inr,

    CONCAT(
        '₹',
        FORMAT(
            (
                SELECT SUM(Outstanding_INR)
                FROM fact_receivables
            )
            -
            (
                SELECT SUM(Outstanding_INR)
                FROM fact_payables
            ),
            2,
            'en_IN'
        )
    ) AS net_working_capital_inr

FROM fact_receivables ar
CROSS JOIN fact_payables ap;



-- QUERY NUMBER: 16
-- QUERY NAME: Net Working Capital Trend
-- PURPOSE: Monthly Invoice Date પ્રમાણે Accounts Receivable અને Accounts Payable Outstanding ની સરખામણી કરીને Monthly Net Working Capital Trendનું વિશ્લેષણ કરવું.

USE pahal_finance;

WITH Monthly_AR AS (
    SELECT
        DATE_FORMAT(Invoice_Date, '%Y-%m') AS financial_month,
        SUM(Outstanding_INR) AS accounts_receivable_inr
    FROM fact_receivables
    GROUP BY DATE_FORMAT(Invoice_Date, '%Y-%m')
),

Monthly_AP AS (
    SELECT
        DATE_FORMAT(Invoice_Date, '%Y-%m') AS financial_month,
        SUM(Outstanding_INR) AS accounts_payable_inr
    FROM fact_payables
    GROUP BY DATE_FORMAT(Invoice_Date, '%Y-%m')
),

Monthly_NWC AS (
    SELECT
        COALESCE(ar.financial_month, ap.financial_month) AS financial_month,
        COALESCE(ar.accounts_receivable_inr, 0) AS accounts_receivable_inr,
        COALESCE(ap.accounts_payable_inr, 0) AS accounts_payable_inr
    FROM Monthly_AR ar
    LEFT JOIN Monthly_AP ap
        ON ar.financial_month = ap.financial_month

    UNION

    SELECT
        ap.financial_month,
        0,
        ap.accounts_payable_inr
    FROM Monthly_AP ap
    LEFT JOIN Monthly_AR ar
        ON ap.financial_month = ar.financial_month
    WHERE ar.financial_month IS NULL
)

SELECT
    financial_month,

    CONCAT(
        '₹',
        FORMAT(accounts_receivable_inr, 2, 'en_IN')
    ) AS accounts_receivable_inr,

    CONCAT(
        '₹',
        FORMAT(accounts_payable_inr, 2, 'en_IN')
    ) AS accounts_payable_inr,

    CONCAT(
        '₹',
        FORMAT(
            accounts_receivable_inr - accounts_payable_inr,
            2,
            'en_IN'
        )
    ) AS net_working_capital_inr

FROM Monthly_NWC
ORDER BY financial_month;




-- QUERY NUMBER: 17
-- QUERY NAME: Receivable Days Analysis
-- PURPOSE: Customer-wise Accounts Receivable Outstanding અને Average Collection Period નું વિશ્લેષણ કરીને કયા Customers પાસેથી Payment Collection માં વધુ સમય લાગે છે તે ઓળખવું.

USE pahal_finance;

SELECT
    c.Customer_ID,
    c.Customer_Name,

    COUNT(ar.AR_ID) AS total_invoices,

    CONCAT(
        '₹',
        FORMAT(SUM(ar.Invoice_Amount_INR), 2, 'en_IN')
    ) AS total_invoice_amount_inr,

    CONCAT(
        '₹',
        FORMAT(SUM(ar.Collected_Amount_INR), 2, 'en_IN')
    ) AS total_collected_amount_inr,

    CONCAT(
        '₹',
        FORMAT(SUM(ar.Outstanding_INR), 2, 'en_IN')
    ) AS outstanding_amount_inr,

    ROUND(
        SUM(
            DATEDIFF(
                COALESCE(ar.Due_Date, CURDATE()),
                ar.Invoice_Date
            ) * ar.Outstanding_INR
        )
        / NULLIF(SUM(ar.Outstanding_INR), 0),
        2
    ) AS average_receivable_days

FROM fact_receivables ar

LEFT JOIN dim_customer c
    ON ar.Customer_ID = c.Customer_ID

GROUP BY
    c.Customer_ID,
    c.Customer_Name

ORDER BY average_receivable_days DESC;



-- QUERY NUMBER: 18
-- QUERY NAME: Payable Days Analysis
-- PURPOSE: Supplier-wise Accounts Payable Outstanding અને Average Payment Period નું વિશ્લેષણ કરીને કયા Suppliers ને Payment કરવામાં વધુ સમય લાગે છે તે ઓળખવું.

USE pahal_finance;

SELECT
    s.Supplier_ID,
    s.Supplier_Name,

    COUNT(ap.AP_ID) AS total_invoices,

    CONCAT(
        '₹',
        FORMAT(SUM(ap.Invoice_Amount_INR), 2, 'en_IN')
    ) AS total_invoice_amount_inr,

    CONCAT(
        '₹',
        FORMAT(SUM(ap.Paid_Amount_INR), 2, 'en_IN')
    ) AS total_paid_amount_inr,

    CONCAT(
        '₹',
        FORMAT(SUM(ap.Outstanding_INR), 2, 'en_IN')
    ) AS outstanding_amount_inr,

    ROUND(
        SUM(
            DATEDIFF(
                COALESCE(ap.Due_Date, CURDATE()),
                ap.Invoice_Date
            ) * ap.Outstanding_INR
        )
        / NULLIF(SUM(ap.Outstanding_INR), 0),
        2
    ) AS average_payable_days

FROM fact_payables ap

LEFT JOIN dim_supplier s
    ON ap.Supplier_ID = s.Supplier_ID

GROUP BY
    s.Supplier_ID,
    s.Supplier_Name

ORDER BY average_payable_days DESC;



-- QUERY NUMBER: 19
-- QUERY NAME: Customer-wise Profitability Analysis
-- PURPOSE: Customer-wise Net Revenue, Sales Volume અને Revenue Contributionનું વિશ્લેષણ કરીને સૌથી વધુ Revenue આપતા Customers ઓળખવા.

USE pahal_finance;

SELECT
    c.Customer_ID,
    c.Customer_Name,

    COUNT(s.Sales_Invoice_ID) AS total_sales_records,

    ROUND(
        SUM(s.Sales_Qty_MW), 3
    ) AS total_sales_volume_mw,

    CONCAT(
        '₹',
        FORMAT(SUM(s.Net_Revenue_INR), 2, 'en_IN')
    ) AS net_revenue_inr,

    ROUND(
        SUM(s.Net_Revenue_INR)
        / NULLIF(
            (SELECT SUM(Net_Revenue_INR)
             FROM vw_fact_sales_clean), 0
        ) * 100,
        2
    ) AS revenue_contribution_percentage

FROM vw_fact_sales_clean s

LEFT JOIN dim_customer c
    ON s.Customer_ID = c.Customer_ID

GROUP BY
    c.Customer_ID,
    c.Customer_Name

ORDER BY SUM(s.Net_Revenue_INR) DESC;




-- QUERY NUMBER: 20
-- QUERY NAME: Product-wise Profitability Analysis
-- PURPOSE: Product-wise Sales Volume, Gross Revenue, Discount, Net Revenue અને Revenue Contributionનું વિશ્લેષણ કરીને સૌથી વધુ Revenue આપતા Products ઓળખવા.

USE pahal_finance;

SELECT
    p.Product_ID,
    p.Product_Name,

    COUNT(s.Sales_Invoice_ID) AS total_sales_records,

    ROUND(
        SUM(s.Sales_Qty_MW), 3
    ) AS total_sales_volume_mw,

    CONCAT(
        '₹',
        FORMAT(SUM(s.Gross_Revenue_INR), 2, 'en_IN')
    ) AS gross_revenue_inr,

    CONCAT(
        '₹',
        FORMAT(SUM(s.Discount_Returns_INR), 2, 'en_IN')
    ) AS discount_returns_inr,

    CONCAT(
        '₹',
        FORMAT(SUM(s.Net_Revenue_INR), 2, 'en_IN')
    ) AS net_revenue_inr,

    ROUND(
        SUM(s.Net_Revenue_INR)
        / NULLIF(
            (SELECT SUM(Net_Revenue_INR)
             FROM vw_fact_sales_clean), 0
        ) * 100,
        2
    ) AS revenue_contribution_percentage

FROM vw_fact_sales_clean s

LEFT JOIN dim_product p
    ON s.Product_ID = p.Product_ID

GROUP BY
    p.Product_ID,
    p.Product_Name

ORDER BY SUM(s.Net_Revenue_INR) DESC;





-- QUERY NUMBER: 21
-- QUERY NAME: Supplier-wise Purchase Analysis - Column Verification
-- PURPOSE: Supplier-wise Purchase Analysis માટે fact_purchase Table ના Actual Column Names અને Data Types તપાસવા.

USE pahal_finance;

DESCRIBE fact_purchase;

-- QUERY NUMBER: 21
-- QUERY NAME: Supplier-wise Purchase Analysis
-- PURPOSE: Supplier-wise Total Purchase Amount, Purchase Records અને Average Purchase Valueનું વિશ્લેષણ કરીને સૌથી વધુ Purchase Business ધરાવતા Suppliers ઓળખવા.

USE pahal_finance;

SELECT
    s.Supplier_ID,
    s.Supplier_Name,

    COUNT(p.Purchase_Line_ID) AS total_purchase_records,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Net_Purchase_Value_INR),
            2,
            'en_IN'
        )
    ) AS total_purchase_amount_inr,

    CONCAT(
        '₹',
        FORMAT(
            AVG(p.Net_Purchase_Value_INR),
            2,
            'en_IN'
        )
    ) AS average_purchase_amount_inr

FROM fact_purchase p

LEFT JOIN dim_supplier s
    ON p.Supplier_ID = s.Supplier_ID

GROUP BY
    s.Supplier_ID,
    s.Supplier_Name

ORDER BY SUM(p.Net_Purchase_Value_INR) DESC;




-- QUERY NUMBER: 22
-- QUERY NAME: Purchase Price Variance Analysis
-- PURPOSE: Material-wise Average Purchase Price અને Purchase Valueનું વિશ્લેષણ કરીને ખરીદીના ભાવમાં તફાવત ઓળખવો.

USE pahal_finance;

SELECT
    p.Material_ID,
    m.Material_Name,

    p.UOM,

    COUNT(p.Purchase_Line_ID) AS total_purchase_records,

    ROUND(
        SUM(p.Purchase_Quantity), 2
    ) AS total_purchase_quantity,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Net_Purchase_Value_INR),
            2,
            'en_IN'
        )
    ) AS total_purchase_value_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Net_Purchase_Value_INR)
            / NULLIF(SUM(p.Purchase_Quantity), 0),
            2,
            'en_IN'
        )
    ) AS average_purchase_price

FROM fact_purchase p

LEFT JOIN dim_material m
    ON p.Material_ID = m.Material_ID

GROUP BY
    p.Material_ID,
    m.Material_Name,
    p.UOM

ORDER BY
    SUM(p.Net_Purchase_Value_INR)
    / NULLIF(SUM(p.Purchase_Quantity), 0) DESC;
    
    
    -- QUERY NUMBER: 23
-- QUERY NAME: Raw Material Cost Analysis
-- PURPOSE: Material-wise Total Purchase Quantity, Total Purchase Cost અને Purchase Cost Contribution Percentageનું વિશ્લેષણ કરીને સૌથી વધુ ખર્ચ ધરાવતા Raw Materials ઓળખવા.

USE pahal_finance;

SELECT
    m.Material_ID,
    m.Material_Name,
    p.UOM,

    COUNT(p.Purchase_Line_ID) AS total_purchase_records,

    ROUND(
        SUM(p.Purchase_Quantity), 2
    ) AS total_purchase_quantity,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Net_Purchase_Value_INR),
            2,
            'en_IN'
        )
    ) AS total_material_cost_inr,

    ROUND(
        SUM(p.Net_Purchase_Value_INR)
        / NULLIF(
            (SELECT SUM(Net_Purchase_Value_INR)
             FROM fact_purchase), 0
        ) * 100,
        2
    ) AS material_cost_contribution_percentage

FROM fact_purchase p

LEFT JOIN dim_material m
    ON p.Material_ID = m.Material_ID

GROUP BY
    m.Material_ID,
    m.Material_Name,
    p.UOM

ORDER BY SUM(p.Net_Purchase_Value_INR) DESC;




-- QUERY NUMBER: 23
-- QUERY NAME: Raw Material Cost Analysis
-- PURPOSE: Material-wise Total Purchase Quantity, Total Purchase Cost અને Purchase Cost Contribution Percentageનું વિશ્લેષણ કરીને સૌથી વધુ ખર્ચ ધરાવતા Raw Materials ઓળખવા.

USE pahal_finance;

SELECT
    m.Material_ID,
    m.Material_Name,
    p.UOM,

    COUNT(p.Purchase_Line_ID) AS total_purchase_records,

    ROUND(
        SUM(p.Purchase_Quantity), 2
    ) AS total_purchase_quantity,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Net_Purchase_Value_INR),
            2,
            'en_IN'
        )
    ) AS total_material_cost_inr,

    ROUND(
        SUM(p.Net_Purchase_Value_INR)
        / NULLIF(
            (SELECT SUM(Net_Purchase_Value_INR)
             FROM fact_purchase), 0
        ) * 100,
        2
    ) AS material_cost_contribution_percentage

FROM fact_purchase p

LEFT JOIN dim_material m
    ON p.Material_ID = m.Material_ID

GROUP BY
    m.Material_ID,
    m.Material_Name,
    p.UOM

ORDER BY SUM(p.Net_Purchase_Value_INR) DESC;




-- QUERY NUMBER: 25
-- QUERY NAME: Overhead Cost Analysis - Column Verification
-- PURPOSE: Production Overhead Cost Analysis માટે fact_production Table ના Actual Columns અને Data Types તપાસવા.

USE pahal_finance;

DESCRIBE fact_production;



-- QUERY NUMBER: 25
-- QUERY NAME: Overhead Cost Analysis
-- PURPOSE: Product-wise અને Monthly Production Costનું વિશ્લેષણ કરીને Raw Material Cost, Conversion Cost અને Total Production Cost માંથી Conversion Overhead નો ખર્ચ અને તેનો Percentage શોધવો.

USE pahal_finance;

SELECT
    p.Product_ID,
    d.Product_Name,

    DATE_FORMAT(
        p.Production_Date,
        '%Y-%m'
    ) AS production_month,

    COUNT(p.Production_Batch_ID) AS total_production_batches,

    ROUND(
        SUM(p.Good_Output_MW), 3
    ) AS total_good_output_mw,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Raw_Material_Cost_INR),
            2,
            'en_IN'
        )
    ) AS raw_material_cost_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Conversion_Cost_INR),
            2,
            'en_IN'
        )
    ) AS conversion_overhead_cost_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Total_Production_Cost_INR),
            2,
            'en_IN'
        )
    ) AS total_production_cost_inr,

    ROUND(
        SUM(p.Conversion_Cost_INR)
        / NULLIF(SUM(p.Total_Production_Cost_INR), 0) * 100,
        2
    ) AS overhead_cost_percentage

FROM fact_production p

LEFT JOIN dim_product d
    ON p.Product_ID = d.Product_ID

GROUP BY
    p.Product_ID,
    d.Product_Name,
    DATE_FORMAT(p.Production_Date, '%Y-%m')

ORDER BY
    SUM(p.Conversion_Cost_INR) DESC;
    
    
    
    -- QUERY NUMBER: 26
-- QUERY NAME: Production Cost per MW Analysis
-- PURPOSE: Product-wise Production Output અને Total Production Cost ની સરખામણી કરીને Cost per MW અને Raw Material Cost per MW શોધવું.

USE pahal_finance;

SELECT
    p.Product_ID,
    d.Product_Name,

    COUNT(p.Production_Batch_ID) AS total_production_batches,

    ROUND(
        SUM(p.Good_Output_MW), 3
    ) AS total_good_output_mw,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Raw_Material_Cost_INR),
            2,
            'en_IN'
        )
    ) AS total_raw_material_cost_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Conversion_Cost_INR),
            2,
            'en_IN'
        )
    ) AS total_conversion_cost_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Total_Production_Cost_INR),
            2,
            'en_IN'
        )
    ) AS total_production_cost_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Total_Production_Cost_INR)
            / NULLIF(SUM(p.Good_Output_MW), 0),
            2,
            'en_IN'
        )
    ) AS production_cost_per_mw,

    CONCAT(
        '₹',
        FORMAT(
            SUM(p.Raw_Material_Cost_INR)
            / NULLIF(SUM(p.Good_Output_MW), 0),
            2,
            'en_IN'
        )
    ) AS raw_material_cost_per_mw

FROM fact_production p

LEFT JOIN dim_product d
    ON p.Product_ID = d.Product_ID

GROUP BY
    p.Product_ID,
    d.Product_Name

ORDER BY
    SUM(p.Total_Production_Cost_INR)
    / NULLIF(SUM(p.Good_Output_MW), 0) DESC; 
    
    
    
    
    -- QUERY NUMBER: 27
-- QUERY NAME: Inventory Turnover Analysis - Column Verification
-- PURPOSE: Inventory Turnover Ratio અને Inventory Holding Analysis માટે fact_inventory Table ના Actual Columns અને Data Types તપાસવા.

USE pahal_finance;

DESCRIBE fact_inventory;





-- QUERY NUMBER: 27
-- QUERY NAME: Inventory Turnover Analysis
-- PURPOSE: Material-wise અને Warehouse-wise Inventory Value, Stock Movement અને Average Stock Age નું વિશ્લેષણ કરીને Inventory Management અને Stock Holding Position સમજવી.

USE pahal_finance;

SELECT
    i.Material_ID,
    m.Material_Name,
    i.Warehouse_ID,

    COUNT(i.Inventory_Snapshot_ID) AS total_inventory_snapshots,

    CONCAT(
        '₹',
        FORMAT(
            SUM(i.Opening_Stock_Value_INR),
            2,
            'en_IN'
        )
    ) AS opening_stock_value_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(i.Inward_Value_INR),
            2,
            'en_IN'
        )
    ) AS inward_stock_value_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(i.Outward_Value_INR),
            2,
            'en_IN'
        )
    ) AS outward_stock_value_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(i.Closing_Stock_Value_INR),
            2,
            'en_IN'
        )
    ) AS closing_stock_value_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(i.Inventory_Value_INR),
            2,
            'en_IN'
        )
    ) AS total_inventory_value_inr,

    ROUND(
        AVG(i.Stock_Age_Days),
        2
    ) AS average_stock_age_days

FROM fact_inventory i

LEFT JOIN dim_material m
    ON i.Material_ID = m.Material_ID

GROUP BY
    i.Material_ID,
    m.Material_Name,
    i.Warehouse_ID

ORDER BY
    SUM(i.Inventory_Value_INR) DESC;
    
    
    
-- QUERY NUMBER: 28
-- QUERY NAME: CAPEX vs OPEX Analysis - Account Verification
-- PURPOSE: Capital Expenditure અને Operating Expenditure ઓળખવા માટે GL Account Classification તપાસવી.

USE pahal_finance;

SELECT
    a.Account_ID,
    a.Account_Name,
    a.Account_Group,
    a.Statement_Type,
    a.Normal_Balance
FROM dim_account a
ORDER BY
    a.Statement_Type,
    a.Account_Group,
    a.Account_Name;
    
    
    -- QUERY NUMBER: 28
-- QUERY NAME: CAPEX vs OPEX Analysis - Account Verification
-- PURPOSE: Fixed Assets, Plant & Machinery અને Operating Expense Accounts ઓળખીને CAPEX અને OPEX Analysis માટે જરૂરી Account Classification તપાસવી.

USE pahal_finance;

SELECT
    Account_ID,
    Account_Name,
    Account_Group,
    Statement_Type,
    Normal_Balance
FROM dim_account
WHERE
    Account_Group = 'Asset'
    OR Account_Group LIKE '%Expense%'
    OR Account_Name LIKE '%Fixed%'
    OR Account_Name LIKE '%Machinery%'
    OR Account_Name LIKE '%Equipment%'
    OR Account_Name LIKE '%Plant%'
    OR Account_Name LIKE '%Capital%'
ORDER BY
    Account_Group,
    Account_Name;
    
    
    
    
    -- QUERY NUMBER: 28
-- QUERY NAME: Department-wise OPEX Analysis
-- PURPOSE: Department-wise Operating Expenses, Expense Records અને Total OPEX Contributionનું વિશ્લેષણ કરીને સૌથી વધુ Operating Expense ધરાવતા Departments ઓળખવા.

USE pahal_finance;

SELECT
    d.Department_Name,

    COUNT(e.Expense_ID) AS total_expense_records,

    CONCAT(
        '₹',
        FORMAT(
            SUM(e.Expense_Amount_INR),
            2,
            'en_IN'
        )
    ) AS total_opex_inr,

    ROUND(
        SUM(e.Expense_Amount_INR)
        / NULLIF(
            (SELECT SUM(Expense_Amount_INR)
             FROM fact_operating_expenses),
            0
        ) * 100,
        2
    ) AS opex_contribution_percentage

FROM fact_operating_expenses e

LEFT JOIN dim_department d
    ON e.Department_ID = d.Department_ID

GROUP BY
    d.Department_Name

ORDER BY
    SUM(e.Expense_Amount_INR) DESC;
    
    
    
    
    -- QUERY NUMBER: 29
-- QUERY NAME: Monthly OPEX Trend Analysis
-- PURPOSE: Month-wise Total Operating Expense અને Expense Contributionનું વિશ્લેષણ કરીને Company ના Monthly OPEX Trend ને સમજવું.

USE pahal_finance;

SELECT
    DATE_FORMAT(
        Expense_Date,
        '%Y-%m'
    ) AS expense_month,

    COUNT(Expense_ID) AS total_expense_records,

    CONCAT(
        '₹',
        FORMAT(
            SUM(Expense_Amount_INR),
            2,
            'en_IN'
        )
    ) AS total_opex_inr,

    ROUND(
        SUM(Expense_Amount_INR)
        / NULLIF(
            (SELECT SUM(Expense_Amount_INR)
             FROM fact_operating_expenses),
            0
        ) * 100,
        2
    ) AS opex_contribution_percentage

FROM fact_operating_expenses

GROUP BY
    DATE_FORMAT(Expense_Date, '%Y-%m')

ORDER BY expense_month;




-- QUERY NUMBER: 30
-- QUERY NAME: Department-wise Gross Profit Analysis
-- PURPOSE: Department-wise Allocated Revenue અને Allocated Cost ની સરખામણી કરીને Gross Profit અને Gross Profit Margin શોધવું.

USE pahal_finance;

SELECT
    Department_Name,

    CONCAT(
        '₹',
        FORMAT(
            SUM(Allocated_Revenue_INR),
            2,
            'en_IN'
        )
    ) AS allocated_revenue_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(Allocated_Cost_INR),
            2,
            'en_IN'
        )
    ) AS allocated_cost_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(Department_Contribution_INR),
            2,
            'en_IN'
        )
    ) AS gross_profit_inr,

    ROUND(
        SUM(Department_Contribution_INR)
        / NULLIF(SUM(Allocated_Revenue_INR), 0) * 100,
        2
    ) AS gross_profit_margin_percentage

FROM fact_department_performance

GROUP BY Department_Name

ORDER BY
    SUM(Department_Contribution_INR) DESC;
    
    
    
    
    
    -- QUERY NUMBER: 31
-- QUERY NAME: Monthly Gross Profit Trend Analysis
-- PURPOSE: Month-wise Allocated Revenue, Allocated Cost અને Department Contributionનું વિશ્લેષણ કરીને Monthly Gross Profit Trend અને Gross Profit Margin શોધવું.

USE pahal_finance;

SELECT
    DATE_FORMAT(
        Month_Start,
        '%Y-%m'
    ) AS financial_month,

    CONCAT(
        '₹',
        FORMAT(
            SUM(Allocated_Revenue_INR),
            2,
            'en_IN'
        )
    ) AS allocated_revenue_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(Allocated_Cost_INR),
            2,
            'en_IN'
        )
    ) AS allocated_cost_inr,

    CONCAT(
        '₹',
        FORMAT(
            SUM(Department_Contribution_INR),
            2,
            'en_IN'
        )
    ) AS gross_profit_inr,

    ROUND(
        SUM(Department_Contribution_INR)
        / NULLIF(SUM(Allocated_Revenue_INR), 0) * 100,
        2
    ) AS gross_profit_margin_percentage

FROM fact_department_performance

GROUP BY
    DATE_FORMAT(Month_Start, '%Y-%m')

ORDER BY financial_month;



-- QUERY NUMBER: 32
-- QUERY NAME: Cash Flow Analysis - Column Verification
-- PURPOSE: Operating, Investing અને Financing Cash Flow નું વિશ્લેષણ કરવા માટે fact_cashflow Table ના Actual Columns અને Data Types તપાસવા.

USE pahal_finance;

DESCRIBE fact_cashflow;



-- QUERY NUMBER: 32
-- QUERY NAME: Cash Flow Analysis - Column Verification
-- PURPOSE: Cash Flow Analysis માટે જરૂરી Columns તપાસવા.

USE pahal_finance;

DESCRIBE fact_cashflow;


