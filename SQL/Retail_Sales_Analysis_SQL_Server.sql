/*
===============================================================================
PROJECT  : Retail Sales Analysis Using Microsoft SQL Server
PURPOSE  : Clean, validate, explore, and analyse retail transaction data.
TOOLS    : Microsoft SQL Server (T-SQL)
SCOPE    : Data validation, exploratory analysis, and 25 business questions.

EXECUTION NOTES
1. Run this script in SQL Server Management Studio (SSMS).
2. The script creates and selects the project database.
3. Create/import the `retail_sales` data after the table is created and
   before running the Data Quality Checks section.
4. Run the analysis queries section by section.

DATA NOTE
This script defines the table structure but does not include source data or
an INSERT/BULK INSERT statement. Results depend on the dataset imported into
dbo.retail_sales.

===============================================================================
*/

-- SQL Retail Sales Analysis - P2

-- ============================================================================
-- CREATING THE DATABASE
-- ============================================================================

CREATE DATABASE sql_project_p2;
GO

USE sql_project_p2;
GO

-- ============================================================================
-- CREATING THE TABLE
-- ============================================================================

CREATE TABLE dbo.retail_sales
(
    transaction_id INT PRIMARY KEY,
    sale_date DATE,
    sale_time TIME,
    customer_id INT,
    gender VARCHAR(20),
    age INT,
    category VARCHAR(50),
    quantity INT,
    price_per_unit DECIMAL(10,2),
    cogs DECIMAL(10,2),
    total_sale DECIMAL(10,2)
);

-- ============================================================================
-- DATA CLEANING & VALIDATION
-- ============================================================================

-- 1. Checking total records

SELECT COUNT(*) AS total_records
FROM dbo.retail_sales;

-- 2. Checking missing values

SELECT *
FROM dbo.retail_sales
WHERE sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR age IS NULL
   OR category IS NULL
   OR quantity IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;

-- 3. Checking duplicate transactions

SELECT transaction_id, COUNT(*) AS duplicate_count
FROM dbo.retail_sales
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- 4. Checking invalid values

SELECT *
FROM dbo.retail_sales
WHERE quantity <= 0
   OR price_per_unit < 0
   OR cogs < 0
   OR total_sale < 0;

-- 5. Validate total sales calculations

SELECT *
FROM dbo.retail_sales
WHERE ABS(total_sale - (quantity * price_per_unit)) > 0.01;

-- ============================================================================
-- EXPLORATORY DATA ANALYSIS (EDA)
-- ============================================================================

 -- 1. Total number of transactions
 SELECT COUNT(*) AS total_transactions
 FROM dbo.retail_sales;

 -- 2. Number of unique customers
 SELECT COUNT(DISTINCT customer_id) AS unique_customers
 FROM dbo.retail_sales;

 -- 3. Available product categories
 SELECT DISTINCT category
 FROM dbo.retail_sales;

 -- 4. Date range of sales
 SELECT
    MIN(sale_date) AS first_sale_date,
    MAX(sale_date) AS last_sale_date
 FROM dbo.retail_sales;

 -- 5. Total revenue
 SELECT SUM(total_sale) AS total_revenue
 FROM dbo.retail_sales;

-- ============================================================================
-- BUSINESS ANALYSIS – 25 SQL QUESTIONS
-- ============================================================================

-- Q1. Retrieve all sales made on 5 November 2022.

SELECT *
FROM dbo.retail_sales
WHERE sale_date = '2022-11-05';

-- Q2. Find all Clothing transactions where quantity was greater than 10 during November 2022.

SELECT *
FROM dbo.retail_sales
WHERE category = 'Clothing'
  AND quantity > 10
  AND sale_date >= '2022-11-01'
  AND sale_date < '2022-12-01';

-- Q3. Calculate total revenue and number of orders for each category.

SELECT
    category,
    SUM(total_sale) AS total_revenue,
    COUNT(*) AS total_orders
FROM dbo.retail_sales
GROUP BY category
ORDER BY total_revenue DESC;

-- Q4. Find the average age of customers purchasing Beauty products.

SELECT
    AVG(CAST(age AS DECIMAL(10,2))) AS average_customer_age
FROM dbo.retail_sales
WHERE category = 'Beauty';

-- Q5. Find all transactions where total sales exceeded ₹1,000.

SELECT *
FROM dbo.retail_sales
WHERE total_sale > 1000
ORDER BY total_sale DESC;

-- Q6. Calculate the number of transactions made by each gender across different categories.

SELECT
    gender,
    category,
    COUNT(*) AS total_transactions
FROM dbo.retail_sales
GROUP BY gender, category
ORDER BY category, gender;

-- Q7. Identify the best-selling month of each year based on total revenue.

WITH MonthlySales AS
(
    SELECT
        YEAR(sale_date) AS sales_year,
        MONTH(sale_date) AS sales_month,
        SUM(total_sale) AS monthly_revenue
    FROM dbo.retail_sales
    GROUP BY
        YEAR(sale_date),
        MONTH(sale_date)
),
RankedSales AS
(
    SELECT *,
        RANK() OVER
        (
            PARTITION BY sales_year
            ORDER BY monthly_revenue DESC
        ) AS sales_rank
    FROM MonthlySales
)
SELECT *
FROM RankedSales
WHERE sales_rank = 1
ORDER BY sales_year;

-- Q8. Find the top 5 customers based on total spending.

SELECT TOP 5
    customer_id,
    SUM(total_sale) AS total_spending
FROM dbo.retail_sales
GROUP BY customer_id
ORDER BY total_spending DESC;

-- Q9. Calculate the number of unique customers in each category.

SELECT
    category,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM dbo.retail_sales
GROUP BY category
ORDER BY unique_customers DESC;

-- Q10. Categorize sales into Morning, Afternoon and Evening shifts.

SELECT
    CASE
        WHEN DATEPART(HOUR, sale_time) < 12
            THEN 'Morning'

        WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17
            THEN 'Afternoon'

        ELSE 'Evening'
    END AS sales_shift,

    COUNT(*) AS total_orders

FROM dbo.retail_sales
GROUP BY
    CASE
        WHEN DATEPART(HOUR, sale_time) < 12
            THEN 'Morning'

        WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17
            THEN 'Afternoon'

        ELSE 'Evening'
    END
ORDER BY total_orders DESC;

-- Q11. Calculate total revenue, total cost and total profit.

SELECT
    SUM(total_sale) AS total_revenue,
    SUM(cogs) AS total_cost,
    SUM(total_sale - cogs) AS total_profit
FROM dbo.retail_sales;

-- Q12. Calculate profit generated by each product category.

SELECT
    category,
    SUM(total_sale - cogs) AS total_profit
FROM dbo.retail_sales
GROUP BY category
ORDER BY total_profit DESC;

-- Q13. Calculate profit margin percentage for each category.

SELECT
    category,
    SUM(total_sale) AS revenue,
    SUM(cogs) AS total_cost,

    ROUND(
        SUM(total_sale - cogs) * 100.0 /
        NULLIF(SUM(total_sale), 0),
        2
    ) AS profit_margin_percentage

FROM dbo.retail_sales
GROUP BY category
ORDER BY profit_margin_percentage DESC;

-- Q14. Analyse monthly revenue trends.

SELECT
    YEAR(sale_date) AS sales_year,
    MONTH(sale_date) AS sales_month,
    SUM(total_sale) AS monthly_revenue
FROM dbo.retail_sales
GROUP BY
    YEAR(sale_date),
    MONTH(sale_date)
ORDER BY sales_year, sales_month;

-- Q15. Identify repeat customers who made more than one purchase.

SELECT
    customer_id,
    COUNT(*) AS purchase_count,
    SUM(total_sale) AS total_spending
FROM dbo.retail_sales
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY purchase_count DESC;

-- Q16. Calculate the average order value (AOV) for each category.

SELECT
    category,
    COUNT(*) AS total_orders,
    AVG(total_sale) AS average_order_value
FROM dbo.retail_sales
GROUP BY category
ORDER BY average_order_value DESC;

-- Q17. Analyse revenue generated on different weekdays.

SELECT
    DATENAME(WEEKDAY, sale_date) AS weekday_name,
    SUM(total_sale) AS total_revenue,
    COUNT(*) AS total_orders
FROM dbo.retail_sales
GROUP BY
    DATEPART(WEEKDAY, sale_date),
    DATENAME(WEEKDAY, sale_date)
ORDER BY
    DATEPART(WEEKDAY, sale_date);

-- Q18. Analyse customer spending across different age groups.

SELECT
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 50 THEN '36-50'
        ELSE 'Above 50'
    END AS age_group,

    COUNT(*) AS total_transactions,
    SUM(total_sale) AS total_revenue

FROM dbo.retail_sales
GROUP BY
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 50 THEN '36-50'
        ELSE 'Above 50'
    END
ORDER BY total_revenue DESC;

-- Q19. Calculate each category's percentage contribution to total revenue.

SELECT
    category,
    SUM(total_sale) AS category_revenue,

    ROUND(
        SUM(total_sale) * 100.0 /
        NULLIF(SUM(SUM(total_sale)) OVER (), 0),
        2
    ) AS revenue_percentage

FROM dbo.retail_sales
GROUP BY category
ORDER BY revenue_percentage DESC;

-- Q20. Identify customers who purchased from multiple product categories.

SELECT
    customer_id,
    COUNT(DISTINCT category) AS categories_purchased
FROM dbo.retail_sales
GROUP BY customer_id
HAVING COUNT(DISTINCT category) > 1
ORDER BY categories_purchased DESC;

-- Q21. Calculate month-over-month revenue growth.

WITH MonthlyRevenue AS
(
    SELECT
        YEAR(sale_date) AS sales_year,
        MONTH(sale_date) AS sales_month,
        SUM(total_sale) AS monthly_revenue
    FROM dbo.retail_sales
    GROUP BY
        YEAR(sale_date),
        MONTH(sale_date)
),
RevenueComparison AS
(
    SELECT
        sales_year,
        sales_month,
        monthly_revenue,

        LAG(monthly_revenue) OVER
        (
            ORDER BY sales_year, sales_month
        ) AS previous_month_revenue

    FROM MonthlyRevenue
)
SELECT
    sales_year,
    sales_month,
    monthly_revenue,
    previous_month_revenue,

    ROUND(
        (monthly_revenue - previous_month_revenue) * 100.0 /
        NULLIF(previous_month_revenue, 0),
        2
    ) AS growth_percentage

FROM RevenueComparison
ORDER BY sales_year, sales_month;

-- Q22. Calculate total quantities sold for each category.

SELECT
    category,
    SUM(quantity) AS total_quantity_sold
FROM dbo.retail_sales
GROUP BY category
ORDER BY total_quantity_sold DESC;

-- Q23. Compare purchasing behaviour between male and female customers.

SELECT
    gender,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(total_sale) AS total_revenue,
    AVG(total_sale) AS average_transaction_value

FROM dbo.retail_sales
GROUP BY gender
ORDER BY total_revenue DESC;

-- Q24. Identify the highest-revenue transaction in each category.

WITH RankedTransactions AS
(
    SELECT
        transaction_id,
        category,
        customer_id,
        total_sale,

        RANK() OVER
        (
            PARTITION BY category
            ORDER BY total_sale DESC
        ) AS transaction_rank

    FROM dbo.retail_sales
)
SELECT *
FROM RankedTransactions
WHERE transaction_rank = 1
ORDER BY category;

-- Q25. Analyse revenue, orders and average order value across shopping shifts.

WITH ShiftAnalysis AS
(
    SELECT
        CASE
            WHEN DATEPART(HOUR, sale_time) < 12
                THEN 'Morning'

            WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17
                THEN 'Afternoon'

            ELSE 'Evening'
        END AS sales_shift,

        total_sale

    FROM dbo.retail_sales
)
SELECT
    sales_shift,
    COUNT(*) AS total_orders,
    SUM(total_sale) AS total_revenue,
    AVG(total_sale) AS average_order_value

FROM ShiftAnalysis
GROUP BY sales_shift
ORDER BY total_revenue DESC;
