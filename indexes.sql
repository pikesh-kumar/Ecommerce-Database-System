CREATE DATABASE ecommerce_db;

USE ecommerce_db;

CREATE TABLE customers
(customer_id INT auto_increment primary key,
full_name varchar(100) not null unique,
email varchar(100) not null unique,
phone varchar(15) unique,
password varchar(255) not null,
created_at timestamp default current_timestamp
);


create table categories
(category_id int auto_increment primary key,
category_name varchar(100) not null unique
);


create table products
(product_id int auto_increment primary key,
category_id int not null,
product_name varchar(150) not null,
description text,
price decimal(10,2) not null check (price > 0),
stock int not null default 0 check (stock >= 0),
created_at timestamp default current_timestamp,

constraint fk_product_category
      foreign key (category_id)
	  references categories(category_id)
      on update cascade
      on delete restrict
);

create table orders
(
order_id int auto_increment primary key,
customer_id int not null,
order_date datetime default current_timestamp,
total_amount decimal(10,2) default 0,
status enum('Pending', 'Confirmed', 'Shippped', 'Delivered', 'Canelled')
default 'Pending',

constraint fk_order_customer
foreign key (customer_id)
references customers(customer_id)
on update cascade
on delete cascade

);



create table payments
(
payment_id int auto_increment primary key,
order_id int not null,
payment_method enum('UPI', 'Card', 'Net banking', 'COD'),
payment_status enum('Pending', 'Success', 'Failed')
default 'Pending',

constraint fk_payment_order
foreign key(order_id)
references orders(order_id)
on delete cascade


);


create table reviews
(
reviews_id int auto_increment primary key,
customer_id int not null,
product_id int not null,
rating int check(rating between 1 and 5),
comment text,

foreign key(customer_id)
references customers(customer_id),

foreign key(product_id)
references products(product_id)
);



CREATE TABLE order_items 
(
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK(quantity > 0),
    price DECIMAL(10,2) NOT NULL,
    
    CONSTRAINT fk_item_order
        FOREIGN KEY(order_id)
        REFERENCES orders(order_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_item_product
        FOREIGN KEY(product_id)
        REFERENCES products(product_id)
        ON DELETE CASCADE
);


create table addresses
(
address_id int auto_increment primary key,
customer_id int not null,
city varchar(100),
state varchar(100),
pincode varchar(10),

foreign key(customer_id)
references customers(customer_id)
on delete cascade
);



create table inventory
(
inventory_id int auto_increment primary key,
product_id int unique,
quantity int default 0,


foreign key(product_id)
references products(product_id)
on delete cascade

);


create table admins
(
admin_id int auto_increment primary key,
username varchar(100) unique,
password varchar(255) not null

);

insert into categories (category_name)
values
('Electronic'),
('Fashion'),
('Home & Kitchen'),
('Books'),
('Sports'),
('Beauty'),
('Toys'),
('Groceries');

insert into customers (full_name, email, phone, password)
value
('Rahul Kumar','rahul@gmail.com','9876543210','pass123'),
('Aman Singh','aman@gmail.com','9876543211','pass123'),
('Priya Sharma','priya@gmail.com','9876543212','pass123'),
('Neha Gupta','neha@gmail.com','9876543213','pass123'),
('Rohit Verma','rohit@gmail.com','9876543214','pass123');


insert into products(category_id, product_name, description, price, stock)
values
(1,'iPhone 15','Apple Smartphone',79999,20),
(1,'Samsung S24','Android Smartphone',74999,15),
(1,'Boat Earbuds','Wireless Earbuds',1999,100),
(2,'Nike Shoes','Running Shoes',4999,50),
(2,'Levis Jeans','Blue Denim',2499,40),
(3,'Mixer Grinder','Kitchen Appliance',3499,25),
(4,'SQL Master Book','Learn SQL',799,80),
(5,'Cricket Bat','English Willow',5999,30),
(6,'Face Wash','Skin Care',399,60),
(7,'Remote Car','Toy Car',899,45);


insert into inventory(product_id, quantity)
select product_id, stock
from products;


insert into admins(username, password)
values
('admin', 'admin123');


insert into orders (customer_id, total_amount, status)

values
(1,81998,'Delivered'),
(2,4999,'Delivered'),
(3,3499,'Pending'),
(4,799,'Confirmed'),
(5,76998,'Shippped');


insert into order_items (order_id, product_id, quantity, price)
values

(16,1,1,79999),
(16,3,1,1999),

(17,4,1,4999),

(18,6,1,3499),

(19,7,1,799),

(20,2,1,74999),
(20,9,5,399);

insert into payments (order_id, payment_method, payment_status)
values
(16,'UPI','Success'),
(17,'Card','Success'),
(18,'COD','Pending'),
(19,'UPI','Success'),
(20,'Net Banking','Success');

INSERT INTO reviews (customer_id,product_id,rating,comment) VALUES
(1,1,5,'Excellent phone'),
(2,4,4,'Comfortable shoes'),
(3,6,5,'Very useful'),
(4,7,4,'Great SQL book'),
(5,2,5,'Amazing flagship phone');


select * from customers;

select * from products;

select *
from products
where price > 5000;


SELECT p.product_name, c.category_name, p.price
FROM products p
JOIN categories c
ON p.category_id = c.category_id
WHERE c.category_name = 'Electronic';

SELECT
    o.order_id,
    c.full_name,
    o.order_date,
    o.total_amount,
    o.status
FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id;


SELECT
    oi.order_id,
    p.product_name,
    oi.quantity,
    oi.price
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id;


SELECT
    c.full_name,
    p.payment_method,
    p.payment_status
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN payments p
ON o.order_id = p.order_id;


SELECT SUM(total_amount) AS Total_Revenue
FROM orders;

SELECT AVG(price) AS Average_Price
FROM products;

SELECT
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM categories c
LEFT JOIN products p
ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name;


SELECT
    status,
    SUM(total_amount) AS revenue
FROM orders
GROUP BY status;


SELECT
    c.full_name,
    SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
HAVING SUM(o.total_amount) > 5000;


SELECT *
FROM products
ORDER BY price DESC
LIMIT 5;


SELECT
    product_name,
    stock
FROM products
WHERE stock < 30;


SELECT
    c.category_name,
    ROUND(AVG(p.price),2) AS average_price
FROM categories c
JOIN products p
ON c.category_id = p.category_id
GROUP BY c.category_name;


SELECT
    p.product_name,
    SUM(oi.quantity) AS quantity_sold
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY quantity_sold DESC;


SELECT
    p.product_name
FROM products p
LEFT JOIN order_items oi
ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;


SELECT *
FROM orders
WHERE status = 'Pending';


SELECT
    c.full_name,
    SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC
LIMIT 1;


CREATE VIEW customer_orders AS
SELECT
    o.order_id,
    c.full_name,
    c.email,
    o.order_date,
    o.total_amount,
    o.status
FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id;


SELECT * FROM customer_orders;


CREATE VIEW product_details AS
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock
FROM products p
JOIN categories c
ON p.category_id = c.category_id;


SELECT * FROM product_details;


CREATE VIEW payment_report AS
SELECT
    o.order_id,
    c.full_name,
    p.payment_method,
    p.payment_status,
    o.total_amount
FROM payments p
JOIN orders o
ON p.order_id = o.order_id
JOIN customers c
ON o.customer_id = c.customer_id;


SELECT * FROM payment_report;



CREATE VIEW product_reviews AS
SELECT
    pr.product_name,
    r.rating,
    r.comment,
    c.full_name
FROM reviews r
JOIN products pr
ON r.product_id = pr.product_id
JOIN customers c
ON r.customer_id = c.customer_id;


SELECT * FROM product_reviews;


SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';


DELIMITER $$

CREATE PROCEDURE AddCustomer(
    IN p_name VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(15),
    IN p_password VARCHAR(255)
)
BEGIN
    INSERT INTO customers(full_name,email,phone,password)
    VALUES(p_name,p_email,p_phone,p_password);
END $$

DELIMITER ;


CALL AddCustomer(
'Virat Kohli',
'virat@gmail.com',
'9876500000',
'virat123'
);


DELIMITER $$

CREATE PROCEDURE UpdateProductPrice(
    IN p_product_id INT,
    IN p_new_price DECIMAL(10,2)
)
BEGIN
    UPDATE products
    SET price = p_new_price
    WHERE product_id = p_product_id;
END $$

DELIMITER ;


CALL UpdateProductPrice(1,85000);



DELIMITER $$

CREATE PROCEDURE UpdateStock(
    IN p_product_id INT,
    IN p_stock INT
)
BEGIN
    UPDATE products
    SET stock = p_stock
    WHERE product_id = p_product_id;
END $$

DELIMITER ;


CALL UpdateStock(1,100);


DELIMITER $$

CREATE PROCEDURE CustomerOrders(
    IN p_customer_id INT
)
BEGIN
    SELECT
        o.order_id,
        o.order_date,
        o.total_amount,
        o.status
    FROM orders o
    WHERE o.customer_id = p_customer_id;
END $$

DELIMITER ;


CALL CustomerOrders(1);


DELIMITER $$

CREATE PROCEDURE CategoryProducts(
    IN p_category VARCHAR(100)
)
BEGIN
    SELECT
        p.product_name,
        p.price
    FROM products p
    JOIN categories c
        ON p.category_id = c.category_id
    WHERE c.category_name = p_category;
END $$

DELIMITER ;

CALL CategoryProducts('Electronics');


SHOW PROCEDURE STATUS
WHERE Db='ecommerce_db';



DELIMITER $$

CREATE TRIGGER trg_update_stock
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;
END $$

DELIMITER ;


SELECT product_name, stock
FROM products
WHERE product_id = 1;


INSERT INTO order_items(order_id, product_id, quantity, price)
VALUES(16,1,2,79999);


SELECT product_name, stock
FROM products
WHERE product_id = 1;


DELIMITER $$

CREATE TRIGGER trg_check_stock
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.stock < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock cannot be negative';
    END IF;
END $$

DELIMITER ;

UPDATE products
SET stock = -10
WHERE product_id = 1;


DELIMITER $$

CREATE TRIGGER trg_review_rating
BEFORE INSERT ON reviews
FOR EACH ROW
BEGIN
    IF NEW.rating < 1 OR NEW.rating > 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Rating must be between 1 and 5';
    END IF;
END $$

DELIMITER ;

INSERT INTO reviews(customer_id,product_id,rating,comment)
VALUES(1,1,10,'Bad Data');

SHOW TRIGGERS;


DELIMITER $$

CREATE FUNCTION CalculateGST(price DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN price * 0.18;
END $$

DELIMITER ;

SELECT
    product_name,
    price,
    CalculateGST(price) AS GST
FROM products;

DELIMITER $$

CREATE FUNCTION FinalPrice(price DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN price + (price * 0.18);
END $$

DELIMITER ;


SELECT
    product_name,
    price,
    FinalPrice(price) AS Final_Price
FROM products;


DELIMITER $$

CREATE FUNCTION AverageRating(p_product_id INT)
RETURNS DECIMAL(3,2)
DETERMINISTIC
BEGIN
    DECLARE avg_rating DECIMAL(3,2);

    SELECT AVG(rating)
    INTO avg_rating
    FROM reviews
    WHERE product_id = p_product_id;

    RETURN IFNULL(avg_rating, 0);
END $$

DELIMITER ;


SELECT
    product_name,
    AverageRating(product_id) AS Rating
FROM products;

SHOW FUNCTION STATUS
WHERE Db = 'ecommerce_db';



CREATE INDEX idx_customer_email
ON customers(email);

CREATE INDEX idx_product_name
ON products(product_name);

CREATE INDEX idx_order_date
ON orders(order_date);

CREATE INDEX idx_payment_status
ON payments(payment_status);


SHOW INDEX FROM customers;
SHOW INDEX FROM products;
SHOW INDEX FROM orders;
SHOW INDEX FROM payments;