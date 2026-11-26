
USE Hartwell;


-- Q1. Which customer first names and product names appear in a combined list, with duplicate values removed?

SELECT first_name AS `Name`
FROM customers

UNION

SELECT product_name AS `Name`
FROM products;


-- Q2. Which customer cities and product category names appear in one distinct list?

SELECT city AS `Item`
FROM customers

UNION

SELECT category_name AS `Item`
FROM categories;


-- Q3. Which distinct payment methods and order statuses are present across the business?

SELECT payment_method AS `Value`
FROM payments

UNION

SELECT order_status AS `Value`
FROM orders;


-- Q4. Which distinct customer IDs and product IDs appear in a combined list?

SELECT customer_id AS `ID`
FROM customers

UNION

SELECT product_id AS `ID`
FROM products;


-- Q5. Which distinct customer cities are represented among customers in Hyderabad or Bengaluru?

SELECT city AS `City`
FROM customers
WHERE city = 'Hyderabad'

UNION

SELECT city AS `City`
FROM customers
WHERE city = 'Bengaluru';


-- Q6. What combined list of customer first names and product names retains duplicate values?

SELECT first_name AS `Name`
FROM customers

UNION ALL

SELECT product_name AS `Name`
FROM products;


-- Q7. What combined list of customer cities and category names retains duplicate values?

SELECT city AS `Item`
FROM customers

UNION ALL

SELECT category_name AS `Item`
FROM categories;


-- Q8. What combined list of customer IDs and product IDs retains duplicate values?

SELECT customer_id AS `ID`
FROM customers

UNION ALL

SELECT product_id AS `ID`
FROM products;


-- Q9. Which payment methods are associated with paid and refunded payments, retaining duplicate rows?

SELECT payment_method AS `Payment_Method`
FROM payments
WHERE payment_status = 'PAID'

UNION ALL

SELECT payment_method AS `Payment_Method`
FROM payments
WHERE payment_status = 'REFUNDED';


-- Q10. Which distinct customer names belong to customers in Hyderabad or Bengaluru?

SELECT CONCAT(first_name, ' ', last_name) AS `Person_Name`
FROM customers
WHERE city = 'Hyderabad'

UNION

SELECT CONCAT(first_name, ' ', last_name) AS `Person_Name`
FROM customers
WHERE city = 'Bengaluru';
