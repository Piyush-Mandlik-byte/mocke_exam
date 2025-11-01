CREATE TABLE customers (
customer_id INT PRIMARY KEY,
customer_name VARCHAR(100) NOT NULL,
city VARCHAR(50)
)

INSERT INTO customers (customer_id, customer_name, city) VALUES
(1, 'Aarav Mehta', 'Delhi'),
(2, 'Riya Sharma', 'Mumbai'),
(3, 'Kabir Jain', 'Delhi'),
(4, 'Neha Verma', 'Pune')

SELECT * FROM customers

CREATE TABLE orders (
order_id INT PRIMARY KEY,
customer_id INT NOT NULL,
order_date DATE NOT NULL,
total_amount DECIMAL(10,2) NOT NULL,
status VARCHAR(20) NOT NULL,
FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
)

INSERT INTO orders (order_id, customer_id, order_date, total_amount, status) VALUES
(1001, 1, '2023-06-01', 4500.00, 'Delivered'),
(1002, 1, '2023-06-03', 5200.00, 'Delivered'),
(1003, 2, '2023-06-02', 3000.00, 'Delivered'),
(1004, 2, '2023-06-10', 3000.00, 'Cancelled'),
(1005, 3, '2023-06-05', 5200.00, 'Delivered'),
(1006, 3, '2023-06-06', 7000.00, 'Delivered'),
(1007, 4, '2023-06-09', 4000.00, 'Delivered')

select * from orders

CREATE TABLE payments 
payment_id VARCHAR(10) PRIMARY KEY,
order_id INT NOT NULL,
payment_date DATE NOT NULL,
payment_amount DECIMAL(10,2) NOT NULL,
FOREIGN KEY (order_id) REFERENCES orders(order_id))

INSERT INTO payments (payment_id, order_id, payment_date, payment_amount) VALUES
('P01', 1001, '2023-06-02', 4500.00),
('P02', 1002, '2023-06-01', 5200.00),
('P03', 1003, '2023-06-05', 3000.00),
('P04', 1006, '2023-06-08', 7000.00),
('P05', 1007, '2023-06-10', 4000.00)

SELECT * FROM payments

-- 1. Find orders where payment was done before the order date.

select order_date, payment_date from orders as o 
inner join payments as p 
on o.order_id = p.order_id
where payment_date < order_date 

-- 2. Show orders that have the same total_amount but belong to different customers.

SELECT order_id, customer_id, total_amount
FROM orders
WHERE total_amount IN (
  SELECT total_amount
  FROM orders
  GROUP BY total_amount
  HAVING COUNT(DISTINCT customer_id) > 1
)
ORDER BY total_amount;

--3. Show customer name, order date, total amount, and payment amount (include NULL if no payment).

SELECT * FROM customers
select * from orders

select customer_name,order_date,total_amount,payment_amount from customers as c
inner join orders as o
on o.order_id=c.customer_id
left join payments as p 
on o.order_id=p.order_id 

--4. Show customers who made payment but order was cancelled.

select * from orders
SELECT DISTINCT 
    c.customer_name,
    o.order_id,
    o.order_date,
    p.payment_amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id
WHERE o.status = 'Cancelled';

--5.Find customers who spent more than the average of all customers.

SELECT 
    c.customer_name,
    SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN payments p ON o.order_id = p.order_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.total_amount) > (
    SELECT AVG(total_spent)
    FROM (
        SELECT SUM(o.total_amount) AS total_spent
        FROM customers c
        JOIN orders o ON c.customer_id = o.customer_id
        LEFT JOIN payments p ON o.order_id = p.order_id
        GROUP BY c.customer_id
    ) AS customer_totals
);
-- 6.Find customers whose total spending is greater than Riya Sharma’s spending.

 select * from orders where total_amount > 3000

--7.Show difference between each order and previous order of same customer.

SELECT 
    o.order_id,
    o.customer_id,
    o.order_date,
    o.total_amount,
    LAG(o.total_amount) OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS previous_order_amount,
    o.total_amount - LAG(o.total_amount) OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS difference
FROM orders o
ORDER BY o.customer_id, o.order_date;

--8.Show next order date for each customer.

SELECT 
    o.customer_id,
    o.order_id,
    o.order_date,
    LEAD(o.order_date) OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS next_order_date
FROM orders o
ORDER BY o.customer_id, o.order_date;

--9. Rank customers within city by total amount.

--10.Find biggest drop in amount between 2 consecutive orders (per customer).

