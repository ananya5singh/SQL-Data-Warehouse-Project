/*
=====================================================
Purpose:  creates the 'DataWarehouse' database for the
          medallion architecture (Bronze, Silver, Gold).
Run when: Once at project start ( when the database has no data yet,is empty)
          , or to reset everything.

WARNING:  DROP DATABASE permanently deletes all tables
          and data inside 'DataWarehouse'. Do not run
          this on a database holding data you need.

Note:     MySQL has no nested schemas (schema = database),
          so Bronze, Silver and Gold are created as
          separate databases, not inside DataWarehouse.
=====================================================
*/


-- Drop and recreate the 'DataWarehouse' database
DROP DATABASE IF EXISTS DataWarehouse;
CREATE DATABASE DataWarehouse;
USE DataWarehouse;

-- the bronze silver gold schema are separate database, 
-- not inside datawarehouse database
-- SQL Server: schema lives inside a database, so Bronze, Silver and Gold sit within DataWarehouse.
create schema Bronze;
create schema Silver;
create schema Gold;
