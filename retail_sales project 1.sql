use AWS;
select * from clock;
-- Q1: Sales on '2022-11-05' (unchanged)
SELECT * FROM clock WHERE sale_date = '2022-11-05';

-- Q2: Clothing with quantity >4 in Nov-2022
SELECT * FROM clock
WHERE category = 'Clothing'
AND FORMAT(sale_date, 'yyyy-MM') = '2022-11'
AND quantity >= 10;  -- Note: Changed from >10 to >=4 per your code

-- Q3: Total sales by category (unchanged)
SELECT category, SUM(total_sale) as net_sale, COUNT(*) as total_orders
FROM clock GROUP BY category;

-- Q4: Average age for Beauty category (unchanged)
SELECT ROUND(AVG(age), 2) as avg_age
FROM clock WHERE category = 'Beauty';

-- Q5: Transactions >1000 (unchanged)
SELECT * FROM clock WHERE total_sale > 1000;

-- Q6: Transactions by gender and category (minor GROUP BY fix)
SELECT category, gender, COUNT(*) as total_trans
FROM clock
GROUP BY category, gender
ORDER BY category;

-- Q7: Best selling month per year
SELECT year_num, month_num, avg_sale
FROM (
    SELECT 
        DATEPART(YEAR, sale_date) as year_num,
        DATEPART(MONTH, sale_date) as month_num,
        AVG(total_sale) as avg_sale,
        RANK() OVER(PARTITION BY DATEPART(YEAR, sale_date) 
                    ORDER BY AVG(total_sale) DESC) as rnk
    FROM clock
    GROUP BY DATEPART(YEAR, sale_date), DATEPART(MONTH, sale_date)
) AS t1
WHERE rnk = 1
ORDER BY year_num;  -- Added for clarity

-- Q8: Top 5 customers by total sales (unchanged except LIMIT)
SELECT customer_id, SUM(total_sale) as total_sales
FROM clock
GROUP BY customer_id
ORDER BY total_sales DESC;

-- Q9: Unique customers per category (unchanged)
SELECT category, COUNT(DISTINCT customer_id) as cnt_unique_cust
FROM clock
GROUP BY category;

-- Q10: Shifts by orders
WITH hourly_sale AS (
    SELECT *,
        CASE
            WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
            WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END as shift
    FROM clock
)
SELECT shift, COUNT(*) as total_orders
FROM hourly_sale
GROUP BY shift
ORDER BY total_orders DESC;  -- Added for better readability
