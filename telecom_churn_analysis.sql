-- Telecom Customer Churn Analysis (MySQL practice project)
-- Data: public sample dataset, two CSV files with the same columns,
-- combined into one table of 3,333 customers.
USE telecom_churn;

-- Q1. What is the overall churn rate?
SELECT COUNT(*) AS customers,
       SUM(churn = 'True') AS churned,
       ROUND(100 * SUM(churn = 'True') / COUNT(*), 1) AS churn_rate
FROM customers;
-- Finding: 14.5% of customers churned (483 of 3,333).

-- Q2. Do churned customers call customer service more often?
SELECT churn,
       COUNT(*) AS customers,
       ROUND(AVG(customer_service_calls), 2) AS avg_calls
FROM customers
GROUP BY churn;
-- Finding: churned customers made more calls on average (2.23 vs 1.45).

-- Q3. At how many service calls does churn rise?
SELECT customer_service_calls,
       COUNT(*) AS customers,
       ROUND(100 * SUM(churn = 'True') / COUNT(*), 1) AS churn_rate
FROM customers
GROUP BY customer_service_calls
ORDER BY customer_service_calls;
-- Finding: customers with 4+ calls churned at about 52%, vs about 11% for 0-3.
-- Recommendation: review the customer's issue at the 3rd call.

-- Q4. Does churn differ by international plan?
SELECT international_plan,
       COUNT(*) AS customers,
       ROUND(100 * SUM(churn = 'True') / COUNT(*), 1) AS churn_rate
FROM customers
GROUP BY international_plan;
-- Finding: plan holders churned far more (42.4% vs 11.5%).

-- Q5. Within the international plan, how does usage differ?
SELECT churn,
       COUNT(*) AS customers,
       ROUND(AVG(intl_minutes), 1) AS avg_minutes,
       ROUND(AVG(intl_calls), 1) AS avg_calls
FROM customers
WHERE international_plan = 'Yes'
GROUP BY churn;
-- Finding: those who left used more minutes in fewer calls.

-- Q6. Do heavy international users on the plan churn more?
SELECT CASE WHEN intl_minutes >= 13 THEN '13 or more' ELSE 'Below 13' END AS minute_group,
       COUNT(*) AS customers,
       ROUND(100 * SUM(churn = 'True') / COUNT(*), 1) AS churn_rate
FROM customers
WHERE international_plan = 'Yes'
GROUP BY minute_group;
-- Finding: 95% churn at 13+ minutes (57 of 60), vs 30.4% below.
-- Recommendation: find out why they leave, then test a more suitable plan.

-- Q7. Is a voice mail plan linked with lower churn?
SELECT international_plan,
       voice_mail_plan,
       COUNT(*) AS customers,
       ROUND(100 * SUM(churn = 'True') / COUNT(*), 1) AS churn_rate
FROM customers
GROUP BY international_plan, voice_mail_plan;
-- Finding: without an international plan, churn was 5.3% with voice mail
-- and 13.9% without it. With the plan, the gap was small (39.1% vs 43.7%).
-- Recommendation: test a voice mail offer against a control group.

-- Q8. Which time of day differs most in usage?
SELECT churn,
       ROUND(AVG(day_minutes), 1) AS avg_day,
       ROUND(AVG(eve_minutes), 1) AS avg_evening,
       ROUND(AVG(night_minutes), 1) AS avg_night
FROM customers
GROUP BY churn;
-- Finding: the largest gap is in day minutes (about 31.7).

-- Q9. Do heavy daytime users churn more?
SELECT CASE WHEN day_minutes > 250 THEN 'Above 250' ELSE '250 or less' END AS day_group,
       COUNT(*) AS customers,
       ROUND(100 * SUM(churn = 'True') / COUNT(*), 1) AS churn_rate,
       (SELECT ROUND(100 * SUM(churn = 'True') / COUNT(*), 1)
        FROM customers) AS overall_rate
FROM customers
GROUP BY day_group;
-- Finding: 47% churn above 250 day minutes, vs 10.9% for the rest.
-- Recommendation: check whether charges are a reason, and test a day bundle.

-- Note: these are associations in sample data, not proven causes.
