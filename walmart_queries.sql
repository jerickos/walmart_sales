SELECT * FROM walmart LIMIT 5;

--DROP TABLE walmart;
--explore data
SELECT COUNT(*) FROM walmart;

SELECT payment_method, COUNT(*) 
FROM walmart
GROUP BY payment_method;

SELECT branch
FROM walmart;


SELECT MAX(quantity) FROM walmart;

--bussiness questions
--find different payment method an dnumber of transactions, number of qty sold
SELECT payment_method, COUNT(*) as num_transactions, SUM(quantity) as num_qty_sold
from walmart
GROUP BY payment_method;


--identify the highest raeted category in each branch
SELECT DISTINCT category
FROM walmart;


SELECT *
FROM (
	SELECT 
		branch,
		category,
		AVG(rating) AS avg_rating,
		RANK() OVER(Partition BY branch ORDER BY AVG(rating) DESC) AS rank
	FROM walmart
	GROUP BY 1, 2
	ORDER BY 1, 3 DESC
)
WHERE rank = 1;

--identify the busiest day for each branch based on the number of transactions
SELECT * FROM walmart LIMIT 5;

	--identify that the date is in the incorrect format
SELECT *
FROM 
(
	SELECT 
		branch,
		TO_CHAR(TO_DATE(date, 'DD/MM/YY'), 'Day') as day_name,
		COUNT(*) as  num_transactions,
		RANK() OVER(Partition BY branch ORDER BY COUNT(*) DESC) AS rank
	FROM walmart
	GROUP BY 1, 2)
WHERE rank = 1;


--calculate the total quaninty of items sold per payment method. LIST payment method and total
SELECT payment_method, COUNT(*) 
FROM walmart
GROUP BY payment_method;


--Determine the average, min, max rating of category for each city
--list city, average rating, min rating, and max rating
SELECT 
	city,
	category,
	AVG(rating) as average_rating,
	MIN(rating) as min_rating,
	MAX(rating) as max_rating
FROM walmart
GROUP BY 1,2;


--calculate the total profit for each category by considering total profit (unit_price, quantity, profit margins)
SELECT 
	category,
	SUM(total) AS revenue,
	SUM(total * profit_margin) AS total_profits
FROM walmart
GROUP BY 1;


--Determine the most common payment methods by each branch

WITH cte
AS
(SELECT
	branch,
	payment_method,
	COUNT(*),
	RANK() OVER(Partition BY branch ORDER BY COUNT(*) DESC) as rank
FROM walmart
GROUP BY 1, 2
)

SELECT *
FROM cte
WHERE rank = 1;


--categorize sales into 3 groups moringing, afternoon, eveing with number invoices

SELECT 
	branch,
	CASE WHEN EXTRACT(HOUR FROM time::time) < 12 THEN 'Morning'
		 WHEN EXTRACT(HOUR FROM time::time) BETWEEN 12 and 17 THEN 'Afternoon'
		 WHEN EXTRACT(HOUR FROM time::time) > 17 THEN 'Evening'
	END day_time,
	COUNT(*)
FROM walmart
GROUP BY 1, 2
ORDER BY 1, 3 DESC;


--Identify 5 branches with highest decrease ratio in revenue compared
--to last year

--rdr == last_rev-cr_rev/ls_rev*100

SELECT 
	*,
	EXTRACT(YEAR FROM (TO_DATE(date, 'DD/MM/YY'))) as day_name
FROM walmart

WITH revenue_2022
AS
(
SELECT
	branch,
	SUM(TOTAL) as revenue
FROM walmart
WHERE EXTRACT(YEAR FROM (TO_DATE(date, 'DD/MM/YY'))) = 2022
GROUP BY 1
),
revenue_2023
AS
(
SELECT
	branch,
	SUM(TOTAL) as revenue
FROM walmart
WHERE EXTRACT(YEAR FROM (TO_DATE(date, 'DD/MM/YY'))) = 2023
GROUP BY 1
)
SELECT 
	lastYear.branch,
	lastYear.revenue as last_year_revenue,
	currentYear.revenue as current_year_revenue,
	ROUND(
		(lastYear.revenue - currentYear.revenue)::numeric / lastYear.revenue::numeric * 100, 
		2) as revenue_decrease_ratio
FROM revenue_2022 as lastYear
JOIN
revenue_2023 as currentYear
ON lastYear.branch = currentYear.branch
WHERE lastYear.revenue > currentYear.revenue
ORDER BY revenue_decrease_ratio DESC
LIMIT 5;