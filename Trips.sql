select * from Trips ;

-- Complete Trip Calculations
SELECT
    trip_id,
    load_id,
    driver_id,
    truck_id,
    trailer_id,
    dispatch_date,

    actual_distance_miles,
    actual_duration_hours,
    fuel_gallons_used,
    average_mpg,
    idle_time_hours,
    trip_status,

    -- Average Speed
    ROUND(
        actual_distance_miles / NULLIF(actual_duration_hours, 0),
        2
    ) AS average_speed_mph,

    -- Calculated Fuel Efficiency
    ROUND(
        actual_distance_miles / NULLIF(fuel_gallons_used, 0),
        2
    ) AS calculated_mpg,

    -- Fuel Used per 100 Miles
    ROUND(
        (fuel_gallons_used / NULLIF(actual_distance_miles, 0)) * 100,
        2
    ) AS fuel_per_100_miles,

    -- Idle Percentage
    ROUND(
        (idle_time_hours / NULLIF(actual_duration_hours, 0)) * 100,
        2
    ) AS idle_percentage

FROM trips;

-- Overall Fleet Performance
SELECT
    COUNT(DISTINCT trip_id) AS total_trips,
    SUM(actual_distance_miles) AS total_distance_miles,
    ROUND(SUM(actual_duration_hours), 2) AS total_duration_hours,
    ROUND(SUM(fuel_gallons_used), 2) AS total_fuel_used,
    ROUND(AVG(average_mpg), 2) AS average_mpg,
    ROUND(AVG(idle_time_hours), 2) AS average_idle_hours,
    ROUND(
        SUM(actual_distance_miles) /
        NULLIF(SUM(fuel_gallons_used), 0),
        2
    ) AS fleet_mpg
FROM trips;

-- Total Distance Covered
SELECT
    SUM(actual_distance_miles) AS total_distance_miles
FROM trips; -- 
SELECT
    ROUND(AVG(actual_distance_miles), 2) AS average_trip_distance
FROM trips;

-- ------ --------------
-- Total Fuel Consumption
SELECT
    ROUND(SUM(fuel_gallons_used), 2) AS total_fuel_consumed
FROM trips;

-- Fuel Efficiency
SELECT
    ROUND(
        SUM(actual_distance_miles) /
        NULLIF(SUM(fuel_gallons_used), 0),
        2
    ) AS fleet_mpg
FROM trips;

-- Average Speed
SELECT
    ROUND(
        AVG(
            actual_distance_miles /
            NULLIF(actual_duration_hours, 0)
        ),
        2
    ) AS average_speed_mph
FROM trips;

-- Idle Time Analysis
SELECT
    ROUND(AVG(idle_time_hours), 2) AS average_idle_hours,
    ROUND(
        SUM(idle_time_hours),
        2
    ) AS total_idle_hours,
    ROUND(
        AVG(
            (idle_time_hours /
            NULLIF(actual_duration_hours, 0)) * 100
        ),
        2
    ) AS average_idle_percentage
FROM trips;

-- Monthly Trip Performance
SELECT
    YEAR(dispatch_date) AS year,
    MONTH(dispatch_date) AS month,
    DATE_FORMAT(dispatch_date, '%Y-%m') AS month_year,
    COUNT(DISTINCT trip_id) AS total_trips,
    SUM(actual_distance_miles) AS total_distance,
    ROUND(SUM(fuel_gallons_used), 2) AS total_fuel,
    ROUND(AVG(average_mpg), 2) AS average_mpg,
    ROUND(AVG(idle_time_hours), 2) AS average_idle_hours,
    ROUND(
        SUM(actual_distance_miles) /
        NULLIF(SUM(fuel_gallons_used), 0),
        2
    ) AS fleet_mpg
FROM trips
GROUP BY
    YEAR(dispatch_date),
    MONTH(dispatch_date),
    DATE_FORMAT(dispatch_date, '%Y-%m')
ORDER BY
    year,
    month;

    -- Driver Performance
    SELECT
    driver_id,
    COUNT(DISTINCT trip_id) AS total_trips,
    SUM(actual_distance_miles) AS total_distance,
    ROUND(SUM(fuel_gallons_used), 2) AS total_fuel,
    ROUND(AVG(average_mpg), 2) AS average_mpg,
    ROUND(AVG(idle_time_hours), 2) AS average_idle_hours,
    ROUND(
        SUM(actual_distance_miles) /
        NULLIF(SUM(fuel_gallons_used), 0),
        2
    ) AS calculated_mpg
FROM trips
WHERE driver_id IS NOT NULL
GROUP BY driver_id
ORDER BY total_trips DESC 
LIMIT 10;

-- Truck Performance
SELECT
    truck_id,
    COUNT(DISTINCT trip_id) AS total_trips,
    SUM(actual_distance_miles) AS total_distance,
    ROUND(SUM(fuel_gallons_used), 2) AS total_fuel,
    ROUND(AVG(average_mpg), 2) AS average_mpg,
    ROUND(AVG(idle_time_hours), 2) AS average_idle_hours,
    ROUND(
        SUM(actual_distance_miles) /
        NULLIF(SUM(fuel_gallons_used), 0),
        2
    ) AS calculated_mpg
FROM trips
WHERE truck_id IS NOT NULL
GROUP BY truck_id
ORDER BY calculated_mpg DESC;

-- Top 10 Drivers
SELECT
    driver_id,
    COUNT(DISTINCT trip_id) AS total_trips,
    ROUND(AVG(average_mpg), 2) AS average_mpg,
    ROUND(AVG(idle_time_hours), 2) AS average_idle_hours
FROM trips
WHERE driver_id IS NOT NULL
GROUP BY driver_id
ORDER BY average_mpg DESC
LIMIT 10;

-- Highest Idle-Time Drivers
SELECT
    driver_id,
    COUNT(DISTINCT trip_id) AS total_trips,
    ROUND(AVG(idle_time_hours), 2) AS average_idle_hours
FROM trips
WHERE driver_id IS NOT NULL
GROUP BY driver_id
ORDER BY average_idle_hours DESC
LIMIT 10;

-- Data Quality Check
SELECT
    COUNT(*) AS total_records,
    SUM(
        CASE
            WHEN driver_id IS NULL THEN 1
            ELSE 0
        END
    ) AS missing_driver_id,
    SUM(
        CASE
            WHEN truck_id IS NULL THEN 1
            ELSE 0
        END
    ) AS missing_truck_id,
    SUM(
        CASE
            WHEN trailer_id IS NULL THEN 1
            ELSE 0
        END
    ) AS missing_trailer_id
FROM trips;

-- 