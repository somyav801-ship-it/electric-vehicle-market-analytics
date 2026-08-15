-- ELECTRIC VEHICLE ANALYTICS PROJECT
-- Recommended database: MySQL 8+
-- 1) Create database/table
CREATE DATABASE IF NOT EXISTS ev_analytics;
USE ev_analytics;

DROP TABLE IF EXISTS ev_data;

CREATE TABLE ev_data (
    Brand VARCHAR(50),
    Model VARCHAR(120),
    AccelSec DECIMAL(5,2),
    TopSpeed_KmH INT,
    Range_Km INT,
    Efficiency_WhKm INT,
    FastCharge_KmH INT NULL,
    RapidCharge VARCHAR(5),
    PowerTrain VARCHAR(10),
    PlugType VARCHAR(40),
    BodyStyle VARCHAR(30),
    Segment VARCHAR(10),
    Seats INT,
    PriceEuro DECIMAL(12,2),
    Price_Per_Range DECIMAL(12,2),
    Energy_Rating VARCHAR(30)
);

-- Load the cleaned CSV using your MySQL client:
-- LOAD DATA LOCAL INFILE 'EV_Cleaned_Data.csv'
-- INTO TABLE ev_data
-- FIELDS TERMINATED BY ','
-- ENCLOSED BY '"'
-- IGNORE 1 ROWS;

-- 2) Basic exploration
SELECT COUNT(*) AS total_models, COUNT(DISTINCT Brand) AS total_brands
FROM ev_data;

SELECT * FROM ev_data LIMIT 10;

-- 3) KPI queries
SELECT
    ROUND(AVG(PriceEuro),2) AS avg_price_euro,
    ROUND(AVG(Range_Km),2) AS avg_range_km,
    ROUND(AVG(Efficiency_WhKm),2) AS avg_efficiency,
    ROUND(AVG(TopSpeed_KmH),2) AS avg_top_speed
FROM ev_data;

-- 4) Brand performance
SELECT
    Brand,
    COUNT(*) AS models,
    ROUND(AVG(PriceEuro),2) AS avg_price,
    ROUND(AVG(Range_Km),2) AS avg_range,
    ROUND(AVG(Efficiency_WhKm),2) AS avg_efficiency
FROM ev_data
GROUP BY Brand
ORDER BY models DESC, avg_range DESC;

-- 5) Top range EVs
SELECT Brand, Model, Range_Km, PriceEuro
FROM ev_data
ORDER BY Range_Km DESC
LIMIT 10;

-- 6) Most efficient EVs (lower Wh/km is better)
SELECT Brand, Model, Efficiency_WhKm, Range_Km, PriceEuro
FROM ev_data
ORDER BY Efficiency_WhKm ASC
LIMIT 10;

-- 7) Premium / high-price EVs
SELECT Brand, Model, PriceEuro, Range_Km
FROM ev_data
WHERE PriceEuro >= 80000
ORDER BY PriceEuro DESC;

-- 8) Rapid charging analysis
SELECT
    RapidCharge,
    COUNT(*) AS models,
    ROUND(AVG(FastCharge_KmH),2) AS avg_fast_charge_kmh
FROM ev_data
GROUP BY RapidCharge;

-- 9) Powertrain analysis
SELECT
    PowerTrain,
    COUNT(*) AS models,
    ROUND(AVG(Range_Km),2) AS avg_range,
    ROUND(AVG(PriceEuro),2) AS avg_price
FROM ev_data
GROUP BY PowerTrain
ORDER BY models DESC;

-- 10) Body style analysis
SELECT
    BodyStyle,
    COUNT(*) AS models,
    ROUND(AVG(Range_Km),2) AS avg_range,
    ROUND(AVG(PriceEuro),2) AS avg_price
FROM ev_data
GROUP BY BodyStyle
ORDER BY models DESC;

-- 11) Window function: rank EVs by range within brand
SELECT
    Brand, Model, Range_Km, PriceEuro,
    RANK() OVER (PARTITION BY Brand ORDER BY Range_Km DESC) AS range_rank
FROM ev_data;

-- 12) CTE: best value EVs by price per km of range
WITH value_ev AS (
    SELECT Brand, Model, PriceEuro, Range_Km,
           ROUND(PriceEuro / NULLIF(Range_Km,0),2) AS price_per_range
    FROM ev_data
)
SELECT *
FROM value_ev
ORDER BY price_per_range ASC
LIMIT 10;

-- 13) Subquery: EVs with above-average range
SELECT Brand, Model, Range_Km, PriceEuro
FROM ev_data
WHERE Range_Km > (SELECT AVG(Range_Km) FROM ev_data)
ORDER BY Range_Km DESC;

-- 14) Correlation-style business check
-- Compare high range with price using grouped ranges
SELECT
    CASE
        WHEN Range_Km < 250 THEN 'Low'
        WHEN Range_Km < 400 THEN 'Medium'
        WHEN Range_Km < 600 THEN 'High'
        ELSE 'Very High'
    END AS range_category,
    COUNT(*) AS models,
    ROUND(AVG(PriceEuro),2) AS avg_price
FROM ev_data
GROUP BY range_category
ORDER BY avg_price;
