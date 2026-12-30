-- first i removed all the empty columns , when i was importing the data.
-- next i changed column names by using alter condition.

alter table customers
rename column `ï»¿customer_id` to customer_id;

alter table order_details
rename column `ï»¿order_id` to order_id;

alter table orders
rename column `ï»¿order_id` to order_id;

alter table products
rename column `ï»¿product_id` to product_id;

-- next i checked null values in each column

desc customers;
desc order_details;
desc orders;
 -- i saw order date is in text column
alter table orders
modify column order_date date;
desc orders;
desc products;

/*1. Identify the top 3 cities with the highest number of customers to determine key markets 
 for targeted marketing and logistic optimization.
 Use the “Customers” Table. Return the result table limited to top 3 locations in descending order*/
 
 select location, count(*) as no_of_customers
 from customers
 group by location
 order by no_of_customers desc
 limit 3;
 
 /* 2.Determine how many customers fall into each order frequency category based on the number of orders they have placed.
Using the Orders table, calculate the number of customers who placed 1 order, 2 orders, 3 orders, etc.
Return a table showing:
The number of orders placed
The count of customers who placed that many orders
Sort the results by NumberOfOrders in ascending order.*/

WITH cte AS (
    SELECT customer_id, COUNT(order_id) AS numberoforders
    FROM orders
    GROUP BY customer_id
)
select numberoforders, COUNT(customer_id) as customercount
from cte
group by numberoforders
order by numberoforders asc;

/* 3. Identify products where the average purchase quantity per order is 2 but with a high total revenue, 
suggesting premium product trends.
Hint:
Use “OrderDetails”.
Return the result table which includes average quantity and the total revenue in descending order*/

select product_id, avg(quantity) as avgquantity, sum(quantity*price_per_unit) as totalrevenue
from order_details
group by product_id
having avg(quantity) = 2
order by totalrevenue desc;


/*4.For each product category, calculate the unique number of customers purchasing from it. 
This will help understand which categories have wider appeal across the customer base.
Hint:
Use the “Products”, “OrderDetails” and “Orders” table.
Return the result table which will help you count the unique number of customers in descending order*/

select p.category, count(distinct o.customer_id) as unique_customers
from products p join order_details od 
on p.product_id=od.product_id
join orders o 
on od.order_id=o.order_id
group by p.category
order by unique_customers desc;

/*5.Analyze the month-on-month percentage change in total sales to identify growth trends.
Hint:
Use the “Orders” table.
Return the result table which will help you get the month (YYYY-MM), Total Sales and Percent Change of the total amount (Present month value- Previous month value/ Previous month value)*100.
The resulting change in percentage should be rounded to 2 decimal places*/

WITH MonthlySales AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
           SUM(total_amount) AS totalsales
    FROM Orders
    GROUP BY month
)
SELECT month,
       totalsales,
       ROUND(((totalsales - LAG(totalsales) OVER (ORDER BY month)) / LAG(totalsales) OVER (ORDER BY month)) * 100, 2) AS percentchange
FROM MonthlySales;

/*6.Examine how the average order value changes month-on-month. Insights can guide pricing and promotional strategies to enhance order value.
Hint:
Use the “Orders” Table.
Return the result table which will help you get the month (YYYY-MM), 
Average order value and Change in the average order value (Present month value- Previous month value).
Round the average order value to two decimal places before calculating the month-on-month change.
Also nhe resulting AvgOrderValue and ChangeInValue columns should both be rounded to two decimal places, 
and the final results should be ordered in descending order of ChangeInValue*/

with cte as(select date_format(order_date, '%Y-%m') as month, round(avg(total_amount),2) as avgordervalue
from orders
group by date_format(order_date, '%Y-%m')
),
cte2 as
(select month, avgordervalue, lag(avgordervalue) over(order by month) as previousvalue
from cte
)
select month, avgordervalue, round((avgordervalue-previousvalue),2) as changeinvalue
from cte2
order by changeinvalue desc;

/*Based on sales data, identify products with the fastest turnover rates, 
suggesting high demand and the need for frequent restocking.
Hint:
Use the “OrderDetails” table.
Return the result table limited to top 5 product according to the SalesFrequency column in descending order*/
SELECT product_id, COUNT(order_id) AS SalesFrequency
FROM Order_Details
GROUP BY product_id
order by SalesFrequency desc
limit 5;

/*List products purchased by less than 40% of the customer base, 
indicating potential mismatches between inventory and customer interest.
Hint:
Use the “Products”, “Orders”, “OrderDetails” and “Customers” table.
Return the result table which will help you get the product names along with the count of unique customers 
who belong to the lower 40% of the customer pool.*/
with cte as( 
select p.product_id, p.name, count(distinct c.customer_id) as uniquecustomercount
from products p
join order_details od on p.product_id=od.product_id
join orders o on od.order_id=o.order_id
join customers c on o. customer_id=c.customer_id
group by p.product_id, p.name)

SELECT *
FROM cte
WHERE uniquecustomercount < (SELECT COUNT(*) FROM customers) * 0.40; 

/*Evaluate the month-on-month growth rate in the customer base to understand the effectiveness of marketing campaigns 
and market expansion efforts.
Hint:
Use the “Orders” table.
Return the result table which will help you get the count of the number of customers who made the first purchase on monthly basis.
The resulting table should be ascendingly ordered according to the month.*/
WITH customer_first_month AS (
  SELECT
    DATE_FORMAT(MIN(order_date), '%Y-%m') AS firstpurchasemonth
  FROM orders
  GROUP BY customer_id
)
SELECT
  firstpurchasemonth,
  COUNT(*) AS totalnewcustomers
FROM customer_first_month
GROUP BY firstpurchasemonth
ORDER BY firstpurchasemonth ASC;

/*Identify the months with the highest sales volume, aiding in planning for stock levels, marketing efforts, 
and staffing in anticipation of peak demand periods.
Hint:
Use the “Orders” table.
Return the result table which will help you get the month (YYYY-MM) and the Total sales made by the company limiting to top 3 months.
The resulting table should be in descending order suggesting the highest sales month.*/
select date_format(order_date, '%Y-%m') as month, sum(total_amount) as totalsales
from orders
group by date_format(order_date, '%Y-%m')
order by totalsales desc
limit 3;






