-- =====================================
-- RETAIL SALES ANALYSIS USING SQL
-- Project: Retail Sales Analysis
-- Database: retail_project
-- =====================================

CREATE DATABASE IF NOT EXISTS retail_project;

USE retail_project;


-- =====================================
-- 1. CUSTOMERS TABLE
-- =====================================

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(50),
    age INT
);


-- =====================================
-- 2. PRODUCTS TABLE
-- =====================================

CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(50),
    price DECIMAL(10,2)
);


-- =====================================
-- 3. ORDERS TABLE
-- =====================================

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id)
    REFERENCES Customers(customer_id)
);


-- =====================================
-- 4. ORDER ITEMS TABLE
-- =====================================

CREATE TABLE Order_Items (
    item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id)
    REFERENCES Orders(order_id),
    FOREIGN KEY (product_id)
    REFERENCES Products(product_id)
);
-- =====================================
-- 5. INSERT CUSTOMER DATA
-- =====================================

INSERT INTO Customers VALUES
(1, 'Arun', 'Bangalore', 21),
(2, 'Rahul', 'Chennai', 23),
(3, 'Priya', 'Coimbatore', 22),
(4, 'Meena', 'Mysore', 24),
(5, 'Kiran', 'Chennai', 25);


-- =====================================
-- 6. INSERT PRODUCT DATA
-- =====================================

INSERT INTO Products VALUES
(101, 'Laptop', 'Electronics', 50000),
(102, 'Mouse', 'Electronics', 800),
(103, 'Keyboard', 'Electronics', 1500),
(104, 'Shoes', 'Fashion', 2500),
(105, 'Watch', 'Accessories', 3000);


-- =====================================
-- 7. INSERT ORDER DATA
-- =====================================

INSERT INTO Orders VALUES
(1001, 1, '2026-01-10', 50000),
(1002, 2, '2026-01-12', 2300),
(1003, 3, '2026-01-15', 3000),
(1004, 1, '2026-01-18', 800),
(1005, 4, '2026-01-20', 2500);


-- =====================================
-- 8. INSERT ORDER ITEMS DATA
-- =====================================

INSERT INTO Order_Items VALUES
(1, 1001, 101, 1),
(2, 1002, 102, 2),
(3, 1003, 105, 1),
(4, 1004, 102, 1),
(5, 1005, 104, 1),
(6, 1002, 103, 1);

-- =====================================
-- 9. BASIC SQL ANALYSIS
-- =====================================

-- Display all customers
SELECT * FROM Customers;

-- Display all products
SELECT * FROM Products;

-- Display all orders
SELECT * FROM Orders;

-- Total number of customers
SELECT COUNT(*) AS Total_Customers
FROM Customers;

-- Total number of products
SELECT COUNT(*) AS Total_Products
FROM Products;

-- Total sales revenue
SELECT SUM(total_amount) AS Total_Revenue
FROM Orders;

-- Average order amount
SELECT AVG(total_amount) AS Average_Order
FROM Orders;

-- Highest order amount
SELECT MAX(total_amount) AS Highest_Order
FROM Orders;

-- =====================================
-- 10. GROUP BY AND HAVING
-- =====================================

-- Total spending by each customer
SELECT
    customer_id,
    SUM(total_amount) AS Total_Spending
FROM Orders
GROUP BY customer_id;


-- Customers whose spending is above 2000
SELECT
    customer_id,
    SUM(total_amount) AS Total_Spending
FROM Orders
GROUP BY customer_id
HAVING SUM(total_amount) > 2000;


-- Count orders placed by each customer
SELECT
    customer_id,
    COUNT(*) AS Total_Orders
FROM Orders
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- =====================================
-- 11. JOIN ANALYSIS
-- =====================================

-- INNER JOIN: Customers and Orders
SELECT
    c.customer_name,
    o.order_id,
    o.total_amount
FROM Customers c
INNER JOIN Orders o
ON c.customer_id = o.customer_id;


-- LEFT JOIN: Display all customers
SELECT
    c.customer_name,
    o.order_id
FROM Customers c
LEFT JOIN Orders o
ON c.customer_id = o.customer_id;


-- JOIN all four tables
SELECT
    c.customer_name,
    p.product_name,
    oi.quantity
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
JOIN Order_Items oi
ON o.order_id = oi.order_id
JOIN Products p
ON oi.product_id = p.product_id;


-- Total quantity sold per product
SELECT
    p.product_name,
    SUM(oi.quantity) AS Total_Quantity
FROM Products p
JOIN Order_Items oi
ON p.product_id = oi.product_id
GROUP BY p.product_name;

-- =====================================
-- 12. SUBQUERY ANALYSIS
-- =====================================

-- Products above average price
SELECT *
FROM Products
WHERE price > (
    SELECT AVG(price)
    FROM Products
);


-- Most expensive product
SELECT *
FROM Products
WHERE price = (
    SELECT MAX(price)
    FROM Products
);


-- Orders above average order amount
SELECT *
FROM Orders
WHERE total_amount > (
    SELECT AVG(total_amount)
    FROM Orders
);

-- =====================================
-- 13. ADVANCED SQL ANALYSIS
-- =====================================

-- Top 3 expensive products
SELECT *
FROM Products
ORDER BY price DESC
LIMIT 3;


-- Highest spending customer
SELECT
    c.customer_name,
    SUM(o.total_amount) AS Total_Spending
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY Total_Spending DESC
LIMIT 1;


-- Products never sold
SELECT *
FROM Products
WHERE product_id NOT IN (
    SELECT product_id
    FROM Order_Items
);


-- Revenue per product
SELECT
    p.product_name,
    SUM(p.price * oi.quantity) AS Product_Revenue
FROM Products p
JOIN Order_Items oi
ON p.product_id = oi.product_id
GROUP BY p.product_name;

-- =====================================
-- 14. WINDOW FUNCTIONS
-- =====================================

-- Rank products by price
SELECT
    product_name,
    price,
    RANK() OVER (
        ORDER BY price DESC
    ) AS Product_Rank
FROM Products;


-- Assign row numbers to products
SELECT
    product_name,
    price,
    ROW_NUMBER() OVER (
        ORDER BY price DESC
    ) AS Row_Number
FROM Products;


-- Calculate total spending by each customer
SELECT
    customer_id,
    order_id,
    total_amount,
    SUM(total_amount) OVER (
        PARTITION BY customer_id
    ) AS Customer_Total
FROM Orders;

-- =====================================
-- 15. CTE ANALYSIS
-- =====================================

WITH CustomerSpending AS (
    SELECT
        customer_id,
        SUM(total_amount) AS Total_Spending
    FROM Orders
    GROUP BY customer_id
)
SELECT
    customer_id,
    Total_Spending
FROM CustomerSpending
WHERE Total_Spending > 2000;

-- =====================================
-- 16. CASE WHEN ANALYSIS
-- =====================================

SELECT
    customer_id,
    total_amount,
    CASE
        WHEN total_amount > 10000 THEN 'High'
        WHEN total_amount >= 5000 THEN 'Medium'
        ELSE 'Low'
    END AS Spending_Level
FROM Orders;

-- =====================================
-- 17. VIEW
-- =====================================

CREATE OR REPLACE VIEW Customer_Orders AS
SELECT
    c.customer_name,
    o.order_id,
    o.total_amount
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id;


-- Display the View
SELECT * FROM Customer_Orders;
