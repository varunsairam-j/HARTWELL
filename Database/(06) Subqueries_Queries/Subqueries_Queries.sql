
USE Hartwell;

-- Q1. Which products are priced above the average price across the entire product catalogue?

SELECT
    product_id AS `Product_ID`,
    product_name AS `Product_Name`,
    unit_price AS `Unit_Price`
FROM products
WHERE unit_price > (
    SELECT AVG(unit_price)
    FROM products
)
ORDER BY unit_price DESC;


-- Q2. Which customers have placed at least one order, regardless of order status?

SELECT
    customer_id AS `Customer_ID`,
    first_name AS `First_Name`,
    last_name AS `Last_Name`
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
)
ORDER BY customer_id;


-- Q3. Which products are priced above the average price of their own category?

SELECT
    p.product_id AS `Product_ID`,
    p.product_name AS `Product_Name`,
    p.category_id AS `Category_ID`,
    p.unit_price AS `Unit_Price`
FROM products p
WHERE p.unit_price > (
    SELECT AVG(p2.unit_price)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY p.category_id, p.unit_price DESC;


-- Q4. Which customers have never placed an order?

SELECT
    c.customer_id AS `Customer_ID`,
    c.first_name AS `First_Name`,
    c.last_name AS `Last_Name`,
    c.email AS `Email`
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
)
ORDER BY c.customer_id;


-- Q5. Which products have appeared in at least one order item?

SELECT
    p.product_id AS `Product_ID`,
    p.product_name AS `Product_Name`,
    p.unit_price AS `Unit_Price`
FROM products p
WHERE EXISTS (
    SELECT 1
    FROM order_items oi
    WHERE oi.product_id = p.product_id
)
ORDER BY p.product_id;


-- Q6. Which payments have amounts above the average payment amount across all payment records?

SELECT
    p.order_id AS `Order_ID`,
    p.payment_amount AS `Payment_Amount`,
    p.payment_method AS `Payment_Method`
FROM payments p
WHERE p.payment_amount > (
    SELECT AVG(payment_amount)
    FROM payments
)
ORDER BY p.payment_amount DESC;


-- Q7. Which products are priced higher than every product in category 1?

SELECT
    p.product_id AS `Product_ID`,
    p.product_name AS `Product_Name`,
    p.category_id AS `Category_ID`,
    p.unit_price AS `Unit_Price`
FROM products p
WHERE p.unit_price > ALL (
    SELECT p2.unit_price
    FROM products p2
    WHERE p2.category_id = 1
)
ORDER BY p.unit_price DESC;


-- Q8. Which customers have more orders than the average number of orders per customer?

SELECT
    c.customer_id AS `Customer_ID`,
    c.first_name AS `First_Name`,
    c.last_name AS `Last_Name`,
    (
        SELECT COUNT(*)
        FROM orders o
        WHERE o.customer_id = c.customer_id
    ) AS `Total_Orders`
FROM customers c
WHERE (
    SELECT COUNT(*)
    FROM orders o
    WHERE o.customer_id = c.customer_id
) > (
    SELECT AVG(Customer_Order_Count)
    FROM (
        SELECT COUNT(*) AS Customer_Order_Count
        FROM customers c2
        LEFT JOIN orders o2
            ON c2.customer_id = o2.customer_id
        GROUP BY c2.customer_id
    ) AS Customer_Order_Summary
)
ORDER BY `Total_Orders` DESC;


-- Q9. Which products are priced above the average price of products that have appeared in order items?

SELECT
    p.product_id AS `Product_ID`,
    p.product_name AS `Product_Name`,
    p.unit_price AS `Unit_Price`
FROM products p
WHERE p.unit_price > (
    SELECT AVG(p2.unit_price)
    FROM products p2
    WHERE EXISTS (
        SELECT 1
        FROM order_items oi
        WHERE oi.product_id = p2.product_id
    )
)
ORDER BY p.unit_price DESC;


-- Q10. Which customers have placed at least one non-cancelled, non-returned order with a net order-item value above 5000?

SELECT
    c.customer_id AS `Customer_ID`,
    c.first_name AS `First_Name`,
    c.last_name AS `Last_Name`
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.order_status NOT IN ('CANCELLED', 'RETURNED')
      AND (
          SELECT SUM(
              oi.quantity * oi.unit_price - oi.discount
          )
          FROM order_items oi
          WHERE oi.order_id = o.order_id
      ) > 5000
)
ORDER BY c.customer_id;


-- Q11. Which products are priced above their category's average, and what are their category names?

SELECT
    p.product_id AS `Product_ID`,
    p.product_name AS `Product_Name`,
    c.category_name AS `Category_Name`,
    p.unit_price AS `Unit_Price`
FROM products p
JOIN categories c
    ON p.category_id = c.category_id
WHERE p.unit_price > (
    SELECT AVG(p2.unit_price)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY c.category_name, p.unit_price DESC;


-- Q12. Which products have the highest price within each category?

SELECT
    p.product_id AS `Product_ID`,
    p.product_name AS `Product_Name`,
    c.category_name AS `Category_Name`,
    p.unit_price AS `Unit_Price`
FROM products p
JOIN categories c
    ON p.category_id = c.category_id
WHERE p.unit_price = (
    SELECT MAX(p2.unit_price)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY c.category_name, p.product_name;


-- Q13. Which customers have an order count above the average order count per customer?

SELECT
    c.customer_id AS `Customer_ID`,
    c.first_name AS `First_Name`,
    c.last_name AS `Last_Name`,
    COUNT(o.order_id) AS `Order_Count`
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING COUNT(o.order_id) > (
    SELECT AVG(Customer_Order_Count)
    FROM (
        SELECT
            COUNT(o2.order_id) AS Customer_Order_Count
        FROM customers c2
        LEFT JOIN orders o2
            ON c2.customer_id = o2.customer_id
        GROUP BY c2.customer_id
    ) AS Customer_Order_Summary
)
ORDER BY `Order_Count` DESC;


-- Q14. Which products have sold more units than at least one other product in their category, excluding cancelled and returned orders?

SELECT
    p.product_id AS Product_ID,
    p.product_name AS Product_Name,
    COALESCE(SUM(
        CASE
            WHEN o.order_status NOT IN ('CANCELLED', 'RETURNED')
                THEN oi.quantity
            ELSE 0
        END
    ), 0) AS Units_Sold
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
LEFT JOIN orders o
    ON oi.order_id = o.order_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY p.product_id;


-- Q15. Which customers have never placed a cancelled order?

SELECT
    c.customer_id AS `Customer_ID`,
    c.first_name AS `First_Name`,
    c.last_name AS `Last_Name`,
    c.email AS `Email`
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.order_status = 'CANCELLED'
)
ORDER BY c.customer_id;
