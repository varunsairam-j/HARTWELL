
USE Hartwell;

-- ==========
-- VIEWS
-- ==========


-- Q1. How can the business view product details together with their category names?

CREATE VIEW Product_Category_Details AS
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.unit_price,
    p.unit_cost,
    p.stock_quantity,
    p.product_status
FROM products AS p
INNER JOIN categories AS c
    ON p.category_id = c.category_id;

SELECT * FROM Product_Category_Details;


-- Q2. How can the business access customer names and contact information through a reusable view?

CREATE VIEW Customer_Contact_Details AS
SELECT
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    city,
    state
FROM customers;

SELECT * FROM Customer_Contact_Details;


-- Q3. How can the business view each order together with the customer's name and order status?

CREATE VIEW Customer_Order_Details AS
SELECT
    o.order_id,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS Customer_Name,
    o.order_date,
    o.order_status,
    o.payment_status
FROM orders AS o
INNER JOIN customers AS c
    ON o.customer_id = c.customer_id;

SELECT * FROM Customer_Order_Details;


-- Q4. How can the business view payment details alongside the corresponding order and customer information?

CREATE VIEW Order_Payment_Details AS
SELECT
    p.payment_id,
    p.order_id,
    o.customer_id,
    p.payment_date,
    p.payment_method,
    p.payment_amount,
    p.payment_status,
    p.transaction_reference
FROM payments AS p
INNER JOIN orders AS o
    ON p.order_id = o.order_id;

SELECT * FROM Order_Payment_Details;


-- Q5. How can the business review order items with product names, quantities, prices, and discounts?

CREATE VIEW Order_Item_Details AS
SELECT
    oi.order_item_id,
    oi.order_id,
    p.product_id,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.discount
FROM order_items AS oi
INNER JOIN products AS p
    ON oi.product_id = p.product_id;

SELECT * FROM Order_Item_Details;



-- =====================
-- STORED PROCEDURES
-- =====================


-- Q6. How can the business retrieve a complete, consistently ordered list of product details?

DELIMITER $$

CREATE PROCEDURE Product_Details()
BEGIN
    SELECT
        product_id,
        product_name,
        category_id,
        unit_price,
        unit_cost,
        stock_quantity,
        product_status
    FROM products
    ORDER BY product_id;
END $$

DELIMITER ;

CALL Product_Details();


-- Q7. How many orders has each customer placed, including customers with no orders?

DELIMITER $$

CREATE PROCEDURE Customer_Order_Summary()
BEGIN
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS Customer_Name,
        COUNT(o.order_id) AS Total_Orders
    FROM customers AS c
    LEFT JOIN orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
    ORDER BY Total_Orders DESC;
END $$

DELIMITER ;

CALL Customer_Order_Summary();


-- Q8. How many orders were placed in each month, across all order statuses?

DELIMITER $$

CREATE PROCEDURE Monthly_Order_Summary()
BEGIN
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS Order_Month,
        COUNT(*) AS Total_Orders
    FROM orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
    ORDER BY Order_Month;
END $$

DELIMITER ;

CALL Monthly_Order_Summary();


-- Q9. Which are the 10 most expensive products, and what are their current statuses?

DELIMITER $$

CREATE PROCEDURE Top_10_Expensive_Products()
BEGIN
    SELECT
        product_id,
        product_name,
        unit_price,
        product_status
    FROM products
    ORDER BY unit_price DESC
    LIMIT 10;
END $$

DELIMITER ;

CALL Top_10_Expensive_Products();


-- Q10. How many payment records and what total payment amount are recorded for each payment method, across all payment statuses?

DELIMITER $$

CREATE PROCEDURE Payment_Summary_By_Method()
BEGIN
    SELECT
        payment_method AS Payment_Method,
        COUNT(*) AS Total_Payments,
        ROUND(SUM(payment_amount), 2) AS Total_Payment_Amount
    FROM payments
    GROUP BY payment_method
    ORDER BY Total_Payment_Amount DESC;
END $$

DELIMITER ;

CALL Payment_Summary_By_Method();



-- ================
-- TRIGGERS
-- ================


-- Q11. What is the structure of the audit table used to record product stock changes?

CREATE TABLE Product_Stock_Audit (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Product_ID INT NOT NULL,
    Old_Stock INT,
    New_Stock INT,
    Change_Date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DESCRIBE Product_Stock_Audit;


-- Q12. How can the database automatically record a product's old and new stock quantities when its stock changes?

DELIMITER $$

CREATE TRIGGER Product_Stock_Update_Audit
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF OLD.stock_quantity <> NEW.stock_quantity THEN
        INSERT INTO Product_Stock_Audit (
            Product_ID,
            Old_Stock,
            New_Stock
        )
        VALUES (
            OLD.product_id,
            OLD.stock_quantity,
            NEW.stock_quantity
        );
    END IF;
END $$

DELIMITER ;

SHOW TRIGGERS LIKE 'products';


-- Q13. How can the database reject newly inserted products with a zero or negative unit price?

DELIMITER $$

CREATE TRIGGER Validate_Product_Price
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
    IF NEW.unit_price <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unit price must be greater than zero';
    END IF;
END $$

DELIMITER ;

SHOW TRIGGERS LIKE 'products';


-- Q14. How can the database prevent a product from being inserted with negative stock?

DELIMITER $$

CREATE TRIGGER Validate_Product_Stock
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
    IF NEW.stock_quantity < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock quantity cannot be negative';
    END IF;
END $$

DELIMITER ;

SHOW TRIGGERS LIKE 'products';


-- Q15. How can the database prevent a product's stock from becoming negative during an update?

DELIMITER $$

CREATE TRIGGER Validate_Product_Stock_Update
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.stock_quantity < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock quantity cannot be negative';
    END IF;
END $$

DELIMITER ;

SHOW TRIGGERS LIKE 'products';



-- ================
-- TRANSACTIONS
-- ================


-- Q16. How can a separate test table be created and populated to demonstrate transaction behaviour?

CREATE TABLE Transaction_Test (
    Test_ID INT PRIMARY KEY,
    Product_Name VARCHAR(100),
    Quantity INT
);

INSERT INTO Transaction_Test
VALUES
    (1, 'Laptop', 10),
    (2, 'Headphones', 20),
    (3, 'Keyboard', 15);

SELECT * FROM Transaction_Test ORDER BY Test_ID;


-- Q17. What happens when a quantity update is rolled back instead of committed?

START TRANSACTION;

UPDATE Transaction_Test
SET Quantity = 25
WHERE Test_ID = 1;

SELECT * FROM Transaction_Test ORDER BY Test_ID;

ROLLBACK;


-- Q18. How can a quantity update be committed so that it remains saved?

START TRANSACTION;

UPDATE Transaction_Test
SET Quantity = 12
WHERE Test_ID = 1;

COMMIT;

SELECT * FROM Transaction_Test ORDER BY Test_ID;


-- Q19. How can a savepoint undo changes made after it while preserving earlier changes within the transaction?

START TRANSACTION;

UPDATE Transaction_Test
SET Quantity = 30
WHERE Test_ID = 2;

SAVEPOINT Before_Second_Update;

UPDATE Transaction_Test
SET Quantity = 40
WHERE Test_ID = 3;

ROLLBACK TO SAVEPOINT Before_Second_Update;

SELECT * FROM Transaction_Test ORDER BY Test_ID;

ROLLBACK;


-- Q20. How can multiple quantity updates be tested and then entirely undone with a rollback?

START TRANSACTION;

UPDATE Transaction_Test
SET Quantity = Quantity + 5
WHERE Test_ID IN (1, 2, 3);

SELECT * FROM Transaction_Test ORDER BY Test_ID;

ROLLBACK;

SELECT * FROM Transaction_Test ORDER BY Test_ID;



-- ================
-- CTEs
-- ================


-- Q21. What are the monthly net sales, estimated costs, and estimated profits from non-cancelled, non-returned orders?

WITH Monthly_Sales AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS Order_Month,
        SUM(oi.quantity * oi.unit_price - oi.discount) AS Net_Sales,
        SUM(oi.quantity * p.unit_cost) AS Estimated_Cost
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    Order_Month,
    Net_Sales,
    Estimated_Cost,
    Net_Sales - Estimated_Cost AS Estimated_Profit
FROM Monthly_Sales
ORDER BY Order_Month;


-- Q22. Who are the five highest-spending customers by net order-item value, excluding cancelled and returned orders?

WITH Customer_Spending AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(oi.quantity * oi.unit_price - oi.discount) AS Net_Spending
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)
SELECT
    customer_id,
    first_name,
    last_name,
    Net_Spending
FROM Customer_Spending
ORDER BY Net_Spending DESC
LIMIT 5;


-- Q23. Which products have sold more units than the average units sold per product, excluding cancelled and returned orders?

WITH Product_Sales AS (
    SELECT
        p.product_id,
        p.product_name,
        COALESCE(SUM(
            CASE
                WHEN o.order_id IS NOT NULL
                     AND o.order_status NOT IN ('CANCELLED', 'RETURNED')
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
),
Average_Sales AS (
    SELECT AVG(Units_Sold) AS Average_Units_Sold
    FROM Product_Sales
)
SELECT
    ps.product_id,
    ps.product_name,
    ps.Units_Sold,
    ROUND(a.Average_Units_Sold, 2) AS Average_Units_Sold
FROM Product_Sales ps
CROSS JOIN Average_Sales a
WHERE ps.Units_Sold > a.Average_Units_Sold
ORDER BY ps.Units_Sold DESC, ps.product_id;


-- Q24. Which product categories generate the highest estimated profit from non-cancelled, non-returned orders?

WITH Category_Performance AS (
    SELECT
        c.category_id,
        c.category_name,
        SUM(oi.quantity * oi.unit_price - oi.discount) AS Net_Sales,
        SUM(oi.quantity * p.unit_cost) AS Estimated_Cost
    FROM categories c
    JOIN products p
        ON c.category_id = p.category_id
    JOIN order_items oi
        ON p.product_id = oi.product_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
    GROUP BY
        c.category_id,
        c.category_name
)
SELECT
    category_id,
    category_name,
    Net_Sales,
    Estimated_Cost,
    Net_Sales - Estimated_Cost AS Estimated_Profit
FROM Category_Performance
ORDER BY Estimated_Profit DESC;


-- Q25. What are the number, total amount, and average amount of paid transactions for each payment method?

WITH Payment_Method_Summary AS (
    SELECT
        payment_method,
        COUNT(*) AS Transaction_Count,
        SUM(payment_amount) AS Total_Payment_Amount,
        AVG(payment_amount) AS Average_Payment_Amount
    FROM payments
    WHERE payment_status = 'PAID'
    GROUP BY payment_method
)
SELECT
    payment_method,
    Transaction_Count,
    Total_Payment_Amount,
    ROUND(Average_Payment_Amount, 2) AS Average_Payment_Amount
FROM Payment_Method_Summary
ORDER BY Total_Payment_Amount DESC;
