CREATE database pizzahut;

CREATE table orders(
order_id int not null,
order_date date not null,
order_time time not null,
primary key(order_id)
);
 CREATE table order_details(
 order_detail_id int not null,
 order_id int not null,
 pizza_id text not null,
 quantity int not null,
 primary key(order_detail_id)
 );
 
 -- Retrieve total number of order placed.
SELECT 
    COUNT(order_id) AS total_orders
FROM
    orders;
    
-- Calculate total revenue generated from pizza sales.
SELECT 
    ROUND(SUM(order_details.quantity * pizzas.price),
            2) AS total_revenue
FROM
    order_details
        JOIN
    pizzas ON pizzas.pizza_id = order_details.pizza_id;
    
    -- Identify highest priced pizza
SELECT 
    pizza_types.name, pizzas.price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY pizzas.price DESC
LIMIT 1;

-- find most commonly selled pizza size.
SELECT 
    pizzas.size,
    COUNT(order_details.order_detail_id) AS order_count
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizzas.size
ORDER BY order_count DESC
LIMIT 1;

-- top 5 most ordered pizza types along with their quantities.
SELECT pizza_types.name ,
sum(order_details.quantity) AS quantity
FROM pizza_types JOIN pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN order_details 
ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name 
ORDER BY quantity DESC 
LIMIT 5;

-- JOIN the necessary tables to find the total quantity of each pizza 
-- category ordered.
SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category
ORDER BY quantity DESC;

-- Determine the distributions of orders by hour of the day.
SELECT 
    HOUR(order_time) AS hour, COUNT(order_id) AS order_count
FROM
    orders
GROUP BY hour;

-- JOIN relevant tables to find the category wise distribution of the pizzas.
SELECT 
    category, COUNT(name)
FROM
    pizza_types
GROUP BY category;

-- GROUP BY the orders by date and calculate the average number of piizas
-- ordered per day.
SELECT 
    ROUND(AVG(quantity), 0) AS avg_pizza_ordered_per_day
FROM
    (SELECT 
        orders.order_date, SUM(order_details.quantity) AS quantity
    FROM
        orders
    JOIN order_details ON orders.order_id = order_details.order_id
    GROUP BY orders.order_date) AS order_quantity;

-- Determine the top 3 most ordered pizza types based on revenue.
SELECT 
    pizza_types.name,
    SUM(order_details.quantity * pizzas.price) AS revenue
FROM
    pizza_types
        JOIN
    pizzas ON pizzas.pizza_type_id = pizza_types.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY revenue DESC
LIMIT 3;

-- calculate the percentage contribution of each pizza type to total revenue.
SELECT 
    pizza_types.category,
    (SUM(order_details.quantity * pizzas.price) /
        (SELECT ROUND(SUM(od.quantity * p.price), 2)
         FROM order_details od
         JOIN pizzas p
         ON p.pizza_id = od.pizza_id
        ) * 100
    ) AS revenue_percentage
FROM pizza_types
JOIN pizzas
    ON pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN order_details
    ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category
ORDER BY revenue_percentage DESC;

-- ANALYSE cumulative revenue generated over time.
SELECT order_date,
SUM(revenue) OVER (order by order_date) AS cum_revenue 
FROM
(SELECT orders.order_date,
SUM(order_details.quantity * pizzas.price) AS revenue 
FROM order_details JOIN pizzas
ON order_details.pizza_id = pizzas.pizza_id 
JOIN orders 
ON orders.order_id = order_details.order_id
GROUP by orders.order_date) AS sales;

-- DETERMINE the top 3 most ordered pizza types based on revenue
-- for each pizza category.
SELECT name , revenue FROM
(SELECT category , name , revenue ,
rank() OVER(partition by category order by revenue desc)  AS rn
FROM 
(SELECT pizza_types.category , pizza_types.name,
SUM((order_details.quantity) * pizzas.price) AS revenue
from pizza_types JOIN pizzas
ON pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN order_details 
on order_details.pizza_id = pizzas.pizza_id 
GROUP by pizza_types.category, pizza_types.name) AS a) as b
WHERE rn <= 3;


 