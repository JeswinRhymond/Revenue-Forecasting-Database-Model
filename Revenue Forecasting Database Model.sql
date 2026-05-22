-- 1. DATABASE SETUP

CREATE DATABASE revenue_forecasting_advanced;
USE revenue_forecasting_advanced;

-- 2. TABLE CREATION (NORMALIZED DESIGN)

-- Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50),
    signup_date DATE
);

-- Categories Table
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50)
);

-- Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category_id INT,
    price DECIMAL(10,2),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Orders Table (NEW - Advanced Design)
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Order Details Table (Normalization)
CREATE TABLE order_details (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    total_amount DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Forecast Table
CREATE TABLE revenue_forecast (
    forecast_id INT AUTO_INCREMENT PRIMARY KEY,
    forecast_month DATE,
    predicted_revenue DECIMAL(12,2)
);

-- 3. INSERT DATA

-- Categories
INSERT INTO categories VALUES
(1,'Electronics'),
(2,'Fashion'),
(3,'Accessories');

-- Customers (30+ rows)
INSERT INTO customers VALUES
(1,'Arun','Chennai','2023-01-10'),
(2,'Bala','Mumbai','2023-02-15'),
(3,'Charan','Delhi','2023-03-12'),
(4,'Divya','Chennai','2023-04-01'),
(5,'Esha','Bangalore','2023-04-15'),
(6,'Farhan','Hyderabad','2023-05-10'),
(7,'Gokul','Chennai','2023-06-12'),
(8,'Hari','Mumbai','2023-07-19'),
(9,'Isha','Delhi','2023-08-25'),
(10,'John','Pune','2023-09-05'),
(11,'Kiran','Chennai','2023-09-15'),
(12,'Lakshmi','Bangalore','2023-10-10'),
(13,'Manoj','Hyderabad','2023-10-22'),
(14,'Nisha','Delhi','2023-11-01'),
(15,'Om','Mumbai','2023-11-18'),
(16,'Priya','Chennai','2023-12-02'),
(17,'Qadir','Pune','2023-12-15'),
(18,'Ravi','Chennai','2024-01-10'),
(19,'Sneha','Bangalore','2024-01-25'),
(20,'Tarun','Hyderabad','2024-02-10'),
(21,'Usha','Delhi','2024-02-20'),
(22,'Varun','Mumbai','2024-03-01'),
(23,'Waseem','Chennai','2024-03-15'),
(24,'Xavier','Pune','2024-03-25'),
(25,'Yamini','Bangalore','2024-04-05'),
(26,'Zaid','Hyderabad','2024-04-15'),
(27,'Amit','Delhi','2024-05-01'),
(28,'Bhavya','Mumbai','2024-05-10'),
(29,'Chetan','Chennai','2024-05-20'),
(30,'Deepa','Pune','2024-06-01');

-- Products
INSERT INTO products VALUES
(1,'Laptop',1,60000),
(2,'Mobile',1,30000),
(3,'Headphones',1,2000),
(4,'TV',1,50000),
(5,'Shoes',2,3000),
(6,'Shirt',2,1500),
(7,'Watch',3,5000),
(8,'Bag',3,2000);

-- Orders
INSERT INTO orders VALUES
(1,1,'2024-01-05'),
(2,2,'2024-01-06'),
(3,3,'2024-01-07'),
(4,4,'2024-01-08'),
(5,5,'2024-01-09'),
(6,6,'2024-01-10'),
(7,7,'2024-01-11'),
(8,8,'2024-01-12'),
(9,9,'2024-02-01'),
(10,10,'2024-02-02');

-- Order Details
INSERT INTO order_details(order_id, product_id, quantity, price, total_amount) VALUES
(1,1,1,60000,60000),
(2,2,2,30000,60000),
(3,3,3,2000,6000),
(4,4,1,50000,50000),
(5,5,2,3000,6000),
(6,6,4,1500,6000),
(7,7,1,5000,5000),
(8,8,3,2000,6000),
(9,1,1,60000,60000),
(10,2,1,30000,30000);

-- Generate more data (simulate large dataset)
INSERT INTO order_details(order_id, product_id, quantity, price, total_amount)
SELECT order_id, product_id, quantity,
price, total_amount
FROM order_details;

-- 4. INDEXING (PERFORMANCE)

CREATE INDEX idx_customer ON orders(customer_id);
CREATE INDEX idx_product ON order_details(product_id);


-- 5. BASIC QUERIES

-- Total Revenue
SELECT SUM(total_amount) AS total_revenue FROM order_details;

-- Revenue per Customer
SELECT c.customer_name, SUM(od.total_amount) revenue
FROM order_details od
JOIN orders o ON od.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name;


-- 6. ADVANCED ANALYTICS

-- Monthly Revenue
SELECT DATE_FORMAT(o.order_date,'%Y-%m') month,
SUM(od.total_amount) revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
GROUP BY month;

-- Ranking Products
SELECT p.product_name,
SUM(od.quantity) total_sold,
RANK() OVER (ORDER BY SUM(od.quantity) DESC) rnk
FROM order_details od
JOIN products p ON od.product_id = p.product_id
GROUP BY p.product_name;

-- Running Total
SELECT o.order_date,
SUM(od.total_amount) OVER (ORDER BY o.order_date) running_total
FROM orders o
JOIN order_details od ON o.order_id = od.order_id;


-- 7. VIEWS

CREATE VIEW top_products AS
SELECT p.product_name, SUM(od.quantity) total_sold
FROM order_details od
JOIN products p ON od.product_id = p.product_id
GROUP BY p.product_name;


-- 8. STORED PROCEDURE

DELIMITER //
CREATE PROCEDURE get_monthly_revenue()
BEGIN
SELECT DATE_FORMAT(o.order_date,'%Y-%m') month,
SUM(od.total_amount) revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
GROUP BY month;
END //
DELIMITER ;


-- 9. TRIGGER


DELIMITER //
CREATE TRIGGER calc_total
BEFORE INSERT ON order_details
FOR EACH ROW
BEGIN
SET NEW.total_amount = NEW.quantity * NEW.price;
END //
DELIMITER ;


-- 10. FORECASTING (ADVANCED)


INSERT INTO revenue_forecast (forecast_month, predicted_revenue)
SELECT 
    DATE_ADD((SELECT MAX(order_date) FROM orders), INTERVAL 1 MONTH),
    AVG(monthly_revenue)
FROM (
    SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS m,
           SUM(od.total_amount) AS monthly_revenue
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY m
) t;

SELECT * FROM revenue_forecast;

-- 11. BUSINESS INSIGHTS QUERIES

-- Top 3 Customers
SELECT c.customer_name, SUM(od.total_amount) spending
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_details od ON o.order_id = od.order_id
GROUP BY c.customer_name
ORDER BY spending DESC
LIMIT 3;

-- Best Category
SELECT cat.category_name,
SUM(od.total_amount) revenue
FROM order_details od
JOIN products p ON od.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
GROUP BY cat.category_name
ORDER BY revenue DESC;


-- END PROJECT
