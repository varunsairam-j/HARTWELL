USE Hartwell;


-- Q1. How many products are currently listed in the HARTWELL product catalog?

SELECT
    COUNT(*) AS `Total_Products`
FROM products;


-- Q2. What are the minimum, maximum, and average selling prices across the product catalog?

SELECT
    MIN(unit_price) AS `Minimum_Product_Price`,
    MAX(unit_price) AS `Maximum_Product_Price`,
    ROUND(AVG(unit_price), 2) AS `Average_Product_Price`
FROM products;


-- Q3. How many units have been recorded across all order items, regardless of order status?

SELECT
    SUM(quantity) AS `Total_Units_Ordered`
FROM order_items;


-- Q4. How many orders are recorded under each order status?

SELECT
    order_status AS `Order_Status`,
    COUNT(*) AS `Total_Orders`
FROM orders
GROUP BY order_status
ORDER BY `Total_Orders` DESC;


-- Q5. What is the total recorded payment amount for each payment method, across all payment statuses?

SELECT
    payment_method AS `Payment_Method`,
    ROUND(SUM(payment_amount), 2) AS `Total_Payment_Amount`
FROM payments
GROUP BY payment_method
ORDER BY `Total_Payment_Amount` DESC;


-- Q6. What are the average selling price and total available stock for each product status?

SELECT
    product_status AS `Product_Status`,
    ROUND(AVG(unit_price), 2) AS `Average_Product_Price`,
    SUM(stock_quantity) AS `Total_Stock_Quantity`
FROM products
GROUP BY product_status
ORDER BY `Average_Product_Price` DESC;


-- Q7. What is the gross merchandise value before discounts for each order?

SELECT
    order_id AS `Order_ID`,
    ROUND(SUM(quantity * unit_price), 2) AS `Gross_Order_Value`
FROM order_items
GROUP BY order_id
ORDER BY `Gross_Order_Value` DESC;


-- Q8. How many orders has each customer placed?

SELECT
    customer_id AS `Customer_ID`,
    COUNT(*) AS `Total_Orders`
FROM orders
GROUP BY customer_id
ORDER BY `Total_Orders` DESC, `Customer_ID`;


-- Q9. Which product categories contain more than 10 products?

SELECT
    category_id AS `Category_ID`,
    COUNT(*) AS `Total_Products`
FROM products
GROUP BY category_id
HAVING COUNT(*) > 10
ORDER BY `Total_Products` DESC;


-- Q10. Which order statuses have at least 100 orders, and what is the average order ID for each status?

SELECT
    order_status AS `Order_Status`,
    COUNT(*) AS `Total_Orders`,
    ROUND(AVG(order_id), 2) AS `Average_Order_ID`
FROM orders
GROUP BY order_status
HAVING COUNT(*) >= 100
ORDER BY `Total_Orders` DESC;


-- Q11. How many orders exist in total, and how many have been delivered?

SELECT COUNT(*) AS Total_Orders,
       SUM(CASE
               WHEN order_status = 'DELIVERED' THEN 1
               ELSE 0
           END) AS Delivered_Orders
FROM orders;


-- Q12. What are the net sales value and average net unit price for each product, excluding cancelled and returned orders?

SELECT p.product_id AS Product_ID,
       p.product_name AS Product_Name,
       ROUND(SUM(
           oi.quantity * oi.unit_price - oi.discount
       ), 2) AS Total_Sales_Value,
       ROUND(AVG(
           (oi.quantity * oi.unit_price - oi.discount)
           / NULLIF(oi.quantity, 0)
       ), 2) AS Average_Net_Unit_Price
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
INNER JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY p.product_id, p.product_name
ORDER BY Total_Sales_Value DESC;


-- Q13. Which payment methods have recorded payment amounts exceeding 100000 across all payment statuses?

SELECT payment_method AS Payment_Method,
       COUNT(*) AS Number_Of_Payments,
       ROUND(SUM(payment_amount), 2) AS Total_Payment_Amount
FROM payments
GROUP BY payment_method
HAVING SUM(payment_amount) > 100000
ORDER BY Total_Payment_Amount DESC;


-- Q14. What are the total, minimum, maximum, and average quantities recorded per order item for each product?

SELECT p.product_id AS Product_ID,
       p.product_name AS Product_Name,
       SUM(oi.quantity) AS Total_Units_Ordered,
       MIN(oi.quantity) AS Minimum_Quantity_Per_Order_Item,
       MAX(oi.quantity) AS Maximum_Quantity_Per_Order_Item,
       ROUND(AVG(oi.quantity), 2) AS Average_Quantity_Per_Order_Item
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY Total_Units_Ordered DESC;


-- Q15. Which customers have net order-item values exceeding 10000 across non-cancelled, non-returned orders?

SELECT c.customer_id AS Customer_ID,
       CONCAT(c.first_name, ' ', c.last_name) AS Customer_Name,
       COUNT(DISTINCT o.order_id) AS Total_Orders,
       ROUND(SUM(
           oi.quantity * oi.unit_price - oi.discount
       ), 2) AS Total_Order_Item_Value
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(
    oi.quantity * oi.unit_price - oi.discount
) > 10000
ORDER BY Total_Order_Item_Value DESC;
