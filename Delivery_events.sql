Select * from delivery_events;
-- 
-- ANALYSIS VIEW
CREATE VIEW delivery_analysis AS
SELECT
    event_id,
    load_id,
    trip_id,
    event_type,
    facility_id,

    STR_TO_DATE(scheduled_datetime, '%Y-%m-%d %H:%i:%s.%f')
        AS scheduled_datetime,

    STR_TO_DATE(actual_datetime, '%Y-%m-%d %H:%i:%s.%f')
        AS actual_datetime,

    detention_minutes,
    on_time_flag,
    location_city,
    location_state,

    -- Calculate delay in minutes
    TIMESTAMPDIFF(
        MINUTE,
        STR_TO_DATE(scheduled_datetime, '%Y-%m-%d %H:%i:%s.%f'),
        STR_TO_DATE(actual_datetime, '%Y-%m-%d %H:%i:%s.%f')
    ) AS delay_minutes,

    -- Delay category
    CASE
        WHEN TIMESTAMPDIFF(
            MINUTE,
            STR_TO_DATE(scheduled_datetime, '%Y-%m-%d %H:%i:%s.%f'),
            STR_TO_DATE(actual_datetime, '%Y-%m-%d %H:%i:%s.%f')
        ) <= 0
        THEN 'Early/On Time'
        WHEN TIMESTAMPDIFF(
            MINUTE,
            STR_TO_DATE(scheduled_datetime, '%Y-%m-%d %H:%i:%s.%f'),
            STR_TO_DATE(actual_datetime, '%Y-%m-%d %H:%i:%s.%f')
        ) <= 30
        THEN 'Minor Delay'
        WHEN TIMESTAMPDIFF(
            MINUTE,
            STR_TO_DATE(scheduled_datetime, '%Y-%m-%d %H:%i:%s.%f'),
            STR_TO_DATE(actual_datetime, '%Y-%m-%d %H:%i:%s.%f')
        ) <= 120
        THEN 'Moderate Delay'
        ELSE 'Severe Delay'
    END AS delay_category
FROM delivery_events;

-- TOTAL EVENTS 
SELECT
    COUNT(*) AS total_events
FROM delivery_events;

-- On-Time vs Late Events
SELECT
    CASE
        WHEN on_time_flag = TRUE THEN 'On Time'
        ELSE 'Late'
    END AS performance_status,
    
    COUNT(*) AS event_count,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM delivery_events),
        2
    ) AS percentage
FROM delivery_events
GROUP BY
    on_time_flag;
    
    -- Pickup vs Delivery Performance
    SELECT
    event_type,
    COUNT(*) AS total_events,
    SUM(
        CASE
            WHEN on_time_flag = TRUE THEN 1
            ELSE 0
        END
    ) AS on_time_events,
    SUM(
        CASE
            WHEN on_time_flag = FALSE THEN 1
            ELSE 0
        END
    ) AS late_events,
    ROUND(
        AVG(on_time_flag) * 100,
        2
    ) AS on_time_percentage,
    ROUND(
        AVG(detention_minutes),
        2
    ) AS average_detention_minutes
FROM delivery_events
GROUP BY event_type;

-- Performance by State
SELECT
    location_state,
    COUNT(*) AS total_events,
    SUM(
        CASE
            WHEN on_time_flag = TRUE THEN 1
            ELSE 0
        END
    ) AS on_time_events,
    SUM(
        CASE
            WHEN on_time_flag = FALSE THEN 1
            ELSE 0
        END
    ) AS late_events,
    ROUND(
        AVG(on_time_flag) * 100,
        2
    ) AS on_time_rate,
    ROUND(
        AVG(detention_minutes),
        2
    ) AS average_detention
FROM delivery_events
GROUP BY location_state
ORDER BY on_time_rate ASC;

-- Facility Performance
SELECT
    facility_id,
    COUNT(*) AS total_events,
    ROUND(
        AVG(on_time_flag) * 100,
        2
    ) AS on_time_rate,
    ROUND(
        AVG(detention_minutes),
        2
    ) AS average_detention,
    SUM(
        CASE
            WHEN on_time_flag = FALSE THEN 1
            ELSE 0
        END
    ) AS late_events
FROM delivery_events
GROUP BY facility_id
ORDER BY on_time_rate ASC;

-- Top 10 Worst Facilities
SELECT
    facility_id,
    COUNT(*) AS total_events,
    ROUND(
        AVG(on_time_flag) * 100,
        2
    ) AS on_time_rate,
    ROUND(
        AVG(detention_minutes),
        2
    ) AS average_detention
FROM delivery_events
GROUP BY facility_id
HAVING COUNT(*) >= 100
ORDER BY on_time_rate ASC
LIMIT 10;

-- Delay Category Analysis
SELECT
    CASE
        WHEN delay_minutes <= 0 THEN 'Early/On Time'
        WHEN delay_minutes <= 30 THEN 'Minor Delay'
        WHEN delay_minutes <= 120 THEN 'Moderate Delay'
        ELSE 'Severe Delay'
    END AS delay_category,
    COUNT(*) AS event_count
FROM delivery_analysis
GROUP BY delay_category
ORDER BY event_count DESC;

-- Monthly Performance
SELECT
    YEAR(scheduled_datetime) AS year,
    MONTH(scheduled_datetime) AS month,
    COUNT(*) AS total_events,
    ROUND(
        AVG(on_time_flag) * 100,
        2
    ) AS on_time_rate,
    ROUND(
        AVG(detention_minutes),
        2
    ) AS average_detention
FROM delivery_analysis
GROUP BY
    YEAR(scheduled_datetime),
    MONTH(scheduled_datetime)
ORDER BY
    year,
    month;
    
    -- 
