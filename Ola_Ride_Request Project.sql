USE ola_db;
#Q1. Find total number of ride records
SELECT COUNT(*) AS total_record FROM ola_rides;


#Q2. Find earilest and lasted ride datetime
SELECT MIN(datetime) AS first_ride, MAX(datetime) AS last_ride
FROM ola_rides;


#Q3. Check if total count equals casual + registered
SELECT * FROM ola_rides
WHERE count <> (casual + registered);


#Q4. Total ride by season
SELECT season, SUM(count) AS total_rides FROM ola_rides
GROUP BY season
ORDER BY total_rides DESC;


#Q5. Average rides by weather conditions
SELECT weather, ROUND(AVG(count), 2) AS avg_rides FROM ola_rides
GROUP BY weather
ORDER BY weather ASC;


#Q6. Percentage contribution of registered users
SELECT ROUND(
			SUM(registered) / SUM(count) * 100, 2
            ) AS registered_percentage
FROM ola_rides;


#Q7. Hourly ride demand
SELECT HOUR(datetime) AS hour, SUM(count) AS total_rides FROM ola_rides
GROUP BY hour
ORDER BY hour;


#Q8. Daily ride trend
SELECT DATE(datetime) AS ride_date, SUM(count) AS total_rides FROM ola_rides
GROUP BY ride_date
ORDER BY ride_date;


#Q9. Peak hour with highest average ride
SELECT hour, avg_rides
FROM (
  SELECT 
    HOUR(datetime) AS hour,
    AVG(count) AS avg_rides FROM ola_rides
  GROUP BY hour
) t
ORDER BY avg_rides DESC
LIMIT 1;


#Q10. Rides when demand is above all average
SELECT * FROM ola_rides
WHERE count > (SELECT AVG(count) FROM ola_rides);


#Q11. Season with highest total rides
SELECT season FROM ola_rides
GROUP BY season
ORDER BY SUM(count)
LIMIT 1;


#Q12. Weather conditions where ride exceeds seasonal average
SELECT season, weather, AVG(count) AS avg_rides FROM ola_rides
GROUP BY season, weather
HAVING AVG(count) >
(
  SELECT AVG(count) FROM ola_rides r2
  WHERE r2.season = ola_rides.season
);


#Q13. Join table with season descriptions
CREATE TABLE season_info (
season INT,
description VARCHAR(50));

INSERT INTO season_info (season, description)
VALUES(1, 'WINTER'),
(2, 'SPRING'),
(3, 'SUMMER'), 
(4, 'FALL'); 

SELECT r.datetime, r.season, s.description, r.count
FROM ola_rides r
JOIN season_info s
ON r.season = s.season;


#Q14. Total ride per season with description
SELECT s.description, SUM(r.count) AS total_rides
FROM ola_rides r
JOIN season_info s
ON r.season = s.season
GROUP BY s.description;


#Q15. Stored procedure to get rides by weather
/*
1 = 'WINTER',
2 = 'SPRING',
3 = 'SUMMER',
4 = 'FALL'
*/
DELIMITER $$

CREATE PROCEDURE GetRidesByWeather(IN weather_type INT)
BEGIN
  SELECT *
  FROM ola_rides
  WHERE weather = weather_type;
END$$

DELIMITER ;

CALL GetRidesByWeather('1');


#Q16. Trigger to log new ride insert
DELIMITER $$

CREATE TRIGGER after_ride_insert
AFTER INSERT ON ola_rides
FOR EACH ROW
BEGIN
  INSERT INTO ride_logs (log_time, message)
  VALUES (NOW(), 'New ride record inserted');
END$$

DELIMITER ;

SHOW TRIGGERS;



#Q17. Weather impact on rides
SELECT weather, AVG(count) AS avg_rides FROM ola_rides
WHERE weather IN (1, 2, 3, 4)
GROUP BY weather;



#Q18. Causual VS Registered dominance
SELECT
  CASE
    WHEN registered > casual THEN 'Registered Dominant'
    ELSE 'Casual Dominant'
  END AS user_type,
  COUNT(*) AS total_hours
FROM ola_rides
GROUP BY user_type;




