# HARTWELL — E-Commerce Sales & Profitability Analytics Using MySQL

## 1. Project Overview

HARTWELL is an SQL-based data analytics portfolio project designed to analyze e-commerce sales performance, customer purchasing behavior, product performance, payment records, and profitability.

Built using MySQL, the project transforms relational business data into meaningful reports through SQL queries, aggregations, joins, subqueries, Common Table Expressions (CTEs), window functions, and advanced database objects.

The project follows a business-oriented approach, focusing on data accuracy, relational integrity, and actionable insights to support data-driven decision-making.

## 2. Project Objectives

- Analyze sales performance across products and categories.
- Identify top-performing products and valuable customers.
- Evaluate sales value, discounts, product costs, and profitability.
- Examine order statuses and payment performance.
- Analyze customer purchasing patterns and product demand.
- Develop business reports using SQL.
- Apply data validation and integrity checks.
- Demonstrate practical SQL skills through a structured portfolio project.

## 3. Tools and Technologies

- **Database:** MySQL
- **SQL Development Environment:** MySQL Workbench
- **Code Editor:** Visual Studio Code
- **Version Control:** Git and GitHub
- **Documentation:** Markdown and MySQL Workbench EER Diagram

## 4. Database Design

The HARTWELL database consists of six core relational tables.

| Table | Description |
|---|---|
| `categories` | Stores product category information. |
| `customers` | Stores customer details and registration information. |
| `products` | Stores product names, categories, selling prices, costs, and stock quantities. |
| `orders` | Stores customer orders, order dates, and order and payment statuses. |
| `order_items` | Stores the products associated with each order, including quantities, unit prices, and discounts. |
| `payments` | Stores payment amounts, methods, statuses, dates, and transaction references. |

### Entity Relationships

The database uses primary keys and foreign keys to maintain relationships between its core tables.

- `categories` → `products`
- `customers` → `orders`
- `orders` → `order_items`
- `products` → `order_items`
- `orders` → `payments`

The database also includes supporting objects for advanced SQL practice, including views, stored procedures, triggers, and additional tables.

**ER Diagram:** See [`Documentation/Hartwell_ER_Diagram.png`](Documentation/Hartwell_ER_Diagram.png) for the visual database structure.

The editable MySQL Workbench model is available at `Documentation/Hartwell_ER_Diagram.mwb`.

## 5. Dataset Overview

The six core tables contain **1,253 records** in total.

| Table | Record Count |
|---|---:|
| Categories | 8 |
| Customers | 80 |
| Products | 40 |
| Orders | 250 |
| Order Items | 625 |
| Payments | 250 |
| **Total** | **1,253** |

The dataset supports analysis of customer orders, product demand, category performance, discounts, payments, and profitability.

## 6. SQL Concepts Covered

The project is organized into dedicated SQL files and folders covering the following concepts:

- Database and table creation
- Data insertion and retrieval
- SELECT queries
- Filtering, sorting, and conditional logic
- Aggregate functions and GROUP BY
- INNER JOIN and OUTER JOIN concepts
- Subqueries
- Set operations
- Common Table Expressions (CTEs)
- Window functions
- Views
- Stored procedures
- Triggers
- Transaction management
- Business reports
- Sales and profitability analysis
- Data quality and integrity validation

## 7. Business Questions Addressed

The SQL analyses explore practical questions relevant to an e-commerce business, including:

- Which products generate the highest sales value?
- Which categories sell the most units?
- Which customers contribute the highest order-item value?
- How do product prices and costs affect profitability?
- How do discounts affect net sales value?
- Which products demonstrate stronger sales performance within their categories?
- How are orders distributed across different statuses?
- How do payment methods compare in recorded payment activity?
- How do monthly sales and category performance vary?
- Are order and payment records consistent?
- Are product stock and pricing data valid?
- How are gross order values distributed across value bands, how do inventory levels compare? 
- What is the average number of units sold, and which orders have payment reconciliation differences?

These questions are addressed through the query collections in the `Database` folder.

## 8. Business Rules and Calculation Logic

To maintain consistency across the analysis, the project applies the following business rules:

- Cancelled and returned orders are excluded from standard sales and profitability calculations.
- Net order-item value is calculated as quantity multiplied by unit price, minus the monetary discount.
- Payment analysis uses recorded payment amounts, methods, and statuses.
- Order and payment status consistency is checked between the `orders` and `payments` tables.
- Primary-key and foreign-key relationships are used to validate data integrity.

**Net Order-Item Value:**

`(Quantity × Unit Price) − Discount`

**Profitability Note:** Estimated profit is calculated as net sales minus estimated product costs, using the unit costs recorded in the `products` table. It represents product-level profitability and does not account for other operating expenses, taxes, or overheads.

This calculation treats the discount as a monetary amount rather than a percentage.

## 9. Data Quality and Validation

Data quality checks were performed to assess the reliability and consistency of the core dataset.

The checks included:

- Verification of expected record counts.
- Identification of products without valid categories.
- Identification of orders without valid customers.
- Identification of order items without valid orders or products.
- Identification of payments without valid orders.
- Detection of negative product prices.
- Detection of negative product costs.
- Detection of nonpositive order-item quantities.
- Detection of negative discounts.
- Detection of discounts exceeding gross order-item value.
- Reconciliation of order payment statuses with recorded payment statuses.

**Validation Result:** The validation queries executed for the conditions listed above returned zero issues in the checks performed.

This result applies only to the tested conditions and the dataset at the time of validation. It does not guarantee that every possible data-quality issue has been eliminated.

## 10. Project Structure

```text
HARTWELL/
│
├── Database/
│   ├── (1) Database, Table & Data/
│   ├── (2) Select_Queries/
│   ├── (3) Filtering_Queries/
│   ├── (4) Aggregate_Functions_Queries/
│   ├── (5) Join_Queries/
│   ├── (6) Subqueries_Queries/
│   ├── (7) Set_Operations/
│   ├── (8) Advanced Queries/
│   ├── (9) Business Reports/
│   └── (10) Analysis/
│
├── Documentation/
│   ├── Hartwell_ER_Diagram.mwb
│   └── Hartwell_ER_Diagram.png
│
└── README.md
```

Each SQL topic folder contains its corresponding query file and a results folder with saved query outputs.

The advanced queries collection includes additional results organized by database feature, such as views, stored procedures, triggers, transactions, and CTEs.

## 11. How to Run the Project

### Prerequisites

- MySQL Server
- MySQL Workbench

### Execution Steps

1. Clone or download the HARTWELL repository.
2. Open MySQL Workbench and connect to your MySQL Server instance.
3. Open and execute the following scripts in order:
   - `(1) Database.sql` — creates and selects the `Hartwell` database.
   - `(2) Table.sql` — creates the six core tables.
   - `(3) Data.sql` — inserts the dataset.
4. Open the relevant SQL topic files in the `Database` folder to explore the queries.
5. Execute the required query sections in MySQL Workbench and review the results.
6. Run advanced database-object scripts after the core tables and data have been created.
7. Refer to `Documentation/Hartwell_ER_Diagram.png` for the visual database structure. The editable MySQL Workbench model is also provided in the `Documentation` folder.

**Important:** Review each script before executing it. The database, table, and data scripts are intended to be run in sequence on an appropriate database setup. Do not rerun `Data.sql` against an already populated database, as duplicate-key errors may occur. Advanced scripts may create database objects or modify test data, so review their contents before rerunning them.

## 12. Project Outcome

HARTWELL demonstrates the practical application of SQL to relational database design, data validation, business reporting, and e-commerce sales and profitability analytics.

The project showcases the ability to organize business data, write analytical queries, validate data relationships, and investigate business questions using MySQL.

It serves as a SQL portfolio project for demonstrating database querying, analytical thinking, and data-driven problem-solving skills relevant to entry-level Data Analyst roles.

---

**Project:** HARTWELL — E-Commerce Sales & Profitability Analytics Using MySQL

**Primary Focus:** SQL | Data Analysis | Sales Performance | Profitability | Data Quality

ABCD
