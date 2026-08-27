use amazon_db;
select * from amazon_products;
desc amazon_products;
SELECT COUNT(*) FROM amazon_products;
-- A.Product Rating Insights
-- 1.What is the average rating per product category?
select product_id,product_name,avg(rating) Avg_Rating from amazon_products group by product_id,product_name order by product_name;
-- 2.Which products have ratings below 3 stars but high sales?
select product_id,product_name,discounted_price,actual_price,discount_percentage,rating,rating_count from amazon_products where rating < 3 order by rating;
-- B.Category Performance
-- 1.Which category generates the most revenue?
select main_category,sum(discounted_price) from amazon_products group by main_category;
-- 2.Which category has the most avgerage Ratings ?
select main_category,avg(rating) Avg_Rating from amazon_products group by main_category;
-- C.User Behavior Analysis
-- 1.Find users who have given more than 5 reviews.
delimiter //
create procedure ActiveReviewers()
begin
    select user_id, user_name, COUNT(review_id) AS review_count
    from amazon_products group by  user_id, user_name having review_count > 5;
end //
delimiter ;
call ActiveReviewers();
-- D.Product Comparison
-- 1.Which two products in the same category have the highest/lowest sales?
SELECT main_category,product_name, COUNT(product_id) AS product_count FROM amazon_products GROUP BY main_category, product_name ORDER BY main_category, product_count desc;
-- 2.Compare rating and sales across two competing products.
select main_category,product_name,COUNT(product_id) product_count,SUM(rating_count) total_ratings from amazon_products group by main_category, product_name order by main_category, product_count desc;
-- E.Price Sensitivity Analysis
DELIMITER //
CREATE PROCEDURE HighDiscountProducts()
BEGIN
    select product_id, product_name, discount_percentage, actual_price, discounted_price
    from amazon_products where discount_percentage > 50 order by discount_percentage DESC;
END //
DELIMITER ;
call HighDiscountProducts();
DELIMITER $$
-- Trigger for any new values insert with more 90% should not be entered here after
set sql_safe_updates=0;
delimiter //
create trigger check_discount before insert on amazon_products for each row
begin
    if new.discount_percentage > 90 THEN
        signal sqlstate '45000'
        set message_text = 'Invalid discount: cannot exceed 90%';
    end if;
end //
delimiter ;
INSERT INTO  amazon_products(
    product_id, product_name, category, discounted_price, actual_price, 
    discount_percentage, rating, rating_count, about_product, user_id, 
    user_name, review_id, review_title, review_content, img_link, 
    product_link, Main_Category
)VALUES ('P001', 'Fire-Boltt Visionary Smartwatch', 'Electronics', 2999, 9999,95, 4.5, 2450, 'Smartwatch with AMOLED display and BT calling',
 'U101', 'Surya K', 'R501', 'Excellent product', 
    'Battery lasts long and display is vibrant.','https://img.amazon.in/fire-boltt.jpg', 
    'https://amazon.in/fire-boltt-visionary', 
    'Smart Wearables'
);

SELECT product_name, discounted_price
FROM amazon_products
WHERE discounted_price > (
    SELECT AVG(discounted_price)
    FROM amazon_products
);
CREATE VIEW category_summary AS
SELECT 
    main_category,
    AVG(discounted_price) AS avg_price,
    AVG(rating) AS avg_rating,
    COUNT(*) AS total_products
FROM amazon_products
GROUP BY main_category;
select * from category_summary;


