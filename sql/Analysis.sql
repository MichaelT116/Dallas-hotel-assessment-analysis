## SQL Analysis
USE dallas_hotel_analysis;

SELECT * FROM hotel_assessments LIMIT 10;

#---------
#Which 10 hotel properties have the highest assess property value?
SELECT
current_hotel_name, total_value
FROM hotel_assessments
ORDER BY total_value DESC
LIMIT 10;
# Hotel Crescent has a significantly higher value compared to Omni Dallas, with the second highest values
#Hilton Anatole appears twice due to seperate DCAD accounts

#----------
#Which 10 hotel assessments have the smallest parcel areas
SELECT
current_hotel_name, parcel_area
FROM hotel_assessments
ORDER BY parcel_area ASC
Limit 10;
#HALL Arts Hotel is a huge outlier with a parcel area of 430
#Multiple Downtown hotels appear among the smallest properties

#---------
#What is the avg assessed property value across all 136 assessment records?
SELECT
ROUND(AVG(total_value),0) 
FROM hotel_assessments;

#-------
#Which streets have the highest average assessed property values?
SELECT 
COUNT(*), street_name, ROUND(AVG(total_value),0) as avg_property_value
FROM hotel_assessments
GROUP BY street_name
ORDER BY ROUND(AVG(total_value),0) DESC;
#N CENTRAL EXPY has 15 assessments, but a low avg assesed value
#N STEMMONS FWY has a lower assessment but a higher average than N CENTRAL EXPY
#9 assessments are missing

#Properties on N CENTRAL EXPY
SELECT
current_hotel_name, total_value, parcel_area
FROM hotel_assessments
WHERE street_name = 'N CENTRAL EXPY'
ORDER BY total_value DESC;
#Values are not even distributed. Highland Dallas has a value of 27 million followed up by DoubleTree with 162 million
#The avg is influenced by the higher-value properties
#Parcel area does not appear to explain assessed value by itself

#-------------------
#Compare the avg and median
WITH ranked_values AS(
SELECT 
total_value, ROW_NUMBER() OVER(ORDER BY total_value) AS row_num,
COUNT(*) OVER () AS total_count
FROM hotel_assessments
WHERE street_name = 'N CENTRAL EXPY'
)
SELECT AVG(total_value) AS median_property_value
FROM ranked_values
WHERE row_num IN (
FLOOR((total_count + 1) / 2),
CEIL((total_count + 1 / 2)
));
#With an median of 6.7 mill, and comparing it to the avg of 8.8 mill, we can suggest that higher-valued properties are pulling the avg up 

#Comparing N CENTRAL EXPY and N STEMMONS FREEWAY assessments avg and median
WITH ranked_values AS (
	SELECT
		street_name,
        total_value,
        ROW_NUMBER() OVER (PARTITION BY street_name ORDER BY total_value) as row_num,
        COUNT(*) OVER (PARTITION BY street_name) AS total_count
        FROM hotel_assessments
        WHERE street_name IN ('N CENTRAL EXPY','N STEMMONS FWY')
),
street_summary AS (
	SELECT
    street_name,
    ROUND(AVG(total_value),0) as avg_property_value,
    AVG(
		CASE
			WHEN row_num IN(
				FLOOR((total_count + 1) / 2),
                CEIL((total_count + 1) / 2)
                )
                THEN total_value
		END) AS median_property_value
FROM ranked_values
GROUP BY street_name
)
SELECT
street_name,
avg_property_value,
ROUND(median_property_value,0) AS median_property_value
FROM street_summary
ORDER BY avg_property_value DESC;
#Stemmons has a substantially higher avg assessed values
#Both streets have an avg higher than their median values

#------------
#Which properties have the highest assessed value relative to their parcel area?
SELECT
current_hotel_name, total_value, value_per_area_unit
FROM hotel_assessments
ORDER BY value_per_area_unit DESC;
#HALL Arts Hotel is an extreme outlier
#total assessed value and value per area unit are very different

#-----------
#Calculate ratio 
SELECT
	current_hotel_name,
    (total_value / parcel_area) AS calculated_value_per_area
FROM hotel_assessments
ORDER BY (total_value / parcel_area) DESC
LIMIT 10;

#----------
SELECT
	COUNT(*),
	street_name,
    AVG(total_value) AS avg_assessed_value
FROM hotel_assessments
GROUP BY street_name
HAVING AVG(total_value) > 10000000
ORDER BY AVG(total_value) DESC;
#Crescent and S LAMAR lead by a substantial amount
#There are 9 null values for street name w/ an avg assessed value of 14.06 mill

#----------
SELECT
	COUNT(*) AS number_of_assessment_records,
    street_name,
    AVG(total_value) AS avg_assessed_value
FROM hotel_assessments
GROUP BY street_name
HAVING AVG(total_value) > 5000000 AND COUNT(*) >= 3
ORDER BY AVG(total_value) DESC;
#ELM has 4 records averaging 42.57 mill
#The 9 NULL values appear again
#N CENTRAL EXPY has the highest assessments, but a low AVG

#-------
#CASE WHEN
SELECT
current_hotel_name,
total_value,
	CASE
		WHEN total_value <= 10000000 THEN 'Low'
        WHEN total_value >= 10000000 AND total_value <= 50000000 THEN 'Medium'
        ELSE 'High'
        END AS value_category
FROM hotel_assessments;
#---------------
SELECT
	CASE
		WHEN total_value <= 10000000 THEN 'Low'
        WHEN total_value >= 10000000 AND total_value <= 50000000 THEN 'Medium'
        ELSE 'High'
        END AS value_category,
        COUNT(*) AS number_of_records
FROM hotel_assessments
GROUP BY value_category
ORDER BY number_of_records DESC;

#--------------
#Conditional Aggregation
SELECT
	SUM(
		CASE
			WHEN total_value < 10000000 THEN 1
            ELSE 0
            END) AS low_value_count,
	SUM(
		CASE
			WHEN total_value >= 10000000 and total_value < 50000000 THEN 1
            ELSE 0
            END) AS medium_value_count,
	SUM(
		CASE
			WHEN total_value >= 50000000 THEN 1
            ELSE 0
            END) AS 'high_value_count'
FROM hotel_assessments;
SELECT * FROM hotel_assessments LIMIT 1;
#---------
#Percentages
SELECT
	ROUND(
	SUM(
		CASE
			WHEN total_value < 10000000 THEN 1
            ELSE 0
            END) / COUNT(*),4) * 100 AS proportion_of_low_value_count,
	ROUND(
  	SUM(
		CASE
			WHEN total_value >= 10000000 and total_value < 50000000 THEN 1
            ELSE 0
            END) / COUNT(*),4) * 100 AS proportion_of_medium_value_count,
	ROUND(
	SUM(
		CASE
			WHEN total_value >= 50000000 THEN 1
            ELSE 0
            END) / COUNT(*),4) * 100 AS proportion_of_high_value_count          
FROM hotel_assessments;
#--------------------------------------
#Concentration of assessed value among the top 10 properties
SELECT ROUND(((
		SELECT SUM(total_value)
		FROM
			(
				SELECT total_value
				FROM hotel_assessments
				ORDER BY total_value DESC
				LIMIT 10) AS top_10) / (SELECT SUM(total_value) FROM hotel_assessments) * 100), 2) AS proportion, #First subquery
	
    (SELECT SUM(total_value) FROM hotel_assessments) AS overall_total, #Second subquery
	(
		SELECT SUM(total_value)
		FROM
			(
				SELECT total_value
				FROM hotel_assessments
				ORDER BY total_value DESC
				LIMIT 10
			) AS top_10
	) AS top_10_total; #Third subquery
#Top 10 properties share a total assessed value of 52.81%, the remainin 126 assessments account for 47.19%
#So, the top 10 assessments account for more than half of the total assess value, but we cannot conclude that these properties genereate more revenue or are more profitable
#This shows that our results for the top 10 are right-skewed distribution of assessed property values
#The 10 highest-valued assessments represented 7.35% of all assessment records, but accounted for 52.81% of the combined assessed property balue, indicating substantial concentration among a relatively small number of assessments
#---------------------------------
#Relationship between parcel area and assessed value
SELECT 
	ROUND(AVG(parcel_area),2) AS avg_parcel_area,
    street_name,
    COUNT(*) AS assessment_count
FROM hotel_assessments
GROUP BY street_name;


WITH CTE AS (
SELECT 
	street_name,
    parcel_area,
    ROW_NUMBER() OVER(PARTITION BY street_name ORDER BY parcel_area) as row_num,
    COUNT(*) OVER(PARTITION BY street_name) AS total_count
FROM hotel_assessments
)
SELECT 
	street_name,
    AVG(parcel_area)
FROM CTE
WHERE row_num IN( 
	FLOOR((total_count + 1)/2),
    CEIL((total_count + 1)/2))
GROUP BY street_name;
#N Stemmons has an avg parcel area of 289,464 with a median of 182,008. Meaning,  larger parcels are pulling the avg upward
#N Central Expy's avg and median are relatively close, suggesting its parcel areas are less affected by extreme values than N Stemmons.
#-----------------------------------------------------------------------------------------------------------------------------------------
#Identify the highest-value streets
SELECT
	street_name,
    COUNT(record_number) as assessed_records,
    SUM(total_value) AS total_assessed_property_value
FROM hotel_assessments
GROUP BY street_name
ORDER BY SUM(total_value) DESC;
#N Stemmons Fwy has a higher combined value compared to N Central Expy. 
#Crescent and S Lamar have the highest value while only having a record value of 1.
#------------------------------------------------------------------------------------
#Compare the average to the total value
SELECT
    street_name,
    COUNT(*) AS assessed_records,
    ROUND(AVG(total_value), 0) AS avg_assessed_property_value,
    SUM(total_value) AS total_assessed_property_value
FROM hotel_assessments
GROUP BY street_name
ORDER BY AVG(total_value) DESC;
#N Stemmons has 11 assessments that contribute to a combined value of $201.2M, with an avg of $18.29. Compared to Commerce's 5 assessments with a combined value of $153.17M and an avg of $30.63 M