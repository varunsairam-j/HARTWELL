
USE Hartwell;


-- Q1. How many records are available in each of Hartwell's core business tables?

SELECT
    (SELECT COUNT(*) FROM categories) AS Total_Categories,
    (SELECT COUNT(*) FROM customers) AS Total_Customers,
    (SELECT COUNT(*) FROM products) AS Total_Products,
    (SELECT COUNT(*) FROM orders) AS Total_Orders,
    (SELECT COUNT(*) FROM order_items) AS Total_Order_Items,
    (SELECT COUNT(*) FROM payments) AS Total_Payments;


-- Q2. How many orders were placed in each month?

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS Order_Month,
    COUNT(*) AS Total_Orders
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY Order_Month;


-- Q3. Which five customers have placed the most orders, regardless of order status?

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS Customer_Name,
    COUNT(o.order_id) AS Total_Orders
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY Total_Orders DESC, c.customer_id
LIMIT 5;


-- Q4. Which five products have the highest total units sold across non-cancelled, non-returned orders?

SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS Total_Units_Sold
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
INNER JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY p.product_id, p.product_name
ORDER BY Total_Units_Sold DESC, p.product_id
LIMIT 5;


-- Q5. Which product or products have the highest unit price?

SELECT
    product_id,
    product_name,
    unit_price AS Highest_Unit_Price
FROM products
WHERE unit_price = (
    SELECT MAX(unit_price)
    FROM products
);


-- Q6. Which product or products have the lowest unit price?

SELECT
    product_id,
    product_name,
    unit_price AS Lowest_Unit_Price
FROM products
WHERE unit_price = (
    SELECT MIN(unit_price)
    FROM products
);


-- Q7. Which product or products have the second-highest distinct unit price?

SELECT
    product_id,
    product_name,
    unit_price AS Second_Highest_Unit_Price
FROM products
WHERE unit_price = (
    SELECT MAX(unit_price)
    FROM products
    WHERE unit_price < (
        SELECT MAX(unit_price)
        FROM products
    )
);


-- Q8. How many products, what average unit price, and how much total stock does each category have?

SELECT
    c.category_id,
    c.category_name,
    COUNT(p.product_id) AS Total_Products,
    ROUND(AVG(p.unit_price), 2) AS Average_Unit_Price,
    COALESCE(SUM(p.stock_quantity), 0) AS Total_Stock
FROM categories c
LEFT JOIN products p
    ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
ORDER BY Total_Products DESC, c.category_id;


-- Q9. What are the monthly totals of paid payments linked to non-cancelled, non-returned orders?

SELECT
    DATE_FORMAT(p.payment_date, '%Y-%m') AS Revenue_Month,
    ROUND(SUM(p.payment_amount), 2) AS Monthly_Revenue
FROM payments p
INNER JOIN orders o
    ON p.order_id = o.order_id
WHERE p.payment_status = 'PAID'
  AND o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY DATE_FORMAT(p.payment_date, '%Y-%m')
ORDER BY Revenue_Month;


-- Q10. Are there any orders with a Pending order status, and what are their customer and payment details?

SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS Customer_Name,
    o.order_date,
    o.order_status,
    o.payment_status
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'Pending'
ORDER BY o.order_date;


-- Q11. Which orders have been delivered, and what are their customer and payment statuses?

SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS Customer_Name,
    o.order_date,
    o.order_status,
    o.payment_status
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'DELIVERED'
ORDER BY o.order_date;


-- Q12. Which five products appear in the greatest number of distinct non-cancelled, non-returned orders?

SELECT
    p.product_id,
    p.product_name,
    COUNT(DISTINCT oi.order_id) AS Total_Orders
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
INNER JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY p.product_id, p.product_name
ORDER BY Total_Orders DESC, p.product_id
LIMIT 5;


-- Q13. What are the transaction count, total payment amount, and average payment amount for each payment method across all payment statuses?

SELECT
    payment_method,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(payment_amount), 2) AS Total_Payment_Amount,
    ROUND(AVG(payment_amount), 2) AS Average_Payment_Amount
FROM payments
GROUP BY payment_method
ORDER BY Total_Payment_Amount DESC;


-- Q14. How many orders has each customer placed, and what is their total recorded paid payment amount across all order statuses?

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS Customer_Name,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    ROUND(
        COALESCE(SUM(
            CASE
                WHEN p.payment_status = 'PAID'
                THEN p.payment_amount
                ELSE 0
            END
        ), 0),
        2
    ) AS Paid_Payment_Amount
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
LEFT JOIN payments p
    ON o.order_id = p.order_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY Paid_Payment_Amount DESC, Total_Orders DESC;


-- Q15. How many orders fall into each combination of order status and payment status?

SELECT
    order_status,
    payment_status,
    COUNT(*) AS Total_Orders
FROM orders
GROUP BY order_status, payment_status
ORDER BY order_status, payment_status;
