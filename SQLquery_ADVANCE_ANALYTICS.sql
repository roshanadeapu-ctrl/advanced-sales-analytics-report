
USE DataWarehouseAnalytics

-- ADVANCE DATA ANALYTICS--

SELECT * FROM GOLD.dim_customers
SELECT * FROM GOLD.dim_products
SELECT * FROM GOLD.fact_sales

-- CHANGE OVER TIME ANALYSIS.TRENDS
--HOW A MEASURE EVOLVES OVER TIME IS NOTHING BUT COT
-- TO IDENTIFY SEASONALITY IN YOUR DATA

-- MEASURE BY [DATE DIMENSION]

select
DATETRUNC(MONTH,order_date) as order_year,
sum(sales_amount) as total_revenue,
sum(quantity) as total_quantity,
count(distinct customer_key) total_customers
from gold.fact_sales
where order_date is not null
group by DATETRUNC(MONTH,order_date)
order by DATETRUNC(MONTH,order_date)

-- formating method--

select
format(order_date,'yyyy-MMMM') as order_year,
sum(sales_amount) as total_revenue,
sum(quantity) as total_quantity,
count(distinct customer_key) total_customers
from gold.fact_sales
where order_date is not null
group by format(order_date,'yyyy-MMMM')
order by format(order_date,'yyyy-MMMM')

-- how many customers were added each year

select 
DATETRUNC(year,order_date) as years,
count(distinct customer_key) as total_customers
from gold.fact_sales
where order_date is not null
group by DATETRUNC(year,order_date)
order by DATETRUNC(year,order_date)

-- revenue by each year--

select
format(order_date,'yyyy') as order_year,
sum(sales_amount) as total_revenue,
sum(quantity) as total_quantity,
count(distinct customer_key) total_customers
from gold.fact_sales
where order_date is not null
group by format(order_date,'yyyy')
order by format(order_date,'yyyy')


-- cumulative analysis --
--aggregate the data progressively over time
-- helps to understand whether the business is growing or declining.

--1. calculate the total sales per month and the running total
-- of sales over time.
select
order_date,
total_sales,
sum(total_sales) 
over(partition by year(order_date) order by order_date) as running_total_sales
from
(
select 
datetrunc(month,order_date) order_date,
sum(sales_amount) total_sales
from gold.fact_sales
where order_date is not null
group by datetrunc(month,order_date)
 ) r
--2. month over month moving avg price

select
order_date,
total_price,
avg(total_price) 
over(order by order_date) as running_total_price
from
(
select 
datetrunc(month,order_date) order_date,
avg(price) total_price
from gold.fact_sales
where order_date is not null
group by datetrunc(month,order_date)
 ) r

select * from gold.fact_sales

-- PERFORMANCE ANALYSIS--
--COMPARING THE VALUE TO A TARGET VALUE
-- HELPS MEASURE SUCCESS AND COMPARE PERFORMANCE

FROMULA 
--CURRENT MEASURE - THE TARGER[MEASURE VALUE]--

--TASKS. ANALYZE THE YEARLY PERFORMANCE OF PRODUCTS
-- BY COMPARING EACH PRODUCT'S SALES TO BOTH ITS AVERAGE SALE
-- PERFORMANCE AND THE PREVIOUS YEAR'S SALES

WITH yearly_product_sales AS
(
    SELECT 
        YEAR(S.order_date) AS order_year,
        P.product_name,
        SUM(S.sales_amount) AS current_sales
    FROM GOLD.fact_sales AS S
    LEFT JOIN GOLD.dim_products AS P
        ON P.product_key = S.product_key
    WHERE S.order_date IS NOT NULL
    GROUP BY
        YEAR(S.order_date),
        P.product_name
)
SELECT 
order_year,
product_name,
current_sales,
avg(current_sales) over(partition by product_name) as avg_sales,
current_sales - avg(current_sales) over(partition by product_name) as diff_avg,
case when current_sales - avg(current_sales) over(partition by product_name) > 0 then 'above_avg'
     when current_sales - avg(current_sales) over(partition by product_name) < 0 then 'below_avg'
     else 'avg'
end avg_change,
lag(current_sales) over(partition by product_name order by order_year) as previuos_year,
current_sales - lag(current_sales) over(partition by product_name order by order_year) as diff_previous_year,
(
current_sales - lag(current_sales) over(partition by product_name order by order_year))* 100
/ lag(current_sales) over(partition by product_name order by order_year) as avg_change,
case when current_sales - lag(current_sales) over(partition by product_name order by order_year) > 0 then 'increases'
     when current_sales - lag(current_sales) over(partition by product_name order by order_year) < 0 then 'decreases'
     else 'equal'
     end as change_previous
FROM yearly_product_sales
order by 
product_name,order_year


use datawarehouseanalytics

/* part to whole
propotional analysis
anlyze how an individual partis performing comparde to the overall,
allowing us to understand which category has the greatest impact on the business


--task 1 which categories contribute the most to overall sales
*/

select * from gold.fact_sales
select * from gold.dim_products

with category_sales as
(
select 
p.category,
sum(s.sales_amount) as total_sales
from gold.fact_sales s left join
gold.dim_products p
on p.product_key = s.product_key
group by p.category
) 
select
category,
total_sales,
sum(total_sales) over() as running_total,
concat(round((cast(total_sales as float) / sum(total_sales) over())*100,2),'%')as percentage_
from category_sales
order by total_sales desc

-- DATA SEGEMENTATION--
/*segment products into costs ranges and count how many
-- products fall into each segment*/
with segmentation as (
select 
product_key,
product_name,
cost,
case when cost < 100 then 'below 100'
when cost between 100 and 500 then '100-500'
when cost between 500 and 1000 then '500-1000'
else 'above 1000'
end as segmentations
from gold.dim_products)

select 
segmentations,
count(distinct product_key) as total_products
from segmentation
group by segmentations  

/* group customers into three segments based on their spending behaviuor:
- vip customers with at least 12 months of history and spending more than 5000.
- regular: with at least 12 months of history and spending 5000< less
- new: customer lifespan less than 12 months
and find the total number of customers by each group
*/


select * from gold.fact_sales
select * from gold.dim_customers

-- CTE--
with customer_spending as
(
select 
c.customer_key,
sum(s.sales_amount) as total_sales,
min(order_date) as first_order,
max(order_date) as last_ordered,
DATEDIFF(month,min(order_date),max(order_date)) as life_span
from gold.fact_sales s left join
gold.dim_customers c on c.customer_key = s.customer_key
group by c.customer_key
)
-- sub query--
select 
segemntation,
count(customer_key) as total_customer
from
--cte--
(select 
customer_key,
total_sales,
life_span,
case when life_span >=12 and total_sales >= 5000 then 'VIP'
     when life_span >=12 and total_sales < 5000 then 'regular'
     else 'new'
     end as segemntation
from customer_spending
) r
group by segemntation
order by total_customer desc

/*
===============================================================================
Customer Report
===============================================================================
Purpose:
    - This report consolidates key customer metrics and behaviors

Highlights:
    1. Gathers essential fields such as names, ages, and transaction details.
	2. Segments customers into categories (VIP, Regular, New) and age groups.
    3. Aggregates customer-level metrics:
	   - total orders
	   - total sales
	   - total quantity purchased
	   - total products
	   - lifespan (in months)
    4. Calculates valuable KPIs:
	    - recency (months since last order)
		- average order value
		- average monthly spend
===============================================================================
*/

-- =============================================================================
-- Create Report: gold.report_customers
-- =============================================================================

create view gold.report_customers as
with base_query as 
--1. base query: retrives core columns from table
(
select 
f.order_number,
f.product_key,
f.order_date,
f.sales_amount,
f.quantity,
c.customer_key,
c.customer_number,
concat(c.first_name,'.',c.last_name) full_name,
datediff(year,c.birthdate,getdate()) as age
from gold.fact_sales f left join gold.dim_customers c
on c.customer_key = f.customer_key
where order_date is not null)

/*3. Aggregates customer-level metrics:
	   - total orders
	   - total sales
	   - total quantity purchased
	   - total products
	   - lifespan (in months)*/

, customer_aggregation as (
select
customer_key,
customer_number,
full_name,
age,
count(distinct order_number) as total_orders,
sum(sales_amount) as total_sales,
sum(quantity) total_quantity,
count(distinct product_key) total_products,
max(order_date) as last_order,
DATEDIFF(month,min(order_date),max(order_date)) as life_span
from base_query
group by 
customer_key,
customer_number,
full_name,
age)

--Segments customers into categories (VIP, Regular, New) and age groups.
select
customer_key,
customer_number,
full_name,
age,
case when age < 20 then 'under 20'
     when age between 20 and 29 then '20-29'
     when age between 30 and 39 then '30-39'
     when age between 40 and 49 then '40-49'
     when age between 50 and 59 then '50-59'
      else '60 and above'
end as age_group,
case when life_span >=12 and total_sales >= 5000 then 'VIP'
     when life_span >=12 and total_sales < 5000 then 'regular'
     else 'new'
     end as segemntation,
total_orders,
total_sales,
total_quantity,
last_order,
datediff(month,last_order,getdate()) as recency,
total_products,
-- compute avg order value (numberof orders / total_sales)--
case when total_orders = 0 then 0
     else total_sales / total_orders
     end avg_order_value,
life_span,
---average monthly spend--
case when life_span = 0 then total_sales
     else total_sales / life_span
     end avg_monthly_spend
from customer_aggregation


/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
===============================================================================
*/
-- =============================================================================
-- Create Report: gold.report_products
-- =============================================================================

CREATE VIEW gold.report_products AS

WITH base_query AS (
/*---------------------------------------------------------------------------
1) Base Query: Retrieves core columns from fact_sales and dim_products
---------------------------------------------------------------------------*/
    SELECT
	    f.order_number,
        f.order_date,
		f.customer_key,
        f.sales_amount,
        f.quantity,
        p.product_key,
        p.product_name,
        p.category,
        p.subcategory,
        p.cost
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_products p
        ON f.product_key = p.product_key
    WHERE order_date IS NOT NULL  -- only consider valid sales dates
),

product_aggregations AS (
/*---------------------------------------------------------------------------
2) Product Aggregations: Summarizes key metrics at the product level
---------------------------------------------------------------------------*/
SELECT
    product_key,
    product_name,
    category,
    subcategory,
    cost,
    DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan,
    MAX(order_date) AS last_sale_date,
    COUNT(DISTINCT order_number) AS total_orders,
	COUNT(DISTINCT customer_key) AS total_customers,
    SUM(sales_amount) AS total_sales,
    SUM(quantity) AS total_quantity,
	ROUND(AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity, 0)),1) AS avg_selling_price
FROM base_query

GROUP BY
    product_key,
    product_name,
    category,
    subcategory,
    cost
)

/*---------------------------------------------------------------------------
  3) Final Query: Combines all product results into one output
---------------------------------------------------------------------------*/
SELECT 
	product_key,
	product_name,
	category,
	subcategory,
	cost,
	last_sale_date,
	DATEDIFF(MONTH, last_sale_date, GETDATE()) AS recency_in_months,
	CASE
		WHEN total_sales > 50000 THEN 'High-Performer'
		WHEN total_sales >= 10000 THEN 'Mid-Range'
		ELSE 'Low-Performer'
	END AS product_segment,
	lifespan,
	total_orders,
	total_sales,
	total_quantity,
	total_customers,
	avg_selling_price,
	-- Average Order Revenue (AOR)
	CASE 
		WHEN total_orders = 0 THEN 0
		ELSE total_sales / total_orders
	END AS avg_order_revenue,

	-- Average Monthly Revenue
	CASE
		WHEN lifespan = 0 THEN total_sales
		ELSE total_sales / lifespan
	END AS avg_monthly_revenue

FROM product_aggregations 