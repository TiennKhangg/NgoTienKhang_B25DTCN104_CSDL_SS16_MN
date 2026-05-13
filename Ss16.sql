CREATE DATABASE Miniprojet_ss16;
USE Miniprojet_ss16;

-- Tạo bảng
CREATE TABLE customers(
	customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products(
	product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) CHECK (price >= 0),
    stock_quantity INT DEFAULT 0
);

CREATE TABLE orders(
	order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    total_amount DECIMAL(10,2) DEFAULT 0,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_details(
	detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT CHECK (quantity > 0),
    sub_total DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Insert thông tin
-- Thêm dữ liệu bảng customers
INSERT INTO customers(full_name, email, password) VALUES
('Nguyen Van A', 'vana@gmail.com', '123456'),
('Tran Thi B', 'thib@gmail.com', 'abcdef'),
('Le Van C', 'vanc@gmail.com', 'pass123'),
('Pham Thi D', 'thid@gmail.com', 'qwerty'),
('Hoang Van E', 'vane@gmail.com', '111111');

-- Thêm dữ liệu bảng products
INSERT INTO products(product_name, price, stock_quantity) VALUES
('Laptop Dell', 22000000, 10),
('iPhone 15', 28000000, 15),
('Tai nghe Bluetooth', 750000, 50),
('Bàn phím cơ', 1200000, 30),
('Chuột Gaming', 500000, 40);

INSERT INTO orders(customer_id, total_amount) VALUES
(1, 22750000),
(2, 28500000),
(3, 1700000),
(4, 22000000),
(5, 1250000);

INSERT INTO order_details(order_id, product_id, quantity, sub_total) VALUES
(1, 1, 1, 22000000),
(1, 3, 1, 750000),
(2, 2, 1, 28000000),
(2, 5, 1, 500000),
(3, 4, 1, 1200000),
(3, 5, 1, 500000),
(4, 1, 1, 22000000),
(5, 4, 1, 1200000),
(5, 5, 1, 50000);

-- F01 
CREATE VIEW view_customer_info AS
SELECT 
	customer_id,
    full_name,
    email
FROM customers;

-- F02
ALTER TABLE products
ADD FULLTEXT INDEX index_products(product_name)

-- F03
DELIMITER //
CREATE Procedure sp_register_customer
(
	IN full_name_IN varchar(100),
    IN email_IN varchar(100),
    IN password_IN varchar(255)
)
BEGIN
	IF EXISTS(
		SELECT *
        FROM customers
        WHERE email_IN = email
    ) THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ô trùng gmail kìa';
	ELSE
		INSERT INTO customers(full_name, email, password)
        VALUES(full_name_IN, email_IN, password_IN);
	END IF;
        
END //

DELIMITER ;

-- F04
DELIMITER //
CREATE Trigger tg_after_order_detail_insert
AFTER INSERT ON order_details
FOR EACH ROW
BEGIN
	UPDATE products
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE product_id = NEW.product_id;
END //
DELIMITER ;

-- F05
DELIMITER //

CREATE PROCEDURE sp_delete_customer(
    IN p_customer_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
    DELETE od
    FROM order_details od
    JOIN orders o ON od.order_id = o.order_id
    WHERE o.customer_id = p_customer_id;
    DELETE FROM orders
    WHERE customer_id = p_customer_id;
    DELETE FROM customers
    WHERE customer_id = p_customer_id;

    COMMIT;
END //
DELIMITER ;
