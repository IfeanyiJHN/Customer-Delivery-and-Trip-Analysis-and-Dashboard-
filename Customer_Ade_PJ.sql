create database Data_Pj;
use Data_Pj;
select * from customer_analysis;
-- 
CREATE VIEW customer_analysis AS
SELECT
    customer_id,
    customer_name,
    customer_type,
    credit_terms_days,
    primary_freight_type,
    account_status,

    STR_TO_DATE(contract_start_date, '%m/%d/%y') AS contract_start_date,

    annual_revenue_potential,

    -- Contract duration in years
    TIMESTAMPDIFF(
        YEAR,
        STR_TO_DATE(contract_start_date, '%m/%d/%y'),
        CURDATE()
    ) AS contract_years,

    -- Revenue category
    CASE
        WHEN annual_revenue_potential < 1000000 THEN 'Low'
        WHEN annual_revenue_potential < 3000000 THEN 'Medium'
        WHEN annual_revenue_potential < 4000000 THEN 'High'
        ELSE 'Very High'
    END AS revenue_category,

    -- Credit category
    CASE
        WHEN credit_terms_days <= 15 THEN 'Short Credit'
        WHEN credit_terms_days <= 30 THEN 'Standard Credit'
        WHEN credit_terms_days <= 45 THEN 'Extended Credit'
        ELSE 'Long Credit'
    END AS credit_category,

    -- Customer priority
    CASE
        WHEN account_status = 'Active'
             AND annual_revenue_potential >= 4000000
            THEN 'High Value Active'

        WHEN account_status = 'Inactive'
             AND annual_revenue_potential >= 4000000
            THEN 'High Value Inactive'

        WHEN account_status = 'Active'
            THEN 'Active Customer'

        ELSE 'Inactive Customer'
    END AS customer_priority

FROM customers;
-- 
SELECT
    SUM(annual_revenue_potential) AS total_revenue_potential
FROM customers;

SELECT
    AVG(annual_revenue_potential) AS average_revenue_potential
FROM customers;

SELECT
    COUNT(DISTINCT customer_id) AS total_customers
FROM customers;
--
-- ACTIVE AND INACTIVE CUSTOMER
SELECT
    account_status,
    COUNT(*) AS customer_count,
    SUM(annual_revenue_potential) AS revenue_potential,
    AVG(annual_revenue_potential) AS average_revenue
FROM customers
GROUP BY account_status
ORDER BY revenue_potential DESC;
SELECT * FROM CUSTOMER_ANALYSIS;
-- 
-- CUSTOMER TYPE ANALYSIS 
SELECT
    customer_type,
    COUNT(*) AS customer_count,
    SUM(annual_revenue_potential) AS revenue_potential,
    AVG(annual_revenue_potential) AS average_revenue
FROM customers
GROUP BY customer_type
ORDER BY revenue_potential DESC;

-- Freight Type Analysis
SELECT
    primary_freight_type,
    COUNT(*) AS customer_count,
    SUM(annual_revenue_potential) AS revenue_potential,
    AVG(annual_revenue_potential) AS average_revenue
FROM customers
GROUP BY primary_freight_type
ORDER BY revenue_potential DESC;

-- Credit Terms Analysis
SELECT
    credit_terms_days,
    COUNT(*) AS customer_count,
    SUM(annual_revenue_potential) AS revenue_potential,
    AVG(annual_revenue_potential) AS average_revenue
FROM customers
GROUP BY credit_terms_days
ORDER BY credit_terms_days;

-- . Top 10 Customers
SELECT
    customer_id,
    customer_name,
    customer_type,
    primary_freight_type,
    account_status,
    annual_revenue_potential
FROM customers
ORDER BY annual_revenue_potential DESC
LIMIT 10;

-- High-Value Inactive Customers
SELECT
    customer_id,
    customer_name,
    customer_type,
    primary_freight_type,
    annual_revenue_potential,
    account_status
FROM customers
WHERE account_status = 'inactive'
AND annual_revenue_potential >= 4000000
ORDER BY annual_revenue_potential DESC;

-- Revenue by Contract Start Year
SELECT
    YEAR(STR_TO_DATE(contract_start_date, '%m/%d/%y')) AS contract_year,
    COUNT(*) AS customer_count,
    SUM(annual_revenue_potential) AS revenue_potential,
    AVG(annual_revenue_potential) AS average_revenue
FROM customers
GROUP BY contract_year
ORDER BY contract_year DESC;

-- Customer Ranking
SELECT
    customer_id,
    customer_name,
    customer_type,
    account_status,
    annual_revenue_potential,

    RANK() OVER (
        ORDER BY annual_revenue_potential DESC
    ) AS revenue_rank

FROM customers;

--
SELECT
    account_status,
    COUNT(*) AS customer_count
FROM customers
GROUP BY account_status;

--
SELECT
    account_status,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers),
        2
    ) AS percentage
FROM customers
GROUP BY account_status;