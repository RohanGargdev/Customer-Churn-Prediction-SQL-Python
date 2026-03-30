-- Create Table
CREATE TABLE churn_data (
    customerID VARCHAR(50),
    gender VARCHAR(10),
    SeniorCitizen INT,
    tenure INT,
    MonthlyCharges FLOAT,
    TotalCharges FLOAT,
    Contract VARCHAR(50),
    PaymentMethod VARCHAR(50),
    Churn VARCHAR(10)
);

-- Sample Insert (mock)
INSERT INTO churn_data
SELECT 
    LPAD(id, 4, '0') AS customerID,
    IF(id % 2 = 0, 'Male', 'Female') AS gender,
    IF(id % 5 = 0, 1, 0) AS SeniorCitizen,
    FLOOR(1 + (RAND() * 48)) AS tenure,
    ROUND(50 + (RAND() * 70), 2) AS MonthlyCharges,
    ROUND((50 + (RAND() * 70)) * FLOOR(1 + (RAND() * 48)), 2) AS TotalCharges,
    
    CASE 
        WHEN id % 3 = 0 THEN 'Month-to-month'
        WHEN id % 3 = 1 THEN 'One year'
        ELSE 'Two year'
    END AS Contract,
    
    CASE 
        WHEN id % 4 = 0 THEN 'Electronic check'
        WHEN id % 4 = 1 THEN 'Credit card'
        WHEN id % 4 = 2 THEN 'Bank transfer'
        ELSE 'Mailed check'
    END AS PaymentMethod,

    CASE 
        WHEN id % 3 = 0 AND RAND() > 0.3 THEN 'Yes'  -- high churn group
        WHEN id % 3 = 1 AND RAND() > 0.8 THEN 'Yes'
        ELSE 'No'
    END AS Churn

FROM (
    SELECT 1 id UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5
    UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9 UNION SELECT 10
    UNION SELECT 11 UNION SELECT 12 UNION SELECT 13 UNION SELECT 14 UNION SELECT 15
    UNION SELECT 16 UNION SELECT 17 UNION SELECT 18 UNION SELECT 19 UNION SELECT 20
    UNION SELECT 21 UNION SELECT 22 UNION SELECT 23 UNION SELECT 24 UNION SELECT 25
    UNION SELECT 26 UNION SELECT 27 UNION SELECT 28 UNION SELECT 29 UNION SELECT 30
    UNION SELECT 31 UNION SELECT 32 UNION SELECT 33 UNION SELECT 34 UNION SELECT 35
    UNION SELECT 36 UNION SELECT 37 UNION SELECT 38 UNION SELECT 39 UNION SELECT 40
    UNION SELECT 41 UNION SELECT 42 UNION SELECT 43 UNION SELECT 44 UNION SELECT 45
    UNION SELECT 46 UNION SELECT 47 UNION SELECT 48 UNION SELECT 49 UNION SELECT 50
    UNION SELECT 51 UNION SELECT 52 UNION SELECT 53 UNION SELECT 54 UNION SELECT 55
    UNION SELECT 56 UNION SELECT 57 UNION SELECT 58 UNION SELECT 59 UNION SELECT 60
) AS numbers;-- Cleaning
UPDATE churn_data
SET TotalCharges = 0
WHERE TotalCharges IS NULL;

-- Feature Engineering
-- Churn Rate by Contract
SELECT 
    Contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END)*100.0/COUNT(*),2) AS churn_rate
FROM churn_data
GROUP BY Contract;

-- Complex Query 1: Tenure Segmentation
WITH tenure_groups AS (
    SELECT *,
    CASE 
        WHEN tenure < 12 THEN 'New'
        WHEN tenure BETWEEN 12 AND 24 THEN 'Mid'
        ELSE 'Long-term'
    END AS tenure_group
    FROM churn_data
)
SELECT tenure_group,
COUNT(*) AS customers,
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS churned
FROM tenure_groups
GROUP BY tenure_group;

-- Complex Query 2: Window Function
SELECT 
    customerID,
    MonthlyCharges,
    AVG(MonthlyCharges) OVER() AS avg_charge
FROM churn_data;

-- Complex Query 3: High Risk Customers
SELECT *
FROM churn_data
WHERE MonthlyCharges > (
    SELECT AVG(MonthlyCharges) FROM churn_data
)
AND Contract='Month-to-month'
AND Churn='Yes';

-- Complex Query 4: Rank by Charges
SELECT 
    customerID,
    MonthlyCharges,
    RANK() OVER (ORDER BY MonthlyCharges DESC) AS charge_rank
FROM churn_data;

-- Complex Query 5: Payment Method Risk
SELECT PaymentMethod,
COUNT(*) AS total,
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS churned
FROM churn_data
GROUP BY PaymentMethod
ORDER BY churned DESC;