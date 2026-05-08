CREATE DATABASE StoreDB;
USE StoreDB;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    gender BIT NOT NULL,
    birth_date DATE,
    email VARCHAR(100) UNIQUE
);
CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);
CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    `status` VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);
CREATE TABLE Order_Detail (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer(full_name, gender, birth_date, email) VALUES
('Nguyen Van A',1,'2000-05-10','a@gmail.com'),
('Tran Thi B',0,'1998-03-15','b@gmail.com'),
('Le Van C',1,'2005-09-20','c@gmail.com'),
('Pham Thi D',0,'2003-11-01','d@gmail.com'),
('Hoang Van E',1,'1995-07-07','e@gmail.com');
INSERT INTO Category(category_name) VALUES
('Điện tử'),
('Gia dụng'),
('Thời trang'),
('Sách'),
('Thể thao');
INSERT INTO Product(product_name, price, category_id) VALUES
('Laptop',20000000,1),
('Điện thoại',15000000,1),
('Máy giặt',9000000,2),
('Áo khoác',700000,3),
('Giày thể thao',1200000,5);
INSERT INTO Orders(customer_id, order_date, `status`) VALUES
(1,'2025-01-01','DONE'),
(2,'2025-01-05','DONE'),
(1,'2025-02-01','PENDING'),
(3,'2025-02-10','DONE'),
(4,'2025-03-01','CANCEL');
INSERT INTO Order_Detail(order_id, product_id, quantity, unit_price) VALUES
(1,1,1,20000000),
(1,2,1,15000000),
(2,3,1,9000000),
(4,5,2,1200000),
(5,4,1,700000);

UPDATE Product
SET price = 18000000
WHERE product_id = 1;
UPDATE Customer
SET email = 'newmail@gmail.com'
WHERE customer_id = 1;
DELETE FROM Order_Detail
WHERE order_detail_id = 5;

SELECT
    full_name AS HoTen,
    email AS Email,
    CASE
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nữ'
    END AS GioiTinh
FROM Customer;

SELECT
    full_name,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT
    o.order_id,
    c.full_name,
    o.order_date
FROM Orders o
INNER JOIN Customer c
ON o.customer_id = c.customer_id;

SELECT
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM Category c
INNER JOIN Product p
ON c.category_id = p.category_id
GROUP BY c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT *
FROM Product
WHERE price > (
    SELECT AVG(price)
    FROM Product
);

SELECT *
FROM Customer
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM Orders
);

SELECT
    c.category_name,
    SUM(od.quantity * od.unit_price) AS revenue
FROM Category c
INNER JOIN Product p
ON c.category_id = p.category_id
INNER JOIN Order_Detail od
ON p.product_id = od.product_id
GROUP BY c.category_name
HAVING SUM(od.quantity * od.unit_price) >
(
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT SUM(quantity * unit_price) AS total_revenue
        FROM Order_Detail
        GROUP BY product_id
    ) t
);

SELECT *
FROM Product p1
WHERE price = (
    SELECT MAX(p2.price)
    FROM Product p2
    WHERE p1.category_id = p2.category_id
);

SELECT full_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Orders
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id IN (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Điện tử'
            )
        )
    )
);