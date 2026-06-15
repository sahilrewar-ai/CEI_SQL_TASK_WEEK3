USE sales_analytics;


DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;

-- Customers Table
CREATE TABLE customers AS
SELECT DISTINCT
    `Customer ID` AS customer_id,
    `Customer Name` AS customer_name,
    Segment AS segment,
    Country AS country,
    City AS city,
    State AS state,
    `Postal Code` AS postal_code,
    Region AS region
FROM superstore_raw;

-- Orders Table
CREATE TABLE orders AS
SELECT
    `Order ID` AS order_id,
    `Order Date` AS order_date,
    `Ship Date` AS ship_date,
    `Ship Mode` AS ship_mode,
    `Customer ID` AS customer_id,
    Sales AS sales,
    Quantity AS quantity,
    Discount AS discount,
    Profit AS profit
FROM superstore_raw;

-- Products Table
CREATE TABLE products AS
SELECT DISTINCT
    `Product ID` AS product_id,
    Category AS category,
    `Sub-Category` AS sub_category,
    `Product Name` AS product_name
FROM superstore_raw;

SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM products;


-- Write and execute SQL queries for each of the following: 

-- 1.Find all orders where sales are greater than the average sales. (Subquery)
SELECT *
FROM orders
WHERE sales >
(
    SELECT AVG(sales)
    FROM orders
);


-- 2.Find the highest sales order for each customer. (Subquery) 
SELECT *
FROM orders o
WHERE sales =
(
    SELECT MAX(sales)
    FROM orders
    WHERE customer_id = o.customer_id
);


-- 3.Calculate total sales for each customer. (CTE)
WITH customer_sales AS
(
    SELECT
        customer_id,
        SUM(sales) AS total_sales
    FROM orders
    GROUP BY customer_id
)
SELECT *
FROM customer_sales
ORDER BY total_sales DESC;

-- 4.Find customers whose total sales are above average. (CTE + Subquery)
SELECT
    customer_id,
    sales,
    ROW_NUMBER() OVER
    (
        PARTITION BY customer_id
        ORDER BY sales DESC
    ) AS row_num
FROM orders;

-- 5.Rank all customers based on total sales. (Window Function)
SELECT
    customer_id,
    sales,
    RANK() OVER
    (
        ORDER BY sales DESC
    ) AS sales_rank
FROM orders;


-- 6.Assign row numbers to each order within a customer. (Window Function + PARTITION BY) 
SELECT *
FROM
(
    SELECT *,
           RANK() OVER (ORDER BY sales DESC) AS rnk
    FROM orders
) t
WHERE rnk <= 10;


-- 7. Display top 3 customers based on total sales. (Window Function) 
WITH customer_sales AS (
    SELECT
        customer_id,
        SUM(sales) AS total_sales
    FROM orders
    GROUP BY customer_id
)
SELECT *
FROM (
    SELECT
        customer_id,
        total_sales,
        RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
    FROM customer_sales
) t
WHERE sales_rank <= 3;

-- Final Combined Query 
-- Write one final query that shows: 
-- Customer Name  
-- Total Sales  
-- Rank  
WITH customer_sales AS (
    SELECT
        c.customer_name,
        SUM(o.sales) AS total_sales
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_name
    
    -- Mini Project: Customer Sales Insights 
-- Answer the following using SQL: 

-- 1.Who are the top 5 customers? 
WITH customer_sales AS (
    SELECT
        c.customer_name,
        SUM(o.sales) AS total_sales
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_name
)
SELECT *
FROM (
    SELECT
        customer_name,
        total_sales,
        RANK() OVER (ORDER BY total_sales DESC) AS rnk
    FROM customer_sales
) t
WHERE rnk <= 5;


-- 2. Who are the bottom 5 customers? 
WITH customer_sales AS (
    SELECT
        c.customer_name,
        SUM(o.sales) AS total_sales
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_name
)
SELECT *
FROM (
    SELECT
        customer_name,
        total_sales,
        ROW_NUMBER() OVER (ORDER BY total_sales ASC) AS rn
    FROM customer_sales
) t
WHERE rn <= 5;

-- 3. Which customers made only one order? 
SELECT
    c.customer_name,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT o.order_id) = 1;

-- 4. Which customers have above-average sales? 
WITH customer_sales AS (
    SELECT
        c.customer_name,
        SUM(o.sales) AS total_sales
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT
    customer_name,
    total_sales
FROM customer_sales
WHERE total_sales >
(
    SELECT AVG(total_sales)
    FROM customer_sales
);

-- 5.What is the highest order value per customer? 
SELECT
    customer_name,
    sales AS highest_order_value
FROM (
    SELECT
        c.customer_name,
        o.sales,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_id
            ORDER BY o.sales DESC
        ) AS rn
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
) t
WHERE rn = 1;


)

