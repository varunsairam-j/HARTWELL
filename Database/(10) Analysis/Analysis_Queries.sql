USE Hartwell;


-- Q1. How do monthly net sales, estimated product costs, and estimated profits compare, excluding cancelled and returned orders?

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS Sales_Month,
    ROUND(SUM(oi.quantity * oi.unit_price - oi.discount), 2) AS Net_Sales,
    ROUND(SUM(oi.quantity * p.unit_cost), 2) AS Total_Product_Cost,
    ROUND(SUM(
        oi.quantity * oi.unit_price
        - oi.discount
        - oi.quantity * p.unit_cost
    ), 2) AS Estimated_Profit
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY Sales_Month;


-- Q2. Which product categories generate the highest net sales and estimated profit, excluding cancelled and returned orders?

SELECT
    c.category_name,
    ROUND(SUM(oi.quantity * oi.unit_price - oi.discount), 2) AS Net_Sales,
    ROUND(SUM(
        oi.quantity * oi.unit_price
        - oi.discount
        - oi.quantity * p.unit_cost
    ), 2) AS Estimated_Profit
FROM categories c
INNER JOIN products p ON c.category_id = p.category_id
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY c.category_id, c.category_name
ORDER BY Net_Sales DESC;


-- Q3. How do product sales volume, net sales, estimated profit, and profit margin compare, excluding cancelled and returned orders?

SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS Units_Sold,
    ROUND(SUM(oi.quantity * oi.unit_price - oi.discount), 2) AS Net_Sales,
    ROUND(SUM(
        oi.quantity * oi.unit_price
        - oi.discount
        - oi.quantity * p.unit_cost
    ), 2) AS Estimated_Profit,
    ROUND(
        100 * SUM(
            oi.quantity * oi.unit_price
            - oi.discount
            - oi.quantity * p.unit_cost
        ) / NULLIF(SUM(
            oi.quantity * oi.unit_price - oi.discount
        ), 0),
        2
    ) AS Profit_Margin_Percent
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY p.product_id, p.product_name
ORDER BY Estimated_Profit DESC;


-- Q4. Which Products Have Above-Average Sales Quantities, Ranked by Estimated Profit?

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
        ), 0) AS Units_Sold,
        ROUND(SUM(
            CASE
                WHEN o.order_id IS NOT NULL
                     AND o.order_status NOT IN ('CANCELLED', 'RETURNED')
                THEN oi.quantity * oi.unit_price
                     - oi.discount
                     - oi.quantity * p.unit_cost
                ELSE 0
            END
        ), 2) AS Estimated_Profit
    FROM products AS p
    LEFT JOIN order_items AS oi
        ON p.product_id = oi.product_id
    LEFT JOIN orders AS o
        ON oi.order_id = o.order_id
    GROUP BY p.product_id, p.product_name
),
Average_Sales AS (
    SELECT AVG(Units_Sold) AS Average_Units_Sold
    FROM Product_Sales
)
SELECT
    ps.product_id,
    ps.product_name,
    ps.Units_Sold,
    ps.Estimated_Profit,
    ROUND(a.Average_Units_Sold, 2) AS Average_Units_Sold
FROM Product_Sales AS ps
CROSS JOIN Average_Sales AS a
WHERE ps.Units_Sold > a.Average_Units_Sold
ORDER BY ps.Estimated_Profit DESC, ps.product_id;


-- Q5. What is the current inventory cost value of each product, based on stock quantity and unit cost?

SELECT
    product_id,
    product_name,
    stock_quantity,
    unit_cost,
    ROUND(stock_quantity * unit_cost, 2) AS Stock_Cost_Value
FROM products
ORDER BY Stock_Cost_Value DESC;


-- Q6. Which customers have the highest net order-item value and how many qualifying orders have they placed, excluding cancelled and returned orders?

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS Customer_Name,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    ROUND(SUM(
        oi.quantity * oi.unit_price - oi.discount
    ), 2) AS Net_Order_Value
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY Net_Order_Value DESC;


-- Q7. Which customers are repeat customers, with more than one non-cancelled, non-returned order?

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS Customer_Name,
    COUNT(o.order_id) AS Total_Orders
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 1
ORDER BY Total_Orders DESC;


-- Q8. Which states have the highest order activity, customer participation, and net sales, excluding cancelled and returned orders?

SELECT
    c.state,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    COUNT(DISTINCT c.customer_id) AS Customers_With_Orders,
    ROUND(SUM(
        oi.quantity * oi.unit_price - oi.discount
    ), 2) AS Net_Sales
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY c.state
ORDER BY Net_Sales DESC;


-- Q9. How Many Orders Fall Into Each Gross Order Value Band Before Discounts?

WITH Order_Values AS (
    SELECT
        o.order_id,
        SUM(oi.quantity * oi.unit_price) AS Gross_Order_Value
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
    GROUP BY o.order_id
),
Order_Value_Bands AS (
    SELECT
        order_id,
        Gross_Order_Value,
        CASE
            WHEN Gross_Order_Value < 1000 THEN 'Low Value'
            WHEN Gross_Order_Value < 5000 THEN 'Medium Value'
            ELSE 'High Value'
        END AS Order_Value_Category
    FROM Order_Values
)
SELECT
    Order_Value_Category,
    COUNT(*) AS Total_Orders,
    ROUND(SUM(Gross_Order_Value), 2) AS Total_Gross_Value,
    ROUND(AVG(Gross_Order_Value), 2) AS Average_Gross_Value
FROM Order_Value_Bands
GROUP BY Order_Value_Category
ORDER BY
    CASE Order_Value_Category
        WHEN 'Low Value' THEN 1
        WHEN 'Medium Value' THEN 2
        WHEN 'High Value' THEN 3
    END;


-- Q10. Which product categories have the largest total discounts and what percentage of gross sales do those discounts represent, excluding cancelled and returned orders?

SELECT
    c.category_name,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS Gross_Sales,
    ROUND(SUM(oi.discount), 2) AS Total_Discount,
    ROUND(
        100 * SUM(oi.discount)
        / NULLIF(SUM(oi.quantity * oi.unit_price), 0),
        2
    ) AS Discount_Percent
FROM categories c
INNER JOIN products p ON c.category_id = p.category_id
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY c.category_id, c.category_name
ORDER BY Total_Discount DESC;


-- Q11. Which active products have stock quantities at or below the low-stock threshold of 10 units?

SELECT
    product_id,
    product_name,
    stock_quantity,
    product_status
FROM products
WHERE product_status = 'ACTIVE'
    AND stock_quantity <= 10
ORDER BY stock_quantity, product_name;


-- Q12. How does each product's current stock compare with units sold in non-cancelled, non-returned orders?

SELECT
    p.product_id,
    p.product_name,
    p.stock_quantity,
    COALESCE(SUM(
        CASE
            WHEN o.order_status NOT IN ('CANCELLED', 'RETURNED')
                THEN oi.quantity
            ELSE 0
        END
    ), 0) AS Units_Sold,
    CASE
        WHEN p.stock_quantity = 0 THEN 'Out of Stock'
        WHEN p.stock_quantity <= 10 THEN 'Low Stock'
        ELSE 'Stock Available'
    END AS Stock_Status
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id
GROUP BY
    p.product_id, p.product_name, p.stock_quantity
ORDER BY p.stock_quantity, Units_Sold DESC;


-- Q13. How Many Orders Fall Into Each Order Status, and What Is the Average Number of Units Per Order?

SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    ROUND(AVG(Order_Item_Count.Item_Count), 2) AS Average_Units_Per_Order
FROM orders AS o
LEFT JOIN (
    SELECT
        order_id,
        SUM(quantity) AS Item_Count
    FROM order_items
    GROUP BY order_id
) AS Order_Item_Count
    ON o.order_id = Order_Item_Count.order_id
GROUP BY o.order_status
ORDER BY Total_Orders DESC;


-- Q14. How do transaction counts, total payment amounts, and average payment amounts compare across payment statuses?

SELECT
    payment_status,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(payment_amount), 2) AS Total_Payment_Amount,
    ROUND(AVG(payment_amount), 2) AS Average_Payment_Amount
FROM payments
GROUP BY payment_status
ORDER BY Total_Payment_Amount DESC;


-- Q15. Which Eligible Sales Orders Have a Difference Greater Than 0.01 Between Calculated Net Merchandise Value and Recorded Payment Amount?

SELECT
    o.order_id,
    o.order_status,
    o.payment_status,
    ROUND(
        SUM(oi.quantity * oi.unit_price - oi.discount), 2
    ) AS Calculated_Order_Value,
    ROUND(COALESCE(MAX(p.payment_amount), 0), 2) AS Recorded_Payment,
    ROUND(
        SUM(oi.quantity * oi.unit_price - oi.discount)
        - COALESCE(MAX(p.payment_amount), 0), 2
    ) AS Payment_Difference
FROM orders AS o
INNER JOIN order_items AS oi
    ON o.order_id = oi.order_id
LEFT JOIN payments AS p
    ON o.order_id = p.order_id
WHERE o.order_status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY
    o.order_id,
    o.order_status,
    o.payment_status
HAVING ABS(
    SUM(oi.quantity * oi.unit_price - oi.discount)
    - COALESCE(MAX(p.payment_amount), 0)
) > 0.01
ORDER BY o.order_id;
