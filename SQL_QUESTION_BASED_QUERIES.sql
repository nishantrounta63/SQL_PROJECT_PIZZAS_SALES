-- Basic:
-- Retrieve the total number of orders placed.
SELECT COUNT(order_id) AS Total_Order FROM orders; 
SELECT  count(od.quantity) AS total_order FROM orders o
JOIN order_details od
ON o.order_id = od.order_id;

-- Calculate the total revenue generated from pizza sales-- 

SELECT ROUND(SUM(od.quantity*p.price),2) AS Total_revenue 
FROM order_details od
JOIN pizzas p
ON od.pizza_id = p.pizza_id;

-- Identify the highest-priced pizza.
SELECT  pt.name, p.price FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
ORDER BY price desc
LIMIT 1;  


-- Identify the most common pizza size ordered.
SELECT p.size, COUNT(od.order_details_id) AS SIZE_ORDERED
FROM pizzas p 
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY SIZE_ORDERED DESC
LIMIT 1;

-- List the top 5 most ordered pizza types along with their quantities.

SELECT pt.name, SUM(od.quantity) AS common_quantity 
FROM pizza_types pt
JOIN pizzas z
ON pt.pizza_type_id = z.pizza_type_id
JOIN order_details od
ON z.pizza_id = od.pizza_id
GROUP BY pt.name
ORDER BY common_quantity DESC
LIMIT 5;

-- Intermediate:
-- Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT pt.category,SUM(od.quantity) AS common_quantity
FROM pizza_types pt
JOIN pizzas z
ON pt.pizza_type_id = z.pizza_type_id
JOIN order_details od
ON z.pizza_id = od.pizza_id
GROUP BY pt.category 
ORDER BY common_quantity DESC;

-- Determine the distribution of orders by hour of the day.

SELECT hour(order_time) AS TIME_TAKEN, COUNT(order_id) AS ORDER_COUNT
FROM orders
GROUP BY Time_TAKEN;

-- Join relevant tables to find the category-wise distribution of pizzas

SELECT category,COUNT(*) AS CATEGORY_COUNT 
FROM pizza_types
GROUP BY category; 

-- Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT ROUND(AVG(quantity),0) FROM
(SELECT o.order_date ,sum(od.quantity) AS quantity
FROM orders o
JOIN order_details od
ON o.order_id = od.order_id
GROUP BY o.order_date) AS order_quantity;

-- Determine the top 3 most ordered pizza types based on revenue.
SELECT pt.name ,sum(p.price*od.quantity) AS REVANUE
FROM pizza_types pt 
JOIN  pizzas p 
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY pt.name
ORDER BY REVANUE desc
LIMIT 3;

-- Advanced:
-- Calculate the percentage contribution of each pizza type to total revenue.

SELECT pt.category ,ROUND(sum(p.price*od.quantity) /(SELECT SUM(p2.price *od2.quantity) AS total_sales
FROM pizzas p2
JOIN order_details od2
ON p2.pizza_id = od2.pizza_id) *100,2) AS REVANUE_percentage

FROM pizza_types pt 
JOIN  pizzas p 
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY pt.category
ORDER BY REVANUE_percentage desc;

-- Analyze the cumulative revenue generated over time.
SELECT order_date,sum(REVANUE) OVER(order by order_date) AS cum_revanue
FROM

(SELECT o.order_date ,sum(p.price*od.quantity) AS REVANUE
FROM pizzas p 
JOIN  order_details od
ON p.pizza_id = od.pizza_id
JOIN orders o
ON o.order_id = od.order_id
GROUP BY o.order_date ) AS sales
