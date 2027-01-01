-- EXECUTIVE ANALYTICS
USE pahal_executive;

-- 1. Monthly executive P&L trend
SELECT Month_Start,
       ROUND(SUM(Net_Revenue_INR)/10000000,2) AS net_revenue_cr,
       ROUND(SUM(Gross_Profit_INR)/10000000,2) AS gross_profit_cr,
       ROUND(SUM(EBITDA_INR)/10000000,2) AS ebitda_cr,
       ROUND(SUM(Net_Profit_INR)/10000000,2) AS net_profit_cr
FROM Fact_Executive_Summary
GROUP BY Month_Start
ORDER BY Month_Start;

-- 2. Profitability by product
SELECT Product_Name,
       ROUND(SUM(Net_Revenue_INR)/10000000,2) AS revenue_cr,
       ROUND(SUM(Net_Profit_INR)/10000000,2) AS net_profit_cr,
       ROUND(100*SUM(Net_Profit_INR)/NULLIF(SUM(Net_Revenue_INR),0),2) AS net_profit_margin_pct
FROM Fact_Executive_Summary
GROUP BY Product_Name
ORDER BY net_profit_cr DESC;

-- 3. Region-level performance
SELECT Region,
       ROUND(SUM(Net_Revenue_INR)/10000000,2) AS revenue_cr,
       ROUND(SUM(Net_Profit_INR)/10000000,2) AS net_profit_cr,
       ROUND(SUM(Sales_Volume_MW),2) AS sales_volume_mw
FROM Fact_Executive_Summary
GROUP BY Region
ORDER BY revenue_cr DESC;

-- 4. Scenario comparison
SELECT s.Scenario_Name,
       ROUND(SUM(s.Revenue_INR)/10000000,2) AS revenue_cr,
       ROUND(SUM(s.Cost_INR)/10000000,2) AS cost_cr,
       ROUND(SUM(s.Profit_INR)/10000000,2) AS profit_cr,
       ROUND(100*SUM(s.Profit_INR)/NULLIF(SUM(s.Revenue_INR),0),2) AS profit_margin_pct
FROM Fact_Executive_Scenarios s
GROUP BY s.Scenario_Name
ORDER BY profit_cr DESC;

-- 5. Working capital indicators
SELECT Month_Start,
       ROUND(SUM(Accounts_Receivable_INR)/10000000,2) AS receivables_cr,
       ROUND(SUM(Accounts_Payable_INR)/10000000,2) AS payables_cr,
       ROUND(SUM(Net_Working_Capital_INR)/10000000,2) AS net_working_capital_cr,
       ROUND(AVG(Receivable_Days),1) AS receivable_days,
       ROUND(AVG(Payable_Days),1) AS payable_days
FROM Fact_Executive_Summary
GROUP BY Month_Start
ORDER BY Month_Start;



-- EXECUTIVE ANALYTICS
USE pahal_executive;

SHOW TABLES;





-- QUERY NUMBER: 00
-- QUERY NAME: Executive Dataset Import Validation
-- PURPOSE: Verify all 6 imported CSV tables and record counts

USE pahal_executive;

SELECT 'Dim_Executive_Date' AS Table_Name, COUNT(*) AS Total_Records
FROM dim_executive_date

UNION ALL

SELECT 'Dim_Executive_Product', COUNT(*)
FROM dim_executive_product

UNION ALL

SELECT 'Dim_Executive_Geography', COUNT(*)
FROM dim_executive_geography

UNION ALL

SELECT 'Dim_Scenario', COUNT(*)
FROM dim_scenario

UNION ALL

SELECT 'Fact_Executive_Summary', COUNT(*)
FROM fact_executive_summary

UNION ALL

SELECT 'Fact_Executive_Scenarios', COUNT(*)
FROM fact_executive_scenarios;


-- QUERY NUMBER: 01
-- QUERY NAME: Monthly Executive P&L Trend
-- PURPOSE: Month-wise Revenue and Profitability Analysis

USE pahal_executive;

SELECT
    Month_Start,
    ROUND(SUM(Net_Revenue_INR) / 10000000, 2) AS Net_Revenue_Cr,
    ROUND(SUM(Gross_Profit_INR) / 10000000, 2) AS Gross_Profit_Cr,
    ROUND(SUM(EBITDA_INR) / 10000000, 2) AS EBITDA_Cr,
    ROUND(SUM(Net_Profit_INR) / 10000000, 2) AS Net_Profit_Cr
FROM fact_executive_summary
GROUP BY Month_Start
ORDER BY Month_Start;


-- QUERY NUMBER: 02
-- QUERY NAME: Profitability by Product
-- PURPOSE: Product-wise Revenue and Net Profitability Analysis

USE pahal_executive;

SELECT
    Product_Name,
    CONCAT('₹', FORMAT(SUM(Net_Revenue_INR)/10000000, 2, 'en_IN'), ' Cr') AS Revenue_Cr,
    CONCAT('₹', FORMAT(SUM(Net_Profit_INR)/10000000, 2, 'en_IN'), ' Cr') AS Net_Profit_Cr,
    ROUND(
        100 * SUM(Net_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0), 2
    ) AS Net_Profit_Margin_Pct
FROM fact_executive_summary
GROUP BY Product_Name
ORDER BY SUM(Net_Profit_INR) DESC;



-- QUERY NUMBER: 03
-- QUERY NAME: Region-level Performance
-- PURPOSE: Region-wise Revenue, Profit and Sales Volume Analysis

USE pahal_executive;

SELECT
    Region,
    CONCAT('₹', FORMAT(SUM(Net_Revenue_INR)/10000000, 2, 'en_IN'), ' Cr') AS Revenue_Cr,
    CONCAT('₹', FORMAT(SUM(Net_Profit_INR)/10000000, 2, 'en_IN'), ' Cr') AS Net_Profit_Cr,
    ROUND(SUM(Sales_Volume_MW), 2) AS Sales_Volume_MW
FROM fact_executive_summary
GROUP BY Region
ORDER BY SUM(Net_Revenue_INR) DESC;



-- QUERY NUMBER: 04
-- QUERY NAME: Scenario Comparison
-- PURPOSE: Compare Revenue, Cost, Profit and Profit Margin Across Scenarios

USE pahal_executive;

SELECT
    s.Scenario_Name,
    CONCAT('₹', FORMAT(SUM(s.Revenue_INR)/10000000, 2, 'en_IN'), ' Cr') AS Revenue_Cr,
    CONCAT('₹', FORMAT(SUM(s.Cost_INR)/10000000, 2, 'en_IN'), ' Cr') AS Cost_Cr,
    CONCAT('₹', FORMAT(SUM(s.Profit_INR)/10000000, 2, 'en_IN'), ' Cr') AS Profit_Cr,
    ROUND(
        100 * SUM(s.Profit_INR) /
        NULLIF(SUM(s.Revenue_INR), 0), 2
    ) AS Profit_Margin_Pct
FROM fact_executive_scenarios s
GROUP BY s.Scenario_Name
ORDER BY SUM(s.Profit_INR) DESC;


-- QUERY NUMBER: 05
-- QUERY NAME: Working Capital Indicators
-- PURPOSE: Monthly Working Capital and Payment Cycle Analysis

USE pahal_executive;

SELECT
    Month_Start,
    CONCAT('₹', FORMAT(SUM(Accounts_Receivable_INR)/10000000, 2, 'en_IN'), ' Cr') AS Receivables_Cr,
    CONCAT('₹', FORMAT(SUM(Accounts_Payable_INR)/10000000, 2, 'en_IN'), ' Cr') AS Payables_Cr,
    CONCAT('₹', FORMAT(SUM(Net_Working_Capital_INR)/10000000, 2, 'en_IN'), ' Cr') AS Net_Working_Capital_Cr,
    ROUND(AVG(Receivable_Days), 1) AS Receivable_Days,
    ROUND(AVG(Payable_Days), 1) AS Payable_Days
FROM fact_executive_summary
GROUP BY Month_Start
ORDER BY Month_Start;



