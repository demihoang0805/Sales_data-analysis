DROP TABLE amazon

CREATE TABLE amazon 
(
    product_id TEXT,
    product_name TEXT,
    category TEXT,
    discounted_price TEXT,
    actual_price TEXT,
    discount_percentage TEXT,
    rating TEXT,
    rating_count TEXT,
    about_product TEXT,
    user_id TEXT,
    user_name TEXT,
    review_id TEXT,
    review_title TEXT,
    review_content TEXT,
    img_link TEXT,
    product_link TEXT
);
--load data into table 
\copy amazon FROM '/Users/demihoang/Downloads/Sales_data-analysis/amazon.csv' DELIMITER ',' CSV HEADER;

--Check duplicates

SELECT
    review_id,
    count(*)
FROM amazon
GROUP BY review_id
HAVING count(*) > 1

--Remove duplicates using ctid

DELETE FROM amazon

WHERE ctid IN 

    (
    SELECT ctid 
    FROM (
        SELECT 
            ctid,
            ROW_NUMBER () OVER 
            (
            PARTITION BY review_id
            ORDER BY review_id
            ) AS rn
        FROM amazon
    ) t 
    WHERE rn > 1
);


--Check missing values

SELECT *
FROM amazon
WHERE review_id IS NULL
OR review_content IS NULL
OR review_title IS NULL
OR product_id IS NULL
OR product_name IS NULL
OR discounted_price IS NULL
OR discount_percentage IS NULL
OR rating IS NULL
OR rating_count IS NULL
OR user_name IS NULL
OR user_id IS NULL
OR img_link IS NULL
OR product_link IS NULL
OR category IS NULL

--Casting data types
--Step1: Inspect data, columns to inspect: discounted_price, actual_price, discount_percentage, rating, rating_count
SELECT *
FROM amazon
--discounted price column, inspect -> clean with regexp_replace, cast to numeric.
SELECT DISTINCT(discounted_price)
FROM amazon
ORDER BY discounted_price

SELECT CAST(REGEXP_REPLACE(discounted_price, '[^0-9.]','','g') 
AS NUMERIC) AS cleaned_discounted_price
FROM amazon
ORDER BY cleaned_discounted_price

--actual price column
SELECT DISTINCT actual_price
FROM amazon
ORDER BY actual_price;

SELECT CAST(REGEXP_REPLACE(actual_price, '[^0-9.]','','g') 
AS NUMERIC) AS actual_price_cleaned
FROM amazon
ORDER BY actual_price_cleaned

--discount_percentage
SELECT DISTINCT discount_percentage
FROM amazon
ORDER BY discount_percentage;

SELECT CAST(REGEXP_REPLACE(discount_percentage, '%','','g') 
AS NUMERIC) AS discount_percentage_cleaned
FROM amazon

--rating
SELECT DISTINCT rating
FROM amazon
ORDER BY rating;

SELECT CAST
    (
    NULLIF
    (REGEXP_REPLACE(rating, '[^0-9.]','','g'),'') 
    AS NUMERIC(2,1)
    )
AS rating_cleaned
FROM amazon

--rating_count
SELECT DISTINCT rating_count
FROM amazon
ORDER BY rating_count;
SELECT CAST(REGEXP_REPLACE(rating_count, ',','','g') AS NUMERIC) AS rating_count_cleaned
FROM amazon

DROP TABLE amazon_clean
--Create table with clean data 
CREATE TABLE amazon_clean AS
SELECT
    product_id, product_name, user_id, review_id,
    CAST(REGEXP_REPLACE(discounted_price, '[^0-9.]','','g') 
    AS NUMERIC) AS discounted_price,
    CAST(REGEXP_REPLACE(actual_price, '[^0-9.]','','g') 
    AS NUMERIC) AS actual_price,
    CAST(REGEXP_REPLACE(discount_percentage, '%','','g') 
    AS NUMERIC) AS discount_percentage,
    CAST
    (
    NULLIF
    (REGEXP_REPLACE(rating, '[^0-9.]','','g'),'') 
    AS NUMERIC(2,1)
    )
    AS rating,
    CAST(REGEXP_REPLACE(rating_count, ',','','g') AS NUMERIC) AS rating_count,
    review_title,
    review_content
FROM amazon;

SELECT *
FROM amazon_clean
