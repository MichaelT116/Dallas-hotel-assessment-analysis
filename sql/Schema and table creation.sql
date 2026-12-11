CREATE SCHEMA dallas_hotel_analysis;
USE dallas_hotel_analysis;

CREATE TABLE hotel_assessments (
record_number INT,
original_hotel_name VARCHAR(255),
current_hotel_name VARCHAR(255),
street_number VARCHAR(100),
dcad_account_number VARCHAR(50),
total_value DECIMAL(15,2),
parcel_area DECIMAL (15,6),
total_value_millions DECIMAL(15,6),
parcel_area_millions DECIMAL(15,6),
value_per_area_unit DECIMAL(15,6)
);

ALTER TABLE hotel_assessments
ADD COLUMN street_name VARCHAR(100)
AFTER street_number;

SELECT * FROM hotel_assessments;
DESCRIBE hotel_assessments;

#---------------------------------------
# To turn on infiles globally
SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1; #Enables local file loading for the MYSQL server and may require appropriate privileges.
SHOW GLOBAL VARIABLES LIKE 'local_infile';