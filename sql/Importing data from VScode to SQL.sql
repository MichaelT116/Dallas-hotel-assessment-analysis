LOAD DATA LOCAL INFILE 'dallas-hotel-assessment-analysis/data/processed/hotel_assessments_utf8.csv'
INTO TABLE hotel_assessments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
record_number,
original_hotel_name,
current_hotel_name,
street_number,
street_name,
dcad_account_number,
total_value,
parcel_area,
total_value_millions,
parcel_area_millions,
value_per_area_unit
);

SHOW WARNINGS LIMIT 10;

#Investigating the error for value per area
SELECT
current_hotel_name, value_per_area_unit
FROM hotel_assessments
LIMIT 10;

SHOW CREATE TABLE hotel_assessments;

#Checking for missing or suspicious values
SELECT
COUNT(*) AS total_rows,
COUNT(value_per_area_unit) AS non_null_ratios,
MIN(value_per_area_unit) AS min_ratio,
MAX(value_per_area_unit) AS max_ratio
FROM hotel_assessments;

SELECT
COUNT(*) AS total_rows,
COUNT(DISTINCT dcad_account_number) AS unique_accounts
FROM hotel_assessments;

#The data was imported twice, need to fix
TRUNCATE TABLE hotel_assessments;
SELECT COUNT(*) FROM hotel_assessments;

#Load data again
LOAD DATA LOCAL INFILE 'dallas-hotel-assessment-analysis/data/processed/hotel_assessments_utf8.csv'
INTO TABLE hotel_assessments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
record_number,
original_hotel_name,
current_hotel_name,
street_number,
street_name,
dcad_account_number,
total_value,
parcel_area,
total_value_millions,
parcel_area_millions,
value_per_area_unit
);

SELECT
COUNT(*) AS total_rows,
COUNT(DISTINCT dcad_account_number) AS unique_accounts
FROM hotel_assessments;

#Data validation
SELECT
	current_hotel_name,
    total_value,
    parcel_area,
    value_per_area_unit
FROM hotel_assessments
ORDER BY value_per_area_unit DESC
LIMIT 10;

#-------------
#Checking missing values
SELECT 
COUNT(*) AS total_records,
SUM(street_number IS NULL) as missing_street_number,
SUM(street_name IS NULL) as missing_street_name,
SUM(total_value IS NULL) as missing_total_value,
SUM(parcel_area IS NULL) as missing_parce_area,
SUM(value_per_area_unit IS NULL) as missing_value_per_area_unit
FROM hotel_assessments;

#------------
#Original data has 3 missing street numbers. Where did it go during loading?
SELECT
	current_hotel_name,
	street_number,
	street_name,
	dcad_account_number
FROM hotel_assessments
WHERE street_number = '';
#We are missing 9 according to above code, different compared to the 3 missing records in VSCode


#Standardizing missing values
UPDATE hotel_assessments
SET
	street_number = NULLIF(TRIM(street_number), ''),
    street_name = NULLIF(TRIM(street_name), '');
#Check data
SELECT
COUNT(*) as total_records,
SUM(street_number IS NULL) AS missing_street_numbers,
SUM(street_name IS NULL) as missing_street_names,
SUM(TRIM(street_number) = '') AS blank_street_numbers,
SUM(TRIM(street_name) = '') as blank_street_names
FROM hotel_assessments;
#This solves the problem between SQL and Python. The 3 ACTUAL null values plus 6 blank streets numbers account for the 9 missing street numbers.

#Need to turn off safe updates
SET SQL_SAFE_UPDATES = 1;

#--------------------------------
#SQL analysis