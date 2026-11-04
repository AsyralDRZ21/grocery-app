-- ============================================================
-- FreshCart - FULL Setup Script (Run ini dalam JavaDB)
-- ============================================================

-- STEP 1: Tambah columns baru
ALTER TABLE PRODUCT ADD COLUMN STOCK_QUANTITY INTEGER DEFAULT 99;
ALTER TABLE PRODUCT ADD COLUMN IMAGE_NAME VARCHAR(100) DEFAULT '';

-- STEP 2: Update produk lama
UPDATE PRODUCT SET STOCK_QUANTITY = 50 WHERE STOCK_QUANTITY IS NULL;
UPDATE PRODUCT SET IMAGE_NAME = '' WHERE IMAGE_NAME IS NULL;

-- ============================================================
-- STEP 3: Insert semua produk dengan gambar specific
-- Naming convention: prod_[keyword].png
-- ============================================================

-- 🍎 FRUITS
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Red Apple', 'Fruits', 4.50, 80, 'prod_red_apple.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Cavendish Banana', 'Fruits', 2.90, 120, 'prod_banana.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Naval Orange', 'Fruits', 5.90, 60, 'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Harum Manis Mango', 'Fruits', 7.50, 40, 'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Watermelon (Whole)', 'Fruits', 12.90, 25, 'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Strawberry 250g', 'Fruits', 8.90, 35, 'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Green Grapes 500g', 'Fruits', 9.90, 30, 'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Papaya (Half)', 'Fruits', 3.50, 50, 'product_fruits.png');

-- 🥦 VEGETABLES
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Fresh Broccoli', 'Vegetables', 3.90, 70, 'prod_broccoli.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Carrot 500g', 'Vegetables', 2.50, 90, 'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Baby Spinach 200g', 'Vegetables', 4.20, 55, 'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Cherry Tomato 300g', 'Vegetables', 4.90, 65, 'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Iceberg Lettuce', 'Vegetables', 2.90, 80, 'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('White Cabbage', 'Vegetables', 2.20, 60, 'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Sweet Corn (2pcs)', 'Vegetables', 3.50, 45, 'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Red Onion 500g', 'Vegetables', 3.20, 100, 'product_vegetables.png');

-- 🥩 MEAT
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Chicken Breast 500g', 'Meat', 9.90, 50, 'prod_chicken_breast.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Chicken Whole (1kg)', 'Meat', 14.90, 30, 'product_meat.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Beef Slice 500g', 'Meat', 22.90, 25, 'product_meat.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Lamb Shoulder 500g', 'Meat', 28.90, 15, 'product_meat.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Chicken Drumstick 1kg', 'Meat', 12.50, 40, 'product_meat.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Minced Beef 500g', 'Meat', 18.90, 3, 'product_meat.png');

-- 🐟 SEAFOOD
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Tiger Prawn 500g', 'Seafood', 24.90, 20, 'product_seafood.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Salmon Fillet 300g', 'Seafood', 32.90, 15, 'prod_salmon.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Squid 500g', 'Seafood', 14.90, 30, 'product_seafood.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Tilapia Fish (whole)', 'Seafood', 11.90, 25, 'product_seafood.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Crab (per kg)', 'Seafood', 45.00, 0, 'product_seafood.png');

-- 🥛 DAIRY & EGGS
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Farm Fresh Milk 1L', 'Dairy', 6.90, 80, 'prod_milk.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Free Range Eggs 10pcs', 'Dairy', 8.50, 60, 'prod_eggs.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Cheddar Cheese 200g', 'Dairy', 12.90, 35, 'product_dairy.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Greek Yogurt 150g', 'Dairy', 5.90, 45, 'product_dairy.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Salted Butter 250g', 'Dairy', 9.90, 40, 'product_dairy.png');

-- 🍞 BAKERY
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Wholemeal Bread Loaf', 'Bakery', 5.50, 50, 'prod_bread.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Butter Croissant (2pcs)', 'Bakery', 6.90, 30, 'product_bakery.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Dinner Rolls 6pcs', 'Bakery', 4.90, 4, 'product_bakery.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Sourdough Bread', 'Bakery', 12.90, 0, 'product_bakery.png');

-- 🧃 BEVERAGES
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Tropicana Orange Juice 1L', 'Beverages', 8.90, 60, 'product_beverages.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Spritzer Mineral Water 1.5L', 'Beverages', 2.50, 120, 'product_beverages.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Young Coconut Water', 'Beverages', 4.50, 35, 'product_beverages.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Nescafe 3-in-1 Box', 'Beverages', 14.90, 50, 'product_beverages.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Boh Cameron Tea 100s', 'Beverages', 13.90, 40, 'product_beverages.png');

-- ============================================================
-- Verify
-- ============================================================
SELECT ID, NAME, DESCRIPTION AS CATEGORY, PRICE, STOCK_QUANTITY, IMAGE_NAME,
       CASE WHEN STOCK_QUANTITY = 0 THEN 'OUT OF STOCK'
            WHEN STOCK_QUANTITY <= 5 THEN 'LOW STOCK'
            ELSE 'IN STOCK' END AS STATUS
FROM PRODUCT ORDER BY DESCRIPTION, NAME;
