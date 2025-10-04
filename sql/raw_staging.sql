use role sysadmin;
use database amazon_products_db;
use schema products;

-- create a raaw staging table
create or replace table raw_products_stg (
    name varchar,
    main_category varchar,
    sub_category varchar,
    image varchar,
    link varchar,
    ratings varchar,
    no_of_ratings varchar,
    discount_price varchar,
    actual_price varchar,
    src_file_name varchar,
    load_ts timestamp
);

-- load file from staged file into the raw staging file
copy into raw_products_stg
from
(
    select $1,$2,$3,$4,$5,$6,$7,$8,$9,metadata$filename,current_timestamp()
    from @products_stage
)
file_format = (
    type = CSV ,
    skip_header = 1,
    trim_space = true
)
on_error = abort_statement;
-- truncate table raw_products_stg;
select * from raw_products_stg limit 5;

-- creating a directory table which stores the metadata about the files in a stage
alter stage products_stage
set directory = ( enable = true);

alter stage products_stage refresh;

-- querying the list of the files in the stage
select * from directory (@products_stage);

-- creating a named file format
create file format products_csv_format
    type = csv
    skip_header = 1
    field_delimiter = ',';

-- using named file format to create an external table
create external table products_ext (
    name varchar as (value:c1::varchar),
    main_category varchar as (value:c2::varchar),
    sub_category varchar as (value:c3::varchar),
    image varchar as (value:c4::varchar),
    link varchar as (value:c5::varchar),
    ratings varchar as (value:c6::varchar),
    no_of_ratings varchar as (value:c7::varchar),
    discount_price varchar as (value:c8::varchar),
    actual_price varchar as (value:c9::varchar),
    src_file_name varchar as metadata$filename
)
location = @products_stage
auto_refresh = false
file_format = products_csv_format;