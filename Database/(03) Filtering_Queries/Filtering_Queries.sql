USE Hartwell;


-- Q1. Which products are priced above 1500 and currently have stock available?

SELECT
    product_id,
    product_name,
    unit_price,
    stock_quantity
FROM products
WHERE unit_price > 1500
  AND stock_quantity > 0;


-- Q2. Which orders were placed on or after 1 January 2026 and are not cancelled?

SELECT
    order_id,
    customer_id,
    order_date,
    order_status
FROM orders
WHERE order_date >= '2026-01-01'
  AND order_status <> 'CANCELLED';


-- Q3. Which products are priced between 500 and 2000 and have at least 10 units in stock?

SELECT
    product_name AS `Product_Name`,
    unit_price AS `Unit_Price`,
    stock_quantity AS `Stock_Quantity`
FROM products
WHERE unit_price BETWEEN 500 AND 2000
  AND stock_quantity >= 10;


-- Q4. Which delivered or shipped orders were placed during calendar year 2025?

SELECT
    order_id,
    customer_id,
    order_date,
    order_status
FROM orders
WHERE order_status IN ('DELIVERED', 'SHIPPED')
  AND order_date >= '2025-01-01'
  AND order_date < '2026-01-01';


-- Q5. Which customers have first names starting with 'A' or last names ending with 'a'?

SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM customers
WHERE first_name LIKE 'A%'
   OR last_name LIKE '%a';


-- Q6. Which products have names containing 'phone' or 'laptop', regardless of letter case?

SELECT
    product_id,
    product_name,
    unit_price
FROM products
WHERE LOWER(product_name) LIKE '%phone%'
   OR LOWER(product_name) LIKE '%laptop%';


-- Q7. Which orders are not delivered, cancelled, or returned?

SELECT
    order_id,
    customer_id,
    order_date,
    order_status
FROM orders
WHERE order_status NOT IN ('DELIVERED', 'CANCELLED', 'RETURNED');


-- Q8. Which customer records have no email address recorded as a database value?

SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM customers
WHERE email IS NULL;


-- Q9. Which products are priced between 1000 and 5000, have stock available, and do not contain 'phone' in their names?

SELECT
    product_id,
    product_name,
    unit_price,
    stock_quantity
FROM products
WHERE unit_price BETWEEN 1000 AND 5000
  AND stock_quantity > 0
  AND LOWER(product_name) NOT LIKE '%phone%';


-- Q10. Which non-cancelled, non-returned orders placed from 2025 onward have an order ID greater than 500?

SELECT
    order_id,
    customer_id,
    order_date,
    order_status
FROM orders
WHERE order_status NOT IN ('CANCELLED', 'RETURNED')
  AND order_date >= '2025-01-01'
  AND order_id > 500
ORDER BY order_date DESC;


-- Q11. Which customers have an email address recorded as a non-NULL value?

SELECT customer_id AS Customer_ID,
       first_name AS First_Name,
       last_name AS Last_Name,
       email AS Email
FROM customers
WHERE email IS NOT NULL;


-- Q12. Which products have a status other than ACTIVE?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price,
       product_status AS Product_Status
FROM products
WHERE product_status <> 'ACTIVE';


-- Q13. Which orders have an order ID greater than 1000 and are not cancelled?

SELECT order_id AS Order_ID,
       customer_id AS Customer_ID,
       order_date AS Order_Date,
       order_status AS Order_Status
FROM orders
WHERE order_id > 1000
  AND order_status <> 'CANCELLED'
ORDER BY order_id;


-- Q14. Which customers have first names that do not start with the letter A?

SELECT customer_id AS Customer_ID,
       first_name AS First_Name,
       last_name AS Last_Name
FROM customers
WHERE first_name NOT LIKE 'A%'
ORDER BY First_Name;


-- Q15. Which products are priced below 500 or above 2000?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price
FROM products
WHERE unit_price NOT BETWEEN 500 AND 2000
ORDER BY unit_price;
