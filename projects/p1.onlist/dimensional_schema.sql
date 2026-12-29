CREATE SCHEMA IF NOT EXISTS dw;


--creating dimensional tables 

CREATE TABLE dw.dim_customer (
    customer_key BIGINT
        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    customer_id VARCHAR(50) UNIQUE NOT NULL,

    customer_unique_id VARCHAR(50),

    customer_zip_code_prefix VARCHAR(20),

    customer_city VARCHAR(100),

    customer_state VARCHAR(10)
);


CREATE TABLE dw.dim_product (
    product_key BIGINT
        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    product_id VARCHAR(50) UNIQUE NOT NULL,

    product_category_name VARCHAR(100),

    product_name_length INTEGER,

    product_description_length INTEGER,

    product_photos_qty INTEGER,

    product_weight_g NUMERIC,

    product_length_cm NUMERIC,

    product_height_cm NUMERIC,

    product_width_cm NUMERIC
);



CREATE TABLE dw.dim_seller (
    seller_key BIGINT
        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    seller_id VARCHAR(50) NOT NULL,

    seller_zip_code_prefix VARCHAR(20),

    seller_city VARCHAR(100),

    seller_state VARCHAR(10),

    start_date DATE,

    end_date DATE,

    is_current BOOLEAN DEFAULT TRUE
);


CREATE TABLE dw.dim_date (
    date_key INTEGER PRIMARY KEY,

    full_date DATE UNIQUE NOT NULL,

    day INTEGER,

    month INTEGER,

    month_name VARCHAR(20),

    quarter INTEGER,

    year INTEGER,

    day_name VARCHAR(20),

    is_weekend BOOLEAN
);


