drop schema if exists da_store cascade;
create schema da_store;
set search_path to da_store, public;
create table customers (
	customer_id int primary key,
	customer_name varchar(100) not null,
	city varchar(50) not null,
	signup_date date not null
);
CREATE TABLE categories (
    category_id      INT PRIMARY KEY,
    category_name    VARCHAR(50) NOT NULL
);
CREATE TABLE products (
    product_id       INT PRIMARY KEY,
    product_name     VARCHAR(100) NOT NULL,
    category_id      INT NOT NULL REFERENCES categories(category_id),
    unit_cost        NUMERIC(10,2) NOT NULL,
    list_price       NUMERIC(10,2) NOT NULL
);
CREATE TABLE orders (
    order_id         INT PRIMARY KEY,
    customer_id      INT NOT NULL REFERENCES customers(customer_id),
    order_date       DATE NOT NULL,
    sales_channel    VARCHAR(20) NOT NULL,
    order_status     VARCHAR(20) NOT NULL
);


-- =========================
-- 5) order_items
-- =========================
CREATE TABLE order_items (
    order_item_id    INT PRIMARY KEY,
    order_id         INT NOT NULL REFERENCES orders(order_id),
    product_id       INT NOT NULL REFERENCES products(product_id),
    quantity         INT NOT NULL CHECK (quantity > 0),
    unit_price       NUMERIC(10,2) NOT NULL,
    discount_pct     NUMERIC(5,2) NOT NULL CHECK (discount_pct >= 0 AND discount_pct <= 1)
);
CREATE TABLE returns (
    return_id        INT PRIMARY KEY,
    order_item_id    INT NOT NULL REFERENCES order_items(order_item_id),
    return_date      DATE NOT NULL,
    return_qty       INT NOT NULL CHECK (return_qty > 0),
    return_reason    VARCHAR(100) NOT NULL
);
INSERT INTO customers (customer_id, customer_name, city, signup_date) VALUES
(1, 'Ananya Das',   'Kolkata',   '2025-01-10'),
(2, 'Rahul Sen',    'Mumbai',    '2025-01-15'),
(3, 'Priya Nair',   'Bengaluru', '2025-02-01'),
(4, 'Arjun Mehta',  'Delhi',     '2025-02-12'),
(5, 'Neha Roy',     'Kolkata',   '2025-03-03'),
(6, 'Vikram Singh', 'Pune',      '2025-03-15'),
(7, 'Sara Khan',    'Hyderabad', '2025-03-20'),
(8, 'Imran Ali',    'Chennai',   '2025-04-05');
INSERT INTO categories (category_id, category_name) VALUES
(1, 'Electronics'),
(2, 'Home'),
(3, 'Accessories'),
(4, 'Fitness');
INSERT INTO products (product_id, product_name, category_id, unit_cost, list_price) VALUES
(101, 'Wireless Mouse', 3,  400.00,   700.00),
(102, 'Mechanical Keyboard', 3, 900.00, 1500.00),
(103, '24-inch Monitor', 1, 7000.00, 11000.00),
(104, 'Desk Lamp', 2, 600.00, 1200.00),
(105, 'Water Bottle', 4, 150.00, 350.00),
(106, 'Yoga Mat', 4, 500.00, 900.00),
(107, 'Laptop Stand', 2, 800.00, 1400.00),
(108, 'USB-C Hub', 1, 1200.00, 2200.00);
INSERT INTO orders (order_id, customer_id, order_date, sales_channel, order_status) VALUES
(1001, 1, '2025-04-01', 'App',   'Delivered'),
(1002, 2, '2025-04-02', 'Web',   'Delivered'),
(1003, 1, '2025-04-03', 'Store', 'Cancelled'),
(1004, 3, '2025-04-05', 'Web',   'Delivered'),
(1005, 4, '2025-04-06', 'App',   'Delivered'),
(1006, 5, '2025-04-08', 'Web',   'Delivered'),
(1007, 2, '2025-04-10', 'App',   'Delivered'),
(1008, 6, '2025-04-11', 'Web',   'Delivered'),
(1009, 7, '2025-04-12', 'Store', 'Delivered'),
(1010, 8, '2025-04-14', 'App',   'Delivered'),
(1011, 3, '2025-04-15', 'Web',   'Delivered'),
(1012, 5, '2025-04-16', 'App',   'Cancelled');
INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price, discount_pct) VALUES
(1,  1001, 101, 2,   700.00, 0.00),
(2,  1001, 105, 1,   350.00, 0.10),
(3,  1002, 103, 1, 11000.00, 0.05),
(4,  1002, 108, 1,  2200.00, 0.00),
(5,  1003, 102, 1,  1500.00, 0.00),
(6,  1004, 106, 2,   900.00, 0.15),
(7,  1004, 105, 3,   350.00, 0.00),
(8,  1005, 107, 1,  1400.00, 0.00),
(9,  1005, 104, 2,  1200.00, 0.20),
(10, 1006, 101, 1,   700.00, 0.00),
(11, 1006, 102, 1,  1500.00, 0.10),
(12, 1007, 103, 1, 11000.00, 0.10),
(13, 1008, 106, 1,   900.00, 0.00),
(14, 1008, 105, 2,   350.00, 0.00),
(15, 1009, 104, 1,  1200.00, 0.00),
(16, 1009, 107, 1,  1400.00, 0.05),
(17, 1010, 108, 2,  2200.00, 0.00),
(18, 1011, 101, 1,   700.00, 0.00),
(19, 1011, 106, 1,   900.00, 0.00),
(20, 1012, 103, 1, 11000.00, 0.00);
INSERT INTO returns (return_id, order_item_id, return_date, return_qty, return_reason) VALUES
(1, 3,  '2025-04-09', 1, 'Damaged'),
(2, 7,  '2025-04-11', 1, 'Not Needed'),
(3, 17, '2025-04-20', 1, 'Wrong Item');