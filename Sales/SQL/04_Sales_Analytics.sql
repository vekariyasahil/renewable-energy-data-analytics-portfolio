USE pahal_sales;

-- 01. Sales Table Record Count

SELECT 'dim_branch' AS table_name, COUNT(*) AS total_records FROM dim_branch
UNION ALL
SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL
SELECT 'dim_distributor', COUNT(*) FROM dim_distributor
UNION ALL
SELECT 'dim_geography', COUNT(*) FROM dim_geography
UNION ALL
SELECT 'dim_product', COUNT(*) FROM dim_product
UNION ALL
SELECT 'dim_salesperson', COUNT(*) FROM dim_salesperson
UNION ALL
SELECT 'fact_sales', COUNT(*) FROM fact_sales
UNION ALL
SELECT 'fact_sales_target', COUNT(*) FROM fact_sales_target;

USE pahal_sales;

DESCRIBE fact_sales;


USE pahal_sales;

-- 01. Overall Sales Performance Analysis

SELECT
    COUNT(*) AS total_sales_records,
    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS total_sales_volume_mw,

    ROUND(SUM(Gross_Revenue_INR), 2) AS gross_revenue_inr,

    ROUND(SUM(Discount_INR), 2) AS total_discount_inr,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Product_Cost_INR), 2) AS total_product_cost_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS total_gross_profit_inr,

    ROUND(SUM(Collection_Amount_INR), 2) AS total_collection_inr,

    ROUND(SUM(Pending_Amount_INR), 2) AS total_pending_amount_inr

FROM fact_sales;

-- Query 02 – Monthly Sales Performance Analysis

USE pahal_sales;

-- 02. Monthly Sales Performance Analysis

SELECT
    YEAR(Order_Date) AS sales_year,
    MONTH(Order_Date) AS month_number,
    DATE_FORMAT(Order_Date, '%b') AS month_name,

    COUNT(*) AS total_sales_records,
    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(SUM(Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales

GROUP BY
    YEAR(Order_Date),
    MONTH(Order_Date),
    DATE_FORMAT(Order_Date, '%b')

ORDER BY
    sales_year,
    month_number;
    
    
    USE pahal_sales;

-- 03. Year-wise Sales Performance Analysis

SELECT
    YEAR(Order_Date) AS sales_year,

    COUNT(*) AS total_sales_records,

    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Gross_Revenue_INR), 2) AS gross_revenue_inr,

    ROUND(SUM(Discount_INR), 2) AS total_discount_inr,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Product_Cost_INR), 2) AS product_cost_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct

FROM fact_sales

GROUP BY YEAR(Order_Date)

ORDER BY sales_year;

USE pahal_sales;

-- 04. Product-wise Sales Performance Analysis

SELECT
    p.Product_ID,
    p.Product_Name,

    COUNT(f.Sales_ID) AS total_sales_records,

    COUNT(DISTINCT f.Order_ID) AS total_orders,

    ROUND(SUM(f.Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(f.Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(f.Product_Cost_INR), 2) AS product_cost_inr,

    ROUND(SUM(f.Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(f.Gross_Profit_INR) /
        NULLIF(SUM(f.Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct

FROM fact_sales f

LEFT JOIN dim_product p
    ON f.Product_ID = p.Product_ID

GROUP BY
    p.Product_ID,
    p.Product_Name

ORDER BY net_revenue_inr DESC;

USE pahal_sales;

-- 05. Sales Channel Performance Analysis

SELECT
    Sales_Channel,

    COUNT(*) AS total_sales_records,

    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct,

    ROUND(SUM(Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales

GROUP BY Sales_Channel

ORDER BY net_revenue_inr DESC;

USE pahal_sales;

-- 06. State-wise Sales Performance Analysis

SELECT
    State,

    COUNT(*) AS total_sales_records,

    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct,

    ROUND(SUM(Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales

GROUP BY State

ORDER BY net_revenue_inr DESC;

USE pahal_sales;

-- 07. City-wise Sales Performance Analysis

SELECT
    Country,
    State,
    City,

    COUNT(*) AS total_sales_records,

    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct,

    ROUND(SUM(Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales

GROUP BY
    Country,
    State,
    City

ORDER BY net_revenue_inr DESC;


USE pahal_sales;

-- 08. Distributor-wise Sales Performance Analysis

SELECT
    d.Distributor_ID,
    d.Distributor_Name,

    COUNT(f.Sales_ID) AS total_sales_records,

    COUNT(DISTINCT f.Order_ID) AS total_orders,

    ROUND(SUM(f.Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(f.Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(f.Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(f.Gross_Profit_INR) /
        NULLIF(SUM(f.Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct,

    ROUND(SUM(f.Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(f.Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales f

LEFT JOIN dim_distributor d
    ON f.Distributor_ID = d.Distributor_ID

GROUP BY
    d.Distributor_ID,
    d.Distributor_Name

ORDER BY net_revenue_inr DESC;

USE pahal_sales;

-- 09. Branch-wise Sales Performance Analysis

SELECT
    b.Branch_ID,
    b.Branch_Name,

    COUNT(f.Sales_ID) AS total_sales_records,
    COUNT(DISTINCT f.Order_ID) AS total_orders,

    ROUND(SUM(f.Order_Qty_MW), 3) AS sales_volume_mw,
    ROUND(SUM(f.Net_Revenue_INR), 2) AS net_revenue_inr,
    ROUND(SUM(f.Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(f.Gross_Profit_INR) /
        NULLIF(SUM(f.Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct,

    ROUND(SUM(f.Collection_Amount_INR), 2) AS collection_inr,
    ROUND(SUM(f.Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales f

LEFT JOIN dim_branch b
    ON f.Branch_ID = b.Branch_ID

GROUP BY
    b.Branch_ID,
    b.Branch_Name

ORDER BY net_revenue_inr DESC;

USE pahal_sales;

-- 10. Salesperson-wise Sales Performance Analysis

SELECT
    s.Salesperson_ID,
    s.Salesperson_Name,

    COUNT(f.Sales_ID) AS total_sales_records,
    COUNT(DISTINCT f.Order_ID) AS total_orders,

    ROUND(SUM(f.Order_Qty_MW), 3) AS sales_volume_mw,
    ROUND(SUM(f.Net_Revenue_INR), 2) AS net_revenue_inr,
    ROUND(SUM(f.Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(f.Gross_Profit_INR) /
        NULLIF(SUM(f.Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct,

    ROUND(SUM(f.Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(f.Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales f

LEFT JOIN dim_salesperson s
    ON f.Salesperson_ID = s.Salesperson_ID

GROUP BY
    s.Salesperson_ID,
    s.Salesperson_Name

ORDER BY net_revenue_inr DESC;

USE pahal_sales;

-- 11. Product-wise Sales Performance Analysis

SELECT
    p.Product_ID,
    p.Product_Name,

    COUNT(f.Sales_ID) AS total_sales_records,
    COUNT(DISTINCT f.Order_ID) AS total_orders,

    ROUND(SUM(f.Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(f.Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(f.Product_Cost_INR), 2) AS product_cost_inr,

    ROUND(SUM(f.Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(f.Gross_Profit_INR) /
        NULLIF(SUM(f.Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct

FROM fact_sales f

LEFT JOIN dim_product p
    ON f.Product_ID = p.Product_ID

GROUP BY
    p.Product_ID,
    p.Product_Name

ORDER BY net_revenue_inr DESC; 

USE pahal_sales;

-- 12. Sales Channel-wise Performance Analysis

SELECT
    Sales_Channel,

    COUNT(Sales_ID) AS total_sales_records,

    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct,

    ROUND(SUM(Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales

GROUP BY Sales_Channel

ORDER BY net_revenue_inr DESC;

USE pahal_sales;

-- 13. Payment Status-wise Sales Analysis

SELECT
    Payment_Status,

    COUNT(Sales_ID) AS total_sales_records,

    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(Pending_Amount_INR), 2) AS pending_amount_inr,

    ROUND(
        SUM(Collection_Amount_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100, 2
    ) AS collection_rate_pct

FROM fact_sales

GROUP BY Payment_Status

ORDER BY net_revenue_inr DESC;


USE pahal_sales;

-- 14. Order Status-wise Sales Analysis

SELECT
    Order_Status,

    COUNT(Sales_ID) AS total_sales_records,

    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100, 2
    ) AS gross_margin_pct,

    ROUND(SUM(Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales

GROUP BY Order_Status

ORDER BY net_revenue_inr DESC;


USE pahal_sales;

-- 15. Monthly Sales Growth Analysis

SELECT
    YEAR(Order_Date) AS sales_year,
    MONTH(Order_Date) AS month_number,
    MONTHNAME(Order_Date) AS month_name,

    ROUND(SUM(Net_Revenue_INR), 2) AS monthly_revenue_inr,

    ROUND(
        LAG(SUM(Net_Revenue_INR)) OVER (
            ORDER BY YEAR(Order_Date), MONTH(Order_Date)
        ), 2
    ) AS previous_month_revenue_inr,

    ROUND(
        (
            SUM(Net_Revenue_INR) -
            LAG(SUM(Net_Revenue_INR)) OVER (
                ORDER BY YEAR(Order_Date), MONTH(Order_Date)
            )
        ) /
        NULLIF(
            LAG(SUM(Net_Revenue_INR)) OVER (
                ORDER BY YEAR(Order_Date), MONTH(Order_Date)
            ), 0
        ) * 100, 2
    ) AS mom_growth_pct

FROM fact_sales

GROUP BY
    YEAR(Order_Date),
    MONTH(Order_Date),
    MONTHNAME(Order_Date)

ORDER BY sales_year, month_number; 

USE pahal_sales;

-- 16. Quarterly Sales Performance Analysis

USE pahal_sales;

-- 16. Quarterly Sales Performance Analysis

SELECT
    YEAR(Order_Date) AS sales_year,

    QUARTER(Order_Date) AS quarter_number,

    CONCAT('Q', QUARTER(Order_Date)) AS quarter_name,

    COUNT(Sales_ID) AS total_sales_records,

    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100,
        2
    ) AS gross_margin_pct,

    ROUND(SUM(Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(Pending_Amount_INR), 2) AS pending_amount_inr

FROM fact_sales

GROUP BY
    YEAR(Order_Date),
    QUARTER(Order_Date),
    CONCAT('Q', QUARTER(Order_Date))

ORDER BY
    sales_year,
    quarter_number;
    
    
    
    USE pahal_sales;

-- 17. Year-over-Year Sales Growth Analysis

WITH yearly_sales AS (
    SELECT
        YEAR(Order_Date) AS sales_year,
        ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,
        ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,
        COUNT(Sales_ID) AS total_sales_records
    FROM fact_sales
    GROUP BY YEAR(Order_Date)
),

sales_comparison AS (
    SELECT
        sales_year,
        net_revenue_inr,
        sales_volume_mw,
        total_sales_records,

        LAG(net_revenue_inr) OVER (
            ORDER BY sales_year
        ) AS previous_year_revenue,

        LAG(sales_volume_mw) OVER (
            ORDER BY sales_year
        ) AS previous_year_volume

    FROM yearly_sales
)

SELECT
    sales_year,
    total_sales_records,
    net_revenue_inr,
    previous_year_revenue,

    ROUND(
        (net_revenue_inr - previous_year_revenue)
        / NULLIF(previous_year_revenue, 0) * 100,
        2
    ) AS revenue_growth_pct,

    sales_volume_mw,
    previous_year_volume,

    ROUND(
        (sales_volume_mw - previous_year_volume)
        / NULLIF(previous_year_volume, 0) * 100,
        2
    ) AS volume_growth_pct

FROM sales_comparison
ORDER BY sales_year; 


USE pahal_sales;

DESCRIBE fact_sales_target;


USE pahal_sales;

-- 18. Sales Target vs Actual Performance

WITH actual_sales AS (
    SELECT
        DATE_SUB(
            Order_Date,
            INTERVAL DAYOFMONTH(Order_Date) - 1 DAY
        ) AS Month_Start,
        Branch_ID,
        Geography_ID,

        ROUND(SUM(Order_Qty_MW), 3) AS Actual_Sales_MW,
        ROUND(SUM(Net_Revenue_INR), 2) AS Actual_Revenue_INR

    FROM fact_sales
    GROUP BY
        DATE_SUB(
            Order_Date,
            INTERVAL DAYOFMONTH(Order_Date) - 1 DAY
        ),
        Branch_ID,
        Geography_ID
),

sales_targets AS (
    SELECT
        Month_Start,
        Branch_ID,
        Geography_ID,
        SUM(Sales_Target_MW) AS Sales_Target_MW,
        SUM(Revenue_Target_INR) AS Revenue_Target_INR
    FROM fact_sales_target
    GROUP BY
        Month_Start,
        Branch_ID,
        Geography_ID
)

SELECT
    t.Month_Start,
    t.Branch_ID,
    t.Geography_ID,

    ROUND(t.Sales_Target_MW, 3) AS Sales_Target_MW,
    ROUND(COALESCE(a.Actual_Sales_MW, 0), 3) AS Actual_Sales_MW,

    ROUND(
        COALESCE(a.Actual_Sales_MW, 0) - t.Sales_Target_MW,
        3
    ) AS Sales_Variance_MW,

    ROUND(
        COALESCE(a.Actual_Sales_MW, 0)
        / NULLIF(t.Sales_Target_MW, 0) * 100,
        2
    ) AS Sales_Target_Achievement_Pct,

    ROUND(t.Revenue_Target_INR, 2) AS Revenue_Target_INR,
    ROUND(COALESCE(a.Actual_Revenue_INR, 0), 2) AS Actual_Revenue_INR,

    ROUND(
        COALESCE(a.Actual_Revenue_INR, 0) - t.Revenue_Target_INR,
        2
    ) AS Revenue_Variance_INR,

    ROUND(
        COALESCE(a.Actual_Revenue_INR, 0)
        / NULLIF(t.Revenue_Target_INR, 0) * 100,
        2
    ) AS Revenue_Target_Achievement_Pct

FROM sales_targets t

LEFT JOIN actual_sales a
    ON t.Month_Start = a.Month_Start
    AND t.Branch_ID = a.Branch_ID
    AND t.Geography_ID = a.Geography_ID

ORDER BY
    t.Month_Start,
    t.Branch_ID;  
    
    
    
 --   Query 19 – Sales Conversion Funnel Analysis
 
 USE pahal_sales;

-- 19. Sales Conversion Funnel Analysis

SELECT
    SUM(Leads) AS total_leads,
    SUM(Qualified_Leads) AS qualified_leads,
    SUM(Quotations) AS total_quotations,
    SUM(Orders_Won) AS orders_won,

    ROUND(
        SUM(Qualified_Leads) / NULLIF(SUM(Leads), 0) * 100,
        2
    ) AS lead_qualification_rate_pct,

    ROUND(
        SUM(Quotations) / NULLIF(SUM(Qualified_Leads), 0) * 100,
        2
    ) AS quotation_conversion_rate_pct,

    ROUND(
        SUM(Orders_Won) / NULLIF(SUM(Quotations), 0) * 100,
        2
    ) AS quotation_to_order_rate_pct,

    ROUND(
        SUM(Orders_Won) / NULLIF(SUM(Leads), 0) * 100,
        2
    ) AS overall_lead_conversion_rate_pct

FROM fact_sales_target; 


USE pahal_sales;

-- 20. Branch-wise Sales Conversion Analysis

SELECT
    Branch_ID,

    SUM(Leads) AS total_leads,
    SUM(Qualified_Leads) AS qualified_leads,
    SUM(Quotations) AS total_quotations,
    SUM(Orders_Won) AS orders_won,

    ROUND(
        SUM(Qualified_Leads) /
        NULLIF(SUM(Leads), 0) * 100,
        2
    ) AS lead_qualification_pct,

    ROUND(
        SUM(Orders_Won) /
        NULLIF(SUM(Leads), 0) * 100,
        2
    ) AS overall_conversion_pct

FROM fact_sales_target

GROUP BY Branch_ID

ORDER BY overall_conversion_pct DESC;



USE pahal_sales;

-- 21. Geography-wise Sales Conversion Analysis

SELECT
    Geography_ID,

    SUM(Leads) AS total_leads,
    SUM(Qualified_Leads) AS qualified_leads,
    SUM(Quotations) AS total_quotations,
    SUM(Orders_Won) AS orders_won,

    ROUND(
        SUM(Qualified_Leads) /
        NULLIF(SUM(Leads), 0) * 100,
        2
    ) AS lead_qualification_pct,

    ROUND(
        SUM(Quotations) /
        NULLIF(SUM(Qualified_Leads), 0) * 100,
        2
    ) AS quotation_conversion_pct,

    ROUND(
        SUM(Orders_Won) /
        NULLIF(SUM(Leads), 0) * 100,
        2
    ) AS overall_conversion_pct

FROM fact_sales_target

GROUP BY Geography_ID

ORDER BY overall_conversion_pct DESC;



USE pahal_sales;

-- 22. Monthly Sales Target Achievement Trend

SELECT
    YEAR(t.Month_Start) AS sales_year,
    MONTH(t.Month_Start) AS month_number,
    MONTHNAME(t.Month_Start) AS month_name,

    ROUND(SUM(t.Sales_Target_MW), 3) AS sales_target_mw,
    ROUND(SUM(COALESCE(a.actual_sales_mw, 0)), 3) AS actual_sales_mw,

    ROUND(
        SUM(COALESCE(a.actual_sales_mw, 0))
        - SUM(t.Sales_Target_MW),
        3
    ) AS sales_variance_mw,

    ROUND(
        SUM(COALESCE(a.actual_sales_mw, 0))
        / NULLIF(SUM(t.Sales_Target_MW), 0) * 100,
        2
    ) AS target_achievement_pct

FROM fact_sales_target t

LEFT JOIN (
    SELECT
        DATE_FORMAT(Order_Date, '%Y-%m-01') AS Month_Start,
        Branch_ID,
        Geography_ID,
        SUM(Order_Qty_MW) AS actual_sales_mw
    FROM fact_sales
    GROUP BY
        DATE_FORMAT(Order_Date, '%Y-%m-01'),
        Branch_ID,
        Geography_ID
) a
    ON t.Month_Start = a.Month_Start
    AND t.Branch_ID = a.Branch_ID
    AND t.Geography_ID = a.Geography_ID

GROUP BY
    YEAR(t.Month_Start),
    MONTH(t.Month_Start),
    MONTHNAME(t.Month_Start)

ORDER BY
    sales_year,
    month_number;
    
    
    
    USE pahal_sales;

-- 22. Corrected Monthly Sales Target Achievement

WITH monthly_target AS (
    SELECT
        DATE_FORMAT(Month_Start, '%Y-%m-01') AS month_start,
        SUM(Sales_Target_MW) AS sales_target_mw
    FROM fact_sales_target
    GROUP BY DATE_FORMAT(Month_Start, '%Y-%m-01')
),

monthly_actual AS (
    SELECT
        DATE_FORMAT(Order_Date, '%Y-%m-01') AS month_start,
        SUM(Order_Qty_MW) AS actual_sales_mw
    FROM fact_sales
    GROUP BY DATE_FORMAT(Order_Date, '%Y-%m-01')
)

SELECT
    YEAR(t.month_start) AS sales_year,
    MONTH(t.month_start) AS month_number,
    MONTHNAME(t.month_start) AS month_name,

    ROUND(t.sales_target_mw, 3) AS sales_target_mw,
    ROUND(COALESCE(a.actual_sales_mw, 0), 3) AS actual_sales_mw,

    ROUND(
        COALESCE(a.actual_sales_mw, 0) - t.sales_target_mw,
        3
    ) AS sales_variance_mw,

    ROUND(
        COALESCE(a.actual_sales_mw, 0)
        / NULLIF(t.sales_target_mw, 0) * 100,
        2
    ) AS target_achievement_pct

FROM monthly_target t
LEFT JOIN monthly_actual a
    ON t.month_start = a.month_start

ORDER BY
    sales_year,
    month_number;
    
    
    
    USE pahal_sales;

-- 23. Monthly Revenue Target vs Actual Analysis

WITH monthly_target AS (
    SELECT
        DATE_FORMAT(Month_Start, '%Y-%m-01') AS month_start,
        SUM(Revenue_Target_INR) AS revenue_target_inr
    FROM fact_sales_target
    GROUP BY DATE_FORMAT(Month_Start, '%Y-%m-01')
),

monthly_actual AS (
    SELECT
        DATE_FORMAT(Order_Date, '%Y-%m-01') AS month_start,
        SUM(Net_Revenue_INR) AS actual_revenue_inr
    FROM fact_sales
    GROUP BY DATE_FORMAT(Order_Date, '%Y-%m-01')
)

SELECT
    YEAR(t.month_start) AS sales_year,
    MONTH(t.month_start) AS month_number,
    MONTHNAME(t.month_start) AS month_name,

    ROUND(t.revenue_target_inr, 2) AS revenue_target_inr,

    ROUND(
        COALESCE(a.actual_revenue_inr, 0), 2
    ) AS actual_revenue_inr,

    ROUND(
        COALESCE(a.actual_revenue_inr, 0)
        - t.revenue_target_inr,
        2
    ) AS revenue_variance_inr,

    ROUND(
        COALESCE(a.actual_revenue_inr, 0)
        / NULLIF(t.revenue_target_inr, 0) * 100,
        2
    ) AS revenue_achievement_pct

FROM monthly_target t

LEFT JOIN monthly_actual a
    ON t.month_start = a.month_start

ORDER BY
    sales_year,
    month_number;
    
    
    USE pahal_sales;

-- 24. Quarterly Revenue Performance Analysis

USE pahal_sales;

SELECT
    YEAR(Order_Date) AS sales_year,

    QUARTER(Order_Date) AS quarter_number,

    CONCAT('Q', QUARTER(Order_Date)) AS quarter_name,

    COUNT(Sales_ID) AS total_sales_records,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Product_Cost_INR), 2) AS product_cost_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100,
        2
    ) AS gross_margin_pct

FROM fact_sales

GROUP BY
    YEAR(Order_Date),
    QUARTER(Order_Date),
    CONCAT('Q', QUARTER(Order_Date))

ORDER BY
    sales_year,
    quarter_number; 
    
    -- Query 25 – Quarterly Revenue Growth Analysis
    
    USE pahal_sales;

WITH quarterly_revenue AS (
    SELECT
        YEAR(Order_Date) AS sales_year,
        QUARTER(Order_Date) AS quarter_number,
        ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr
    FROM fact_sales
    GROUP BY
        YEAR(Order_Date),
        QUARTER(Order_Date)
),

quarterly_comparison AS (
    SELECT
        sales_year,
        quarter_number,
        net_revenue_inr,

        LAG(net_revenue_inr) OVER (
            ORDER BY sales_year, quarter_number
        ) AS previous_quarter_revenue

    FROM quarterly_revenue
)

SELECT
    sales_year,
    quarter_number,
    CONCAT('Q', quarter_number) AS quarter_name,
    net_revenue_inr,
    previous_quarter_revenue,

    ROUND(
        (net_revenue_inr - previous_quarter_revenue) /
        NULLIF(previous_quarter_revenue, 0) * 100,
        2
    ) AS quarterly_growth_pct

FROM quarterly_comparison
ORDER BY sales_year, quarter_number;



-- Query 26 – Year-wise Quarterly Revenue Comparison

USE pahal_sales;

SELECT
    YEAR(Order_Date) AS sales_year,

    QUARTER(Order_Date) AS quarter_number,

    CONCAT('Q', QUARTER(Order_Date)) AS quarter_name,

    COUNT(Sales_ID) AS total_sales_records,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100,
        2
    ) AS gross_margin_pct

FROM fact_sales

GROUP BY
    YEAR(Order_Date),
    QUARTER(Order_Date),
    CONCAT('Q', QUARTER(Order_Date))

ORDER BY
    sales_year,
    quarter_number;
    
  --  Query 27 – Quarterly Sales Volume Analysis
  
  USE pahal_sales;

SELECT
    YEAR(Order_Date) AS sales_year,

    QUARTER(Order_Date) AS quarter_number,

    CONCAT('Q', QUARTER(Order_Date)) AS quarter_name,

    COUNT(DISTINCT Order_ID) AS total_orders,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(AVG(Order_Qty_MW), 4) AS average_order_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr

FROM fact_sales

GROUP BY
    YEAR(Order_Date),
    QUARTER(Order_Date),
    CONCAT('Q', QUARTER(Order_Date))

ORDER BY
    sales_year,
    quarter_number;
    
    --  Query 28 – Quarterly Collection & Outstanding Analysis
    
    USE pahal_sales;

SELECT
    YEAR(Order_Date) AS sales_year,

    QUARTER(Order_Date) AS quarter_number,

    CONCAT('Q', QUARTER(Order_Date)) AS quarter_name,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Collection_Amount_INR), 2) AS collection_inr,

    ROUND(SUM(Pending_Amount_INR), 2) AS pending_amount_inr,

    ROUND(
        SUM(Collection_Amount_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100,
        2
    ) AS collection_rate_pct

FROM fact_sales

GROUP BY
    YEAR(Order_Date),
    QUARTER(Order_Date),
    CONCAT('Q', QUARTER(Order_Date))

ORDER BY
    sales_year,
    quarter_number;
    
    
    -- Query 29 – Quarterly Sales Channel Performance
    
    USE pahal_sales;

SELECT
    YEAR(Order_Date) AS sales_year,

    QUARTER(Order_Date) AS quarter_number,

    CONCAT('Q', QUARTER(Order_Date)) AS quarter_name,

    Sales_Channel,

    COUNT(Sales_ID) AS total_sales_records,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100,
        2
    ) AS gross_margin_pct

FROM fact_sales

GROUP BY
    YEAR(Order_Date),
    QUARTER(Order_Date),
    CONCAT('Q', QUARTER(Order_Date)),
    Sales_Channel

ORDER BY
    sales_year,
    quarter_number,
    net_revenue_inr DESC;
    
    
  --  Query 30 – Year-wise Sales Channel Performance
  
  USE pahal_sales;

SELECT
    YEAR(Order_Date) AS sales_year,

    Sales_Channel,

    COUNT(Sales_ID) AS total_sales_records,

    ROUND(SUM(Order_Qty_MW), 3) AS sales_volume_mw,

    ROUND(SUM(Net_Revenue_INR), 2) AS net_revenue_inr,

    ROUND(SUM(Gross_Profit_INR), 2) AS gross_profit_inr,

    ROUND(
        SUM(Gross_Profit_INR) /
        NULLIF(SUM(Net_Revenue_INR), 0) * 100,
        2
    ) AS gross_margin_pct

FROM fact_sales

GROUP BY
    YEAR(Order_Date),
    Sales_Channel

ORDER BY
    sales_year,
    net_revenue_inr DESC;
    
    --  Query 31 – Year-wise Sales Channel Revenue Growth %
    
    USE pahal_sales;

WITH channel_revenue AS (
    SELECT
        YEAR(Order_Date) AS sales_year,
        Sales_Channel,
        SUM(Net_Revenue_INR) AS net_revenue_inr
    FROM fact_sales
    GROUP BY
        YEAR(Order_Date),
        Sales_Channel
),

channel_comparison AS (
    SELECT
        Sales_Channel,

        MAX(CASE
            WHEN sales_year = 2024
            THEN net_revenue_inr
        END) AS revenue_2024,

        MAX(CASE
            WHEN sales_year = 2025
            THEN net_revenue_inr
        END) AS revenue_2025

    FROM channel_revenue
    GROUP BY Sales_Channel
)

SELECT
    Sales_Channel,

    ROUND(revenue_2024, 2) AS revenue_2024_inr,

    ROUND(revenue_2025, 2) AS revenue_2025_inr,

    ROUND(
        revenue_2025 - revenue_2024,
        2
    ) AS revenue_difference_inr,

    ROUND(
        (revenue_2025 - revenue_2024) /
        NULLIF(revenue_2024, 0) * 100,
        2
    ) AS revenue_growth_pct

FROM channel_comparison

ORDER BY revenue_growth_pct DESC;

-- Query 32 – Sales Channel-wise Gross Profit Growth Analysis

USE pahal_sales;

WITH channel_profit AS (
    SELECT
        YEAR(Order_Date) AS sales_year,
        Sales_Channel,
        SUM(Gross_Profit_INR) AS gross_profit_inr
    FROM fact_sales
    GROUP BY
        YEAR(Order_Date),
        Sales_Channel
),

profit_comparison AS (
    SELECT
        Sales_Channel,

        MAX(CASE
            WHEN sales_year = 2024
            THEN gross_profit_inr
        END) AS profit_2024,

        MAX(CASE
            WHEN sales_year = 2025
            THEN gross_profit_inr
        END) AS profit_2025

    FROM channel_profit
    GROUP BY Sales_Channel
)

SELECT
    Sales_Channel,

    ROUND(profit_2024, 2) AS gross_profit_2024_inr,

    ROUND(profit_2025, 2) AS gross_profit_2025_inr,

    ROUND(
        profit_2025 - profit_2024,
        2
    ) AS profit_difference_inr,

    ROUND(
        (profit_2025 - profit_2024) /
        NULLIF(profit_2024, 0) * 100,
        2
    ) AS profit_growth_pct

FROM profit_comparison

ORDER BY profit_growth_pct DESC;  