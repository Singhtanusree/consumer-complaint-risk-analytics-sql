create database cfpb;
USE cfpb;
LOAD DATA LOCAL INFILE 'C:/Users/Dell/Downloads/complaints-2026-12-16_00_30.csv'
INTO TABLE complaints_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;
select count(*) from complaints_raw;
select * from complaints_raw ; 
show columns from complaints_raw ; 
show tables ; 