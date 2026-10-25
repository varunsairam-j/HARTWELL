USE Hartwell;


-- Q1. Which product categories are available in the HARTWELL database?

SELECT *
FROM categories;


-- Q2. Which customers are registered in the HARTWELL database?

SELECT *
FROM customers;


-- Q3. Which products are listed in the HARTWELL product catalog?

SELECT *
FROM products;


-- Q4. Which orders are recorded in the HARTWELL database?

SELECT *
FROM orders;


-- Q5. Which individual product items are included in customer orders?

SELECT *
FROM order_items;


-- Q6. What are the recorded payment details for customer orders?

SELECT *
FROM payments;


-- Q7. What are the identifiers and names of all product categories?

SELECT category_id AS Category_ID,
       category_name AS Category_Name
FROM categories;


-- Q8. How can the business access customer names and contact information?

SELECT customer_id AS Customer_ID,
       first_name AS First_Name,
       last_name AS Last_Name,
       email AS Email,
       phone AS Phone
FROM customers;


-- Q9. What are the product names, identifiers, and current selling prices?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price
FROM products;


-- Q10. How can the business review order dates, customer IDs, and order and payment statuses?

SELECT order_id AS Order_ID,
       customer_id AS Customer_ID,
       order_date AS Order_Date,
       order_status AS Order_Status,
       payment_status AS Payment_Status
FROM orders;


-- Q11. What quantities, prices, and discounts are recorded for individual order items?

SELECT order_item_id AS Order_Item_ID,
       order_id AS Order_ID,
       product_id AS Product_ID,
       quantity AS Quantity,
       unit_price AS Unit_Price,
       discount AS Discount
FROM order_items;


-- Q12. What are the payment dates, methods, amounts, and statuses recorded for each payment?

SELECT payment_id AS Payment_ID,
       order_id AS Order_ID,
       payment_date AS Payment_Date,
       payment_method AS Payment_Method,
       payment_amount AS Payment_Amount,
       payment_status AS Payment_Status
FROM payments;


-- Q13. How can the business review product prices alongside current stock quantities?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price,
       stock_quantity AS Stock_Quantity
FROM products;


-- Q14. How can the business access customer names and email addresses for communication?

SELECT CONCAT(first_name, ' ', last_name) AS Customer_Name,
       email AS Email
FROM customers;


-- Q15. How would a 10% price increase affect the listed selling price of each product?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Original_Price,
       ROUND(unit_price * 1.10, 2) AS Increased_Price
FROM products;


-- Q16. Which products have selling prices greater than 1000?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price
FROM products
WHERE unit_price > 1000;


-- Q17. Which customers are located in Hyderabad?

SELECT customer_id AS Customer_ID,
       first_name AS First_Name,
       last_name AS Last_Name,
       city AS City
FROM customers
WHERE city = 'Hyderabad';


-- Q18. Which products have selling prices between 500 and 2000, inclusive?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price
FROM products
WHERE unit_price BETWEEN 500 AND 2000;


-- Q19. Which orders have been cancelled or returned?

SELECT order_id AS Order_ID,
       customer_id AS Customer_ID,
       order_date AS Order_Date,
       order_status AS Order_Status
FROM orders
WHERE order_status IN ('CANCELLED', 'RETURNED');


-- Q20. Which 10 products have the highest selling prices?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price
FROM products
ORDER BY unit_price DESC
LIMIT 10;


-- Q21. In which distinct cities are HARTWELL customers located?

SELECT DISTINCT city AS Customer_City
FROM customers
ORDER BY Customer_City;


-- Q22. Which products appear on the second page when the catalog displays 10 products per page?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price
FROM products
ORDER BY product_id
LIMIT 10 OFFSET 10;


-- Q23. How can the business classify products into price categories for pricing analysis?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price,
       CASE
           WHEN unit_price < 500 THEN 'Budget'
           WHEN unit_price <= 2000 THEN 'Mid-Range'
           ELSE 'Premium'
       END AS Product_Price_Category
FROM products
ORDER BY unit_price;


-- Q24. Which customers have a non-NULL phone number recorded in their customer profiles?

SELECT customer_id AS Customer_ID,
       first_name AS First_Name,
       last_name AS Last_Name,
       phone AS Phone
FROM customers
WHERE phone IS NOT NULL;


-- Q25. Which products currently have a status other than ACTIVE?

SELECT product_id AS Product_ID,
       product_name AS Product_Name,
       unit_price AS Unit_Price,
       product_status AS Product_Status
FROM products
WHERE product_status <> 'ACTIVE'
ORDER BY Product_Name;
