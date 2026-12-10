/* Question1: Explain how you would use GROUP BY and HAVING together to produce this report.
Why is HAVING more appropriate than WHERE for filtering on aggregated values? What would
break in your query if you replaced HAVING with WHERE?

SELECT
    restaurant_name,
    SUM(total_amount) AS total_revenue,
    COUNT(order_id) AS total_orders
FROM delivery_orders
WHERE MONTH(order_date) = MONTH(CURRENT_DATE - INTERVAL 1 MONTH)
  AND YEAR(order_date) = YEAR(CURRENT_DATE - INTERVAL 1 MONTH)
GROUP BY restaurant_name
HAVING SUM(total_amount) > 100000
   AND COUNT(order_id) >= 50;
   
   
Question: Which type of JOIN would you use to ensure all customers appear in the result,
including those with no orders? Justify your choice by comparing it with INNER JOIN, and explain
specifically what data would be lost if INNER JOIN were used instead.

SELECT
c.customer_id,
c.name,
o.order_id,
o.order_date,
o.amount
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id;
    
    
    
Question: Describe how you would write a subquery to find these agents. What type of
subquery is most appropriate here — scalar, row, or table — and why? What would happen if you
tried to place this subquery in the SELECT clause instead of the WHERE clause?
    
SELECT
agent_name,
AVG(delivery_time_mins) AS avg_delivery_time
FROM deliveries
GROUP BY agent_name
HAVING AVG(delivery_time_mins) < (
SELECT AVG(delivery_time_mins)
FROM deliveries
);


Question: Compare RANK() and DENSE_RANK() window functions for this use case. Which would
you choose and why? Provide a brief example showing how each function would number three
restaurants where two share the same revenue, and explain the practical impact of that
difference on the product team's report.


SELECT
restaurant_name,
total_revenue,
DENSE_RANK() OVER (
ORDER BY total_revenue DESC
) AS restaurant_rank
FROM restaurant_revenue;


Question: Explain how you would use CASE WHEN to generate this classification column. If a
customer's total spend is exactly Rs 5,000, which tier will they fall into, and how does the order of
your WHEN conditions control that outcome?

SELECT
customer_id,
customer_name,
total_spend,
CASE
WHEN total_spend > 5000 THEN 'Platinum'
WHEN total_spend >= 2000 THEN 'Gold'
ELSE 'Standard'
END AS customer_category
FROM customer_spending;


Question: Explain what a database index does at the engine level and why it would speed up
this specific query. Are there scenarios where adding an index could actually hurt performance?
What trade-off must you evaluate before indexing every column in a large table?

CREATE INDEX idx_customer_id
ON orders(customer_id);


Menu & Order Explorer
Write a series of SELECT queries on a food delivery orders table to retrieve, filter, and sort data
using core SQL clauses.
Create a table named food_orders with columns: order_id, customer_name,
restaurant_name, item_ordered, quantity, price_per_item, order_date, and city. Insert at
least 8 rows spanning at least 3 cities.
Write a query to retrieve all orders placed in the city of 'Mumbai', sorted by price_per_item in
descending order.
Write a query to return all distinct restaurant names that have received at least one order.
Write a query to list the top 5 most expensive individual orders using


SELECT *
FROM food_orders
WHERE city = 'Mumbai'
ORDER BY price_per_item DESC;


Task 2: Restaurant Revenue Summary
Use aggregate functions and GROUP BY with HAVING to produce a restaurant-level revenue
and order-count summary from a delivery orders table.
Create a table named delivery_orders with columns: order_id, restaurant_name, city,
total_amount, order_status, and order_date. Insert at least 10 rows covering at least 4
different restaurants.
Write a query using SUM, COUNT, and AVG to calculate total revenue, total orders, and average
order value per restaurant.
Add a HAVING clause to return only restaurants whose total revenue exceeds Rs 5,000.
Extend the SELECT list with a CASE WHEN expression that labels each qualifying restaurant as
'High Revenue' if total revenue is above Rs 10,000, or 'Moderate Revenue' otherwise.


SELECT
    restaurant_name,
    SUM(total_amount) AS total_revenue,
    COUNT(order_id) AS total_orders,
    AVG(total_amount) AS average_order_value,
    CASE
        WHEN SUM(total_amount) > 10000
            THEN 'High Revenue'
        ELSE 'Moderate Revenue'
    END AS revenue_category
FROM delivery_orders
GROUP BY restaurant_name
HAVING SUM(total_amount) > 5000;

Task 3: Customer–Order–Restaurant Joined Report
Write JOIN queries across three related tables — customers, restaurants, and orders — to
produce a combined order report that handles missing records gracefully.
Create three tables: customers (customer_id, name, city, phone), restaurants (restaurant_id,
name, cuisine_type, city), and orders (order_id, customer_id, restaurant_id, amount,
order_date). Insert at least 6 rows per table and intentionally include at least 2 customers who
have placed no orders.
Write an INNER JOIN query to list each order alongside the placing customer's name and the
fulfilling restaurant's name.
Write a LEFT JOIN query to list all customers — including those with no orders — with NULL
appearing in order columns where no order exists.
Add a WHERE condition to the joined result to show only orders where both the customer and
the restaurant belong to the same city


SELECT
 o.order_id,
c.name AS customer_name,
r.name AS restaurant_name,
o.amount,
o.order_date
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id
INNER JOIN restaurants r
ON o.restaurant_id = r.restaurant_id;



SELECT
c.customer_id,
c.name,
o.order_id,
o.amount
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id;



SELECT
o.order_id,
c.name AS customer_name,
r.name AS restaurant_name,
c.city,
o.amount
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id
INNER JOIN restaurants r
ON o.restaurant_id = r.restaurant_id
WHERE c.city = r.city;


Task 4: Delivery Agent Performance Ranking
Use a CTE, window functions, and a subquery together to rank delivery agents by speed and
flag those performing below the platform average.
Create a table named deliveries with columns: delivery_id, agent_name, restaurant_name,
delivery_time_mins, and order_date. Insert at least 10 rows across at least 4 delivery agents,
with varied delivery times.
Write a CTE named agent_stats that calculates each agent's average delivery time across all
their deliveries.
Using the CTE result, apply RANK() OVER (ORDER BY avg_delivery_time ASC) to rank agents
from fastest to slowest.
Add a scalar subquery to compute the overall platform average delivery time, then use CASE
WHEN in the final SELECT to label each agent 'On Track' if their average is at or below the
platform average, or 'Needs Improvement' if it is above.


WITH agent_stats AS (
SELECT
	agent_name,
	AVG(delivery_time_mins) AS avg_delivery_time
FROM deliveries
GROUP BY agent_name
),
ranked_agents AS (
SELECT
agent_name,
avg_delivery_time,
RANK() OVER (
ORDER BY avg_delivery_time ASC
) AS agent_rank
FROM agent_stats
)
SELECT
agent_name,
avg_delivery_time,
agent_rank,
(SELECT AVG(delivery_time_mins)
FROM deliveries) AS platform_avg,
CASE
WHEN avg_delivery_time <=
(SELECT AVG(delivery_time_mins)
FROM deliveries)
THEN 'On Track'
ELSE 'Needs Improvement'
END AS performance_status
FROM ranked_agents
ORDER BY agent_rank;




C Section C — Mini Capstone Project
Mini Project: Food Delivery Analytics — SQL Backend
Objective:
Build a complete SQL backend for a food delivery analytics system by designing a multi-table
schema and writing a suite of queries that combines JOINs, aggregations, window functions,
CASE WHEN classification, CTEs, and a saved View to answer real business questions.
Your project must:
Design a schema with at least four related tables: customers, restaurants, orders, and
delivery_agents. Define appropriate PRIMARY KEY and FOREIGN KEY constraints and insert at
least 10 rows per table with realistic food delivery data across at least 3 cities.
Write a revenue report query using GROUP BY, HAVING, and aggregate functions (SUM, COUNT,
AVG) that returns total orders and total revenue per restaurant, filtered to include only
restaurants with more than 3 orders.
Write a customer segmentation query using CASE WHEN to classify each customer as
'Platinum' (spend above Rs 5,000), 'Gold' (Rs 2,000–Rs 5,000), or 'Standard' (below Rs 2,000)
based on their total spend, ordered from highest to lowest spender.
Write a window function query using DENSE_RANK() OVER (PARTITION BY city ORDER BY
total_revenue DESC) to identify the top 3 performing restaurants in each city, and a separate
query using ROW_NUMBER() to find each customer's single most recent order.
Create a SQL VIEW named vw_daily_order_summary that JOINs all four tables and returns:
order_date, customer_name, restaurant_name, agent_name, order_amount, and
delivery_time_mins. Query the view to display only orders placed in the last 7 days.


1.Restaurant Revenue Report
SELECT
r.restaurant_name,
COUNT(o.order_id) AS total_orders,
SUM(o.order_amount) AS total_revenue,
AVG(o.order_amount) AS average_order_value
FROM restaurants r
INNER JOIN orders o
ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'Completed'
GROUP BY r.restaurant_id, r.restaurant_name
HAVING COUNT(o.order_id) > 3
ORDER BY total_revenue DESC;

2.Customer Segmentation
SELECT
c.customer_id,
c.customer_name,
COALESCE(SUM(
CASE
WHEN o.order_status = 'Completed'
THEN o.order_amount
ELSE 0
END
), 0) AS total_spend,
CASE
WHEN COALESCE(SUM(
CASE WHEN o.order_status = 'Completed'
THEN o.order_amount ELSE 0 END
), 0) > 5000
THEN 'Platinum'
WHEN COALESCE(SUM(
CASE WHEN o.order_status = 'Completed'
THEN o.order_amount ELSE 0 END
), 0) >= 2000
THEN 'Gold'
ELSE 'Standard'
END AS customer_segment
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spend DESC;

3.Top 3 Restaurants in Each City Using DENSE_RANK()

WITH restaurant_revenue AS (
SELECT
r.city,
r.restaurant_name,
SUM(o.order_amount) AS total_revenue
FROM restaurants r
INNER JOIN orders o
ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'Completed'
GROUP BY r.city, r.restaurant_id, r.restaurant_name
),
ranked_restaurants AS (
SELECT
city,
restaurant_name,
total_revenue,
DENSE_RANK() OVER (
PARTITION BY city
ORDER BY total_revenue DESC
) AS revenue_rank
FROM restaurant_revenue
)
SELECT *
FROM ranked_restaurants
WHERE revenue_rank <= 3
ORDER BY city, revenue_rank;

4.Each Customer's Most Recent Order Using ROW_NUMBER()

WITH customer_orders AS (
SELECT
c.customer_id,
c.customer_name,
o.order_id,
o.order_date,
o.order_amount,
ROW_NUMBER() OVER (
PARTITION BY c.customer_id
ORDER BY o.order_date DESC, o.order_id DESC
) AS rn
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
)
SELECT
customer_id,
customer_name,
order_id,
order_date,
order_amount
FROM customer_orders
WHERE rn = 1;


5.Create SQL VIEW

CREATE VIEW vw_daily_order_summary AS
SELECT
    o.order_date,
    c.customer_name,
    r.restaurant_name,
    da.agent_name,
    o.order_amount,
    o.delivery_time_mins
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
INNER JOIN restaurants r
    ON o.restaurant_id = r.restaurant_id
INNER JOIN delivery_agents da
    ON o.agent_id = da.agent_id;
    
    
    
Section D – AI-Augmented Learning
Step 1. Exact prompt given to AI

Write a MySQL query that finds the top 3 delivery agents per city for a food delivery platform, ranked by the number of completed orders, using window functions.

Include each agent's average delivery time alongside their rank.

Filter the result to include only agents who have completed more than 5 orders in that city.

Sort the final output by city name alphabetically and then by rank in ascending order.



Step 2. AI's Original Query and Corrected Query

I found that the original query applied the completed-orders filter after calculating the ranks, which could produce incorrect ranking results.

I corrected the query by applying the HAVING COUNT(o.order_id) > 5 condition inside the agent statistics CTE before using the RANK() window function.

I also ensured that ranking is performed separately for each city using PARTITION BY city.

AVG() automatically ignores NULL delivery times, preventing missing delivery times from affecting the average calculation.



Step 3. Debugging Note (3–4 lines)

I found that the original query applied the completed-orders filter after calculating the ranks, which could produce incorrect ranking results.

I corrected the query by applying the HAVING COUNT(o.order_id) > 5 condition inside the agent statistics CTE before using the RANK() window function.

I also ensured that ranking is performed separately for each city using PARTITION BY city.

AVG() automatically ignores NULL delivery times, preventing missing delivery times from affecting the average calculation.









