-- truncating & loading crm & erp tables
SHOW VARIABLES LIKE 'secure_file_priv'; -- correct path for the folder

-- Allow (LOAD DATA LOCAL INFILE) from client(workbench) on the server side  (1 = ON). Resets after a server restart.
-- SET GLOBAL local_infile = 0;
-- SHOW VARIABLES LIKE 'local_infile'; --  server permission to accept the file on/off

-- crm data load
-- PRINT 'loading crm tables';-- in sql server

SET @batch_start = NOW(6);

SELECT 'loading crm tables' AS message;

TRUNCATE TABLE bronze.crm_cust_info;-- to stop reload of same data again
load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/source_crm/cust_info.csv'
into table bronze.crm_cust_info
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\r\n'
ignore 1 rows
(@cst_id,cst_key,cst_firstname,cst_lastname,cst_marital_status,cst_gndr,@cst_create_date)
set cst_id=nullif(@cst_id,''),
 cst_create_date=nullif(@cst_create_date,'');
 
 select count(*) from bronze.crm_cust_info;


-- @ = temporary variable,set convert a  blank value to null in the real column(cst_id)
-- Error Incorrect date value: '' for column 'cst_create_date' at row 18447
-- got error at row 18447 as incorrect integer value for cst_id,loading of data stopped here

-- ------------------------------------------------------------------------------------------ 
TRUNCATE TABLE bronze.crm_prd_info;-- to stop reload of same data again
load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/source_crm/prd_info.csv'
into table bronze.crm_prd_info
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\r\n'
ignore 1 rows
(prd_id,prd_key,prd_nm,@prd_cost,prd_line,prd_start_dt,@prd_end_dt)
set prd_cost=nullif(@prd_cost,''),
    prd_end_dt=nullif(@prd_end_dt,'');
    
select count(*) from bronze.crm_prd_info;
show warnings;
-- Error Incorrect integer value: '' for column 'prd_cost' at row 1
-- Incorrect datetime value: '' for column 'prd_end_dt' at row 1

-- ------------------------------------------------------------------------------------------ 

TRUNCATE TABLE bronze.crm_sales_details;-- to stop reload of same data again truncate the table
load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/source_crm/sales_details.csv'
into table bronze.crm_sales_details
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\r\n'
ignore 1 rows
(sls_ord_num,sls_prd_key,sls_cust_id,sls_order_dt,sls_ship_dt,sls_due_dt,@sls_sales,sls_quantity,@sls_price)
set sls_price=nullif(@sls_price,''), 
    sls_sales= nullif(@sls_sales,'');
    
select count(*) from bronze.crm_sales_details;
show warnings;-- sls_price ,sls_sales

-- ------------------------------------------------------------------------------------------ 

-- erp source data load
SET SESSION sql_mode = '';

TRUNCATE TABLE bronze.erp_CUST_AZ12;-- to stop reload of same data again
load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/source_erp/CUST_AZ12.csv'
into table bronze.erp_CUST_AZ12
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\r\n'
ignore 1 rows;

show warnings;
select count(*) from bronze.erp_CUST_AZ12;

-- ------------------------------------------------------------------------------------------ 

TRUNCATE TABLE bronze.erp_LOC_A101;-- to stop reload of same data again
load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/source_erp/LOC_A101.csv'
into table bronze.erp_LOC_A101
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\r\n'
ignore 1 rows;

select count(*) from bronze.erp_LOC_A101;

-- ------------------------------------------------------------------------------------------ 

TRUNCATE TABLE bronze.erp_PX_CAT_G1V2;-- to stop reload of same data again
load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/source_erp/PX_CAT_G1V2.csv'
into table bronze.erp_PX_CAT_G1V2
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\r\n'
ignore 1 rows;

select count(*) from bronze.erp_PX_CAT_G1V2;

SELECT @batch_start AS start_time,
       NOW(6) AS end_time,
       TIMESTAMPDIFF(MICROSECOND, @batch_start, NOW(6)) / 1000000 AS total_seconds; 

-- Error Code: 1314. LOAD DATA is not allowed in stored procedures,so procedure can not be used here (begin end delimiter,call)
-- stored procedure is used to run the complete code at once, can be used in sql server
-- in workbench use ctrl + a and run , to truncate load at once
-- SET @start_time,@end_time in sql server to know the duration or time taken to load the data, not needed in workbench as it show duration already
-- In ETL, a bottleneck is the slowest stage (extract, transform, or load) or resource (disk, network, CPU, database) that limits how fast the entire pipeline can run.
-- Knowing the bottleneck tells you which one step to fix to speed up the whole pipeline, so you don't waste effort optimizing parts that don't matter.
