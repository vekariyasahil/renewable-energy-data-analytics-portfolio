-- PRODUCTION ANALYTICS
USE pahal_production;

-- 1. Monthly actual vs planned production
DESCRIBE Fact_Production_Target;

-- 2. Production cost by product
SELECT
    DATE_FORMAT(Production_Date, '%Y-%m') AS production_month,
    ROUND(SUM(Good_Output_MW), 3) AS actual_mw
FROM Fact_Production
GROUP BY DATE_FORMAT(Production_Date, '%Y-%m')
ORDER BY production_month;
SELECT DATABASE();
SELECT
    DATE_FORMAT(Production_Date, '%Y-%m') AS production_month,
    ROUND(SUM(Actual_Production_MW), 3) AS actual_mw
FROM Fact_Production
GROUP BY DATE_FORMAT(Production_Date, '%Y-%m')
ORDER BY production_month;

SELECT COUNT(*) AS total_records
FROM Fact_Production;

EXPLAIN
SELECT
    DATE_FORMAT(Production_Date, '%Y-%m') AS production_month,
    ROUND(SUM(Actual_Production_MW), 3) AS actual_mw
FROM Fact_Production
GROUP BY DATE_FORMAT(Production_Date, '%Y-%m')
ORDER BY production_month;
DESCRIBE Dim_Product;
SELECT
    p.Product_Name,
    ROUND(SUM(f.Production_Cost_INR), 2) AS production_cost_inr,
    ROUND(SUM(f.Actual_Production_MW), 3) AS actual_mw
FROM Fact_Production f
LEFT JOIN Dim_Product p
    ON p.Product_ID = f.Product_ID
GROUP BY p.Product_Name
ORDER BY production_cost_inr DESC;


-- 3. Rejection rate by production line
SELECT l.Production_Line,
       ROUND(SUM(f.Rejected_Production_MW),3) AS rejected_mw,
       ROUND(100*SUM(f.Rejected_Production_MW)/NULLIF(SUM(f.Actual_Production_MW),0),2) AS rejection_pct
FROM Fact_Production f
LEFT JOIN Dim_ProductionLine l ON l.Production_Line_ID=f.Production_Line_ID
GROUP BY l.Production_Line
ORDER BY rejection_pct DESC;

-- 4. Downtime and production by machine
SELECT m.Machine_Name, ROUND(SUM(f.Machine_Downtime_Hours),2) AS downtime_hours,
       ROUND(SUM(f.Actual_Production_MW),3) AS actual_mw
FROM Fact_Production f
LEFT JOIN Dim_Machine m ON m.Machine_ID=f.Machine_ID
GROUP BY m.Machine_Name
ORDER BY downtime_hours DESC;

-- Rejection Rate
DESCRIBE Dim_ProductionLine;
SELECT
    l.Production_Line,
    ROUND(SUM(f.Rejected_Production_MW), 3) AS rejected_mw,
    ROUND(
        100 * SUM(f.Rejected_Production_MW)
        / NULLIF(SUM(f.Actual_Production_MW), 0),
        2
    ) AS rejection_pct
FROM Fact_Production f
LEFT JOIN Dim_ProductionLine l
    ON l.Production_Line_ID = f.Production_Line_ID
GROUP BY l.Production_Line
ORDER BY rejection_pct DESC;

-- MACHINE WISE DOWN TIME COUNT 
DESCRIBE Dim_Machine;
SELECT
    m.Machine_Name,
    ROUND(SUM(f.Machine_Downtime_Hours), 2) AS downtime_hours,
    ROUND(SUM(f.Actual_Production_MW), 3) AS actual_mw
FROM Fact_Production f
LEFT JOIN Dim_Machine m
    ON m.Machine_ID = f.Machine_ID
GROUP BY m.Machine_Name
ORDER BY downtime_hours DESC;

DESCRIBE Dim_Operator;
DESCRIBE Dim_Shift;
SELECT COUNT(*) AS target_records
FROM Fact_Production_Target;

-- Operator-wise Production Performance આ Query શું બતાવશે?
--  Operator પ્રમાણે Actual Production (MW)
-- Rejected Production (MW)
-- Machine Downtime (Hours)

SELECT
    o.Operator_Name,
    ROUND(SUM(f.Actual_Production_MW), 3) AS actual_mw,
    ROUND(SUM(f.Rejected_Production_MW), 3) AS rejected_mw,
    ROUND(SUM(f.Machine_Downtime_Hours), 2) AS downtime_hours
FROM Fact_Production f
LEFT JOIN Dim_Operator o
    ON o.Operator_ID = f.Operator_ID
GROUP BY o.Operator_Name
ORDER BY actual_mw DESC;

-- Shift-wise Performance

SELECT
    s.Shift_Name,
    ROUND(SUM(f.Actual_Production_MW), 3) AS actual_mw,
    ROUND(SUM(f.Rejected_Production_MW), 3) AS rejected_mw,
    ROUND(SUM(f.Machine_Downtime_Hours), 2) AS downtime_hours
FROM Fact_Production f
LEFT JOIN Dim_Shift s
    ON s.Shift_ID = f.Shift_ID
GROUP BY s.Shift_Name
ORDER BY actual_mw DESC;

-- હવે Production Line ની Capacity પ્રમાણે Actual Production તપાસીશું.

SELECT
    l.Production_Line,
    l.Rated_Capacity_MW,
    ROUND(SUM(f.Actual_Production_MW), 3) AS actual_mw,
    ROUND(
        100 * SUM(f.Actual_Production_MW)
        / NULLIF(l.Rated_Capacity_MW, 0),
        2
    ) AS capacity_utilization_pct
FROM Fact_Production f
LEFT JOIN Dim_ProductionLine l
    ON l.Production_Line_ID = f.Production_Line_ID
GROUP BY
    l.Production_Line,
    l.Rated_Capacity_MW
ORDER BY capacity_utilization_pct DESC;

--  હવે Production માં Batch Status પ્રમાણે Production તપાસીશું.

SELECT
    Batch_Status,
    COUNT(*) AS total_batches,
    ROUND(SUM(Actual_Production_MW), 3) AS actual_mw,
    ROUND(SUM(Rejected_Production_MW), 3) AS rejected_mw
FROM Fact_Production
GROUP BY Batch_Status
ORDER BY total_batches DESC;

-- Daily Production Trend
-- 9. Daily Production Trend

SELECT
    Production_Date,
    ROUND(SUM(Actual_Production_MW), 3) AS actual_mw,
    ROUND(SUM(Planned_Production_MW), 3) AS planned_mw,
    ROUND(
        100 * SUM(Actual_Production_MW)
        / NULLIF(SUM(Planned_Production_MW), 0),
        2
    ) AS achievement_pct
FROM Fact_Production
GROUP BY Production_Date
ORDER BY Production_Date;

-- 10. Production Cost per MW

SELECT
    Production_Date,
    ROUND(SUM(Production_Cost_INR), 2) AS total_cost_inr,
    ROUND(SUM(Actual_Production_MW), 3) AS actual_mw,
    ROUND(
        SUM(Production_Cost_INR)
        / NULLIF(SUM(Actual_Production_MW), 0),
        2
    ) AS cost_per_mw_inr
FROM Fact_Production
GROUP BY Production_Date
ORDER BY Production_Date;

-- 11. Product-wise Production Quantity

SELECT
    p.Product_Name,
    ROUND(SUM(f.Actual_Production_MW), 3) AS actual_mw,
    ROUND(SUM(f.Good_Production_MW), 3) AS good_mw,
    ROUND(SUM(f.Rejected_Production_MW), 3) AS rejected_mw
FROM Fact_Production f
LEFT JOIN Dim_Product p
    ON p.Product_ID = f.Product_ID
GROUP BY p.Product_Name
ORDER BY actual_mw DESC;

-- 12. Monthly Rejection Trend

SELECT
    DATE_FORMAT(Production_Date, '%Y-%m') AS production_month,
    ROUND(SUM(Good_Production_MW), 3) AS good_mw,
    ROUND(SUM(Rejected_Production_MW), 3) AS rejected_mw,
    ROUND(
        100 * SUM(Rejected_Production_MW)
        / NULLIF(SUM(Actual_Production_MW), 0),
        2
    ) AS rejection_pct
FROM Fact_Production
GROUP BY DATE_FORMAT(Production_Date, '%Y-%m')
ORDER BY production_month;



-- 13. Production Cost Component Analysis

SELECT
    ROUND(SUM(Production_Cost_INR), 2) AS total_production_cost_inr,
    ROUND(SUM(Actual_Production_MW), 3) AS actual_production_mw,
    ROUND(
        SUM(Production_Cost_INR) /
        NULLIF(SUM(Actual_Production_MW), 0),
        2
    ) AS average_cost_per_mw_inr
FROM Fact_Production;

DESCRIBE Fact_Production;


-- 14. Plant Location-wise Production Analysis

SELECT
    l.Plant_Location,
    ROUND(SUM(f.Actual_Production_MW), 3) AS actual_mw,
    ROUND(SUM(f.Production_Cost_INR), 2) AS production_cost_inr

FROM Fact_Production f

LEFT JOIN Dim_ProductionLine l
    ON l.Production_Line_ID = f.Production_Line_ID

GROUP BY l.Plant_Location

ORDER BY actual_mw DESC;

-- 15. Product-wise Rejection Rate
SELECT
    p.Product_Name,
    ROUND(SUM(f.Rejected_Production_MW), 3) AS rejected_mw,
    ROUND(
        100 * SUM(f.Rejected_Production_MW)
        / NULLIF(SUM(f.Actual_Production_MW), 0),
        2
    ) AS rejection_pct
FROM Fact_Production f
LEFT JOIN Dim_Product p
    ON p.Product_ID = f.Product_ID
GROUP BY p.Product_Name
ORDER BY rejection_pct DESC;

-- 16. Production Cost Contribution (%)
SELECT
    Product_ID,
    ROUND(SUM(Production_Cost_INR), 2) AS production_cost_inr,
    ROUND(
        100 * SUM(Production_Cost_INR)
        / NULLIF(
            (SELECT SUM(Production_Cost_INR)
             FROM Fact_Production), 0
        ),
        2
    ) AS cost_contribution_pct
FROM Fact_Production
GROUP BY Product_ID
ORDER BY production_cost_inr DESC;

-- 17. Operator Productivity Analysis
SELECT
    o.Operator_Name,
    COUNT(*) AS total_batches,
    ROUND(SUM(f.Good_Production_MW), 3) AS good_mw,
    ROUND(AVG(f.Good_Production_MW), 3) AS avg_good_mw_per_batch
FROM Fact_Production f
LEFT JOIN Dim_Operator o
    ON o.Operator_ID = f.Operator_ID
GROUP BY o.Operator_Name
ORDER BY good_mw DESC;

-- 18. Machine Downtime Impact Analysis

SELECT
    m.Machine_Name,
    ROUND(SUM(f.Machine_Downtime_Hours), 2) AS downtime_hours,
    ROUND(SUM(f.Actual_Production_MW), 3) AS actual_mw,
    ROUND(SUM(f.Production_Cost_INR), 2) AS production_cost_inr
FROM Fact_Production f
LEFT JOIN Dim_Machine m
    ON m.Machine_ID = f.Machine_ID
GROUP BY m.Machine_Name
ORDER BY downtime_hours DESC;

-- 19. Production Target Achievement Analysis
SELECT
    t.Month_Start,
    ROUND(SUM(t.Planned_Production_MW), 3) AS planned_mw,
    ROUND(SUM(f.Actual_Production_MW), 3) AS actual_mw,
    ROUND(
        100 * SUM(f.Actual_Production_MW)
        / NULLIF(SUM(t.Planned_Production_MW), 0),
        2
    ) AS achievement_pct
FROM Fact_Production_Target t
LEFT JOIN Fact_Production f
    ON f.Production_Date = t.Month_Start
    AND f.Product_ID = t.Product_ID
    AND f.Production_Line_ID = t.Production_Line_ID
GROUP BY t.Month_Start
ORDER BY t.Month_Start;

-- 20. Overall Production KPI Summary

SELECT
    COUNT(*) AS total_records,
    ROUND(SUM(Actual_Production_MW), 3) AS actual_mw,
    ROUND(SUM(Good_Production_MW), 3) AS good_mw,
    ROUND(SUM(Rejected_Production_MW), 3) AS rejected_mw,
    ROUND(SUM(Production_Cost_INR), 2) AS total_cost_inr,
    ROUND(SUM(Machine_Downtime_Hours), 2) AS downtime_hours,
    ROUND(
        100 * SUM(Actual_Production_MW)
        / NULLIF(SUM(Planned_Production_MW), 0),
        2
    ) AS achievement_pct
FROM Fact_Production;