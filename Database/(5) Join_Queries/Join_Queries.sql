
USE Hartwell;


-- Q1. Which customers placed each order, and when was the order placed?

SELECT
    o.order_id AS `Order_ID`,
    CONCAT(c.first_name, ' ', c.last_name) AS `Customer_Name`,
    o.order_date AS `Order_Date`,
    o.order_status AS `Order_Status`
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id;


-- Q2. Which product category does each product belong to, and what is its selling price?

SELECT
    p.product_id AS `Product_ID`,
    p.product_name AS `Product_Name`,
    c.category_name AS `Category_Name`,
    p.unit_price AS `Unit_Price`
FROM products p
INNER JOIN categories c
    ON p.category_id = c.category_id;


-- Q3. Which products are included in each order, and what quantities were ordered?

SELECT
    o.order_id AS `Order_ID`,
    p.product_name AS `Product_Name`,
    oi.quantity AS `Quantity`,
    oi.unit_price AS `Unit_Price`
FROM orders o
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
INNER JOIN products p
    ON oi.product_id = p.product_id;


-- Q4. What payment method, amount, and payment status are recorded for each order with a payment record?

SELECT
    o.order_id AS `Order_ID`,
    o.order_status AS `Order_Status`,
    p.payment_method AS `Payment_Method`,
    p.payment_amount AS `Payment_Amount`,
    p.payment_status AS `Payment_Status`
FROM orders o
INNER JOIN payments p
    ON o.order_id = p.order_id;


-- Q5. Which orders have customers placed, including customers who have never ordered?

SELECT
    c.customer_id AS `Customer_ID`,
    CONCAT(c.first_name, ' ', c.last_name) AS `Customer_Name`,
    o.order_id AS `Order_ID`,
    o.order_date AS `Order_Date`,
    o.order_status AS `Order_Status`
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
ORDER BY c.customer_id;


-- Q6. Which products belong to each category, including categories with no products?

SELECT
    c.category_id AS `Category_ID`,
    c.category_name AS `Category_Name`,
    p.product_id AS `Product_ID`,
    p.product_name AS `Product_Name`,
    p.unit_price AS `Unit_Price`
FROM categories c
LEFT JOIN products p
    ON c.category_id = p.category_id
ORDER BY c.category_id;


-- Q7. Which orders have payment records, including orders without a matching payment record?

SELECT
    o.order_id AS `Order_ID`,
    o.order_date AS `Order_Date`,
    o.order_status AS `Order_Status`,
    p.payment_id AS `Payment_ID`,
    p.payment_method AS `Payment_Method`,
    p.payment_amount AS `Payment_Amount`
FROM orders o
LEFT JOIN payments p
    ON o.order_id = p.order_id
ORDER BY o.order_id;


-- Q8. Which pairs of different customers live in the same city?

SELECT
    CONCAT(c1.first_name, ' ', c1.last_name) AS `Customer_Name`,
    c1.city AS `City`,
    CONCAT(c2.first_name, ' ', c2.last_name) AS `Other_Customer_Name`
FROM customers c1
INNER JOIN customers c2
    ON c1.city = c2.city
   AND c1.customer_id < c2.customer_id
ORDER BY c1.city, c1.customer_id, c2.customer_id;


-- Q9. What are the discounted merchandise values of individual order lines, regardless of order status?

SELECT
    o.order_id AS `Order_ID`,
    CONCAT(c.first_name, ' ', c.last_name) AS `Customer_Name`,
    p.product_name AS `Product_Name`,
    oi.quantity AS `Quantity`,
    oi.unit_price AS `Unit_Price`,
    oi.discount AS `Discount`,
    ROUND((oi.quantity * oi.unit_price) - oi.discount, 2) AS `Net_Line_Value`
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
INNER JOIN products p
    ON oi.product_id = p.product_id
ORDER BY o.order_id;


-- Q10. What order and payment details are available for each customer, including customers without orders?

SELECT
    c.customer_id AS `Customer_ID`,
    CONCAT(c.first_name, ' ', c.last_name) AS `Customer_Name`,
    o.order_id AS `Order_ID`,
    o.order_status AS `Order_Status`,
    p.payment_method AS `Payment_Method`,
    p.payment_amount AS `Payment_Amount`,
    p.payment_status AS `Payment_Status`
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
LEFT JOIN payments p
    ON o.order_id = p.order_id
ORDER BY c.customer_id, o.order_id;


-- Q11. Which products belong to each category, including categories without products, using a RIGHT JOIN?

SELECT
    c.category_id AS `Category_ID`,
    c.category_name AS `Category_Name`,
    p.product_id AS `Product_ID`,
    p.product_name AS `Product_Name`
FROM products p
RIGHT JOIN categories c
    ON p.category_id = c.category_id
ORDER BY c.category_id;


-- Q12. What combinations of product categories and available payment methods could the business analyze?

SELECT
    c.category_name AS `Category_Name`,
    pm.payment_method AS `Payment_Method`
FROM categories c
CROSS JOIN (
    SELECT DISTINCT payment_method
    FROM payments
) AS pm
ORDER BY c.category_name, pm.payment_method;


-- Q13. How can the business list all customers and orders, including unmatched records, using a FULL OUTER JOIN simulation?

SELECT
    c.customer_id AS `Customer_ID`,
    CONCAT(c.first_name, ' ', c.last_name) AS `Customer_Name`,
    o.order_id AS `Order_ID`,
    o.order_date AS `Order_Date`,
    o.order_status AS `Order_Status`
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id

UNION

SELECT
    c.customer_id AS `Customer_ID`,
    CONCAT(c.first_name, ' ', c.last_name) AS `Customer_Name`,
    o.order_id AS `Order_ID`,
    o.order_date AS `Order_Date`,
    o.order_status AS `Order_Status`
FROM customers c
RIGHT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;


-- Q14. Which customers have never placed an order?

SELECT
    c.customer_id AS `Customer_ID`,
    CONCAT(c.first_name, ' ', c.last_name) AS `Customer_Name`,
    c.city AS `City`
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;


-- Q15. How many units were ordered in each product category, excluding cancelled and returned orders while retaining categories with no qualifying orders?

SELECT
    c.category_id AS `Category_ID`,
    c.category_name AS `Category_Name`,
    COALESCE(
        SUM(
            CASE
                WHEN o.order_status NOT IN ('CANCELLED', 'RETURNED')
                    THEN oi.quantity
                ELSE 0
            END
        ),
        0
    ) AS `Total_Units_Ordered`
FROM categories c
LEFT JOIN products p
    ON c.category_id = p.category_id
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
LEFT JOIN orders o
    ON oi.order_id = o.order_id
GROUP BY
    c.category_id,
    c.category_name
ORDER BY `Total_Units_Ordered` DESC, c.category_id;
