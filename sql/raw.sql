-- creating storage integration object using AWS
use role ACCOUNTADMIN;
-- better to create specific IAM policy in AWS with
-- Specific required S3 policies
-- and attach this IAM policy to the specific IAM role
-- and use arn for this code for connecting
create storage integration AWS_ORDERS_INTEGRATION
    type = EXTERNAL_STAGE
    storage_provider = 'S3'
    enabled = true
    storage_aws_role_arn = 'arn:aws:iam::820344675011:role/snowflake-developer'
    storage_allowed_locations = ('s3://amazon-products-dataset-2309/amazon-products/');

-- show the details of the storage integration object
describe storage integration AWS_ORDERS_INTEGRATION;

-- for this purpose we are saying that
-- sysadmin role will create an external stage
-- but sysadmin does not have the permissions to create an external stage
-- for this accountadmin must grant the usage of storage intergation object to
-- the sysadmin role
grant usage on integration AWS_ORDERS_INTEGRATION to role sysadmin;

-- creating schema for the orders
use role sysadmin;
create warehouse if not exists BAKERY_WH with warehouse_size = 'XSMALL';
create database if not exists AMAZON_PRODUCTS_DB;
use database AMAZON_PRODUCTS_DB;
CREATE or replace SCHEMA PRODUCTS;
USE SCHEMA PRODUCTS;

-- create an external stage using the integration object
create stage products_stage
    storage_integration = AWS_ORDERS_INTEGRATION
    url = 's3://amazon-products-dataset-2309/amazon-products/';

-- list the contents of the external stage
list @products_stage;


-- loading data from the staged files into the staging table
use database amazon_products_db;
use schema products;
create or replace table products_stg (
    name varchar,
    main_category varchar,
    sub_category varchar,
    image binary,
    link string,
    ratings float,
    no_of_ratings number,
    discount_price varchar,
    actual_price varchar,
    src_file_name varchar,
    load_ts timestamp
);

select $1,$2,$3,$4,$5,$6,$7,$8,$9 from @products_stage limit 5;
-- load data from external stage into a staging table
copy into products_stg
from (
    select $1,$2,$3,$4,$5,$6,$7,$8,$9,metadata$filename,current_timestamp()
    from @products_stage
)
file_format = (type = CSV, skip_header = 4 )
on_error = continue;

select * from products_stg;
info loading_data;
