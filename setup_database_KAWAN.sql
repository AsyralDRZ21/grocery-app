-- ============================================================
-- FRESHCART - COMPLETE DATABASE SETUP SCRIPT
-- Untuk kawan yang nak run projek ni dari awal
-- ============================================================
-- CARA RUN:
-- 1. Start GlassFish dalam NetBeans
-- 2. Services > Databases > klik kanan connection freshcart > Execute Command
-- 3. Copy semua kod ni > Paste > Tekan Run (▶️)
-- ============================================================


-- ============================================================
-- BAHAGIAN 1: BUAT SEMUA TABLE
-- ============================================================

-- Table: CATEGORY
CREATE TABLE CATEGORY (
    ID      INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    NAME    VARCHAR(100)
);

-- Table: CUSTOMER
CREATE TABLE CUSTOMER (
    ID       INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    NAME     VARCHAR(45),
    EMAIL    VARCHAR(45),
    PHONE    VARCHAR(45),
    PASSWORD VARCHAR(45),
    ADDRESS  VARCHAR(255)
);

-- Table: PRODUCT
CREATE TABLE PRODUCT (
    ID             INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    NAME           VARCHAR(45),
    PRICE          DECIMAL(10,2),
    DESCRIPTION    VARCHAR(255),
    CATEGORY_ID    INTEGER,
    STOCK_QUANTITY INTEGER DEFAULT 99,
    IMAGE_NAME     VARCHAR(100) DEFAULT ''
);

-- Table: CUSTOMER_ORDER
CREATE TABLE CUSTOMER_ORDER (
    ID                  INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    CUSTOMER_ID         INTEGER,
    AMOUNT              DECIMAL(10,2),
    CONFIRMATION_NUMBER INTEGER,
    DATE_CREATED        TIMESTAMP
);

-- Table: ORDERED_PRODUCT
CREATE TABLE ORDERED_PRODUCT (
    CUSTOMER_ORDER_ID INTEGER NOT NULL,
    PRODUCT_ID        INTEGER NOT NULL,
    QUANTITY          INTEGER,
    PRIMARY KEY (CUSTOMER_ORDER_ID, PRODUCT_ID)
);

-- Table: PRODUCT_REVIEW (Customer Feedback & Ratings)
CREATE TABLE PRODUCT_REVIEW (
    ID            INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    PRODUCT_ID    INTEGER NOT NULL,
    CUSTOMER_ID   INTEGER NOT NULL,
    CUSTOMER_NAME VARCHAR(100),
    RATING        INTEGER NOT NULL,
    COMMENTS      VARCHAR(1000),
    DATE_POSTED   TIMESTAMP
);


-- ============================================================
-- BAHAGIAN 2: INSERT DATA PRODUK (41 produk, 7 kategori)
-- ============================================================

-- 🍎 FRUITS
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Red Apple',            'Fruits', 4.50,  80,  'prod_red_apple.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Cavendish Banana',     'Fruits', 2.90,  120, 'prod_banana.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Naval Orange',         'Fruits', 5.90,  60,  'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Harum Manis Mango',    'Fruits', 7.50,  40,  'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Watermelon (Whole)',   'Fruits', 12.90, 25,  'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Strawberry 250g',      'Fruits', 8.90,  35,  'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Green Grapes 500g',    'Fruits', 9.90,  30,  'product_fruits.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Papaya (Half)',        'Fruits', 3.50,  50,  'product_fruits.png');

-- 🥦 VEGETABLES
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Fresh Broccoli',       'Vegetables', 3.90, 70,  'prod_broccoli.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Carrot 500g',          'Vegetables', 2.50, 90,  'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Baby Spinach 200g',    'Vegetables', 4.20, 55,  'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Cherry Tomato 300g',   'Vegetables', 4.90, 65,  'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Iceberg Lettuce',      'Vegetables', 2.90, 80,  'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('White Cabbage',        'Vegetables', 2.20, 60,  'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Sweet Corn (2pcs)',    'Vegetables', 3.50, 45,  'product_vegetables.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Red Onion 500g',       'Vegetables', 3.20, 100, 'product_vegetables.png');

-- 🥩 MEAT
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Chicken Breast 500g',  'Meat', 9.90,  50, 'prod_chicken_breast.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Chicken Whole (1kg)',  'Meat', 14.90, 30, 'product_meat.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Beef Slice 500g',      'Meat', 22.90, 25, 'product_meat.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Lamb Shoulder 500g',   'Meat', 28.90, 15, 'product_meat.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Chicken Drumstick 1kg','Meat', 12.50, 40, 'product_meat.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Minced Beef 500g',     'Meat', 18.90, 3,  'product_meat.png');

-- 🐟 SEAFOOD
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Tiger Prawn 500g',     'Seafood', 24.90, 20, 'product_seafood.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Salmon Fillet 300g',   'Seafood', 32.90, 15, 'prod_salmon.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Squid 500g',           'Seafood', 14.90, 30, 'product_seafood.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Tilapia Fish (whole)', 'Seafood', 11.90, 25, 'product_seafood.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Crab (per kg)',        'Seafood', 45.00, 0,  'product_seafood.png');

-- 🥛 DAIRY & EGGS
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Farm Fresh Milk 1L',   'Dairy', 6.90,  80, 'prod_milk.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Free Range Eggs 10pcs','Dairy', 8.50,  60, 'prod_eggs.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Cheddar Cheese 200g',  'Dairy', 12.90, 35, 'product_dairy.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Greek Yogurt 150g',    'Dairy', 5.90,  45, 'product_dairy.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Salted Butter 250g',   'Dairy', 9.90,  40, 'product_dairy.png');

-- 🍞 BAKERY
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Wholemeal Bread Loaf',    'Bakery', 5.50,  50, 'prod_bread.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Butter Croissant (2pcs)', 'Bakery', 6.90,  30, 'product_bakery.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Dinner Rolls 6pcs',       'Bakery', 4.90,  4,  'product_bakery.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Sourdough Bread',         'Bakery', 12.90, 0,  'product_bakery.png');

-- 🧃 BEVERAGES
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Tropicana Orange Juice 1L',   'Beverages', 8.90,  60,  'product_beverages.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Spritzer Mineral Water 1.5L', 'Beverages', 2.50,  120, 'product_beverages.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Young Coconut Water',         'Beverages', 4.50,  35,  'product_beverages.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Nescafe 3-in-1 Box',          'Beverages', 14.90, 50,  'product_beverages.png');
INSERT INTO PRODUCT (NAME, DESCRIPTION, PRICE, STOCK_QUANTITY, IMAGE_NAME) VALUES ('Boh Cameron Tea 100s',        'Beverages', 13.90, 40,  'product_beverages.png');


-- ============================================================
-- BAHAGIAN 3: SAMPLE CUSTOMER FEEDBACK & REVIEWS
-- ============================================================
INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED)
VALUES (1, 1, 'Ahmad Faiz', 5, 'Buah epal merah sangat segar dan rangup! Pembungkusan kemas dan penghantaran pantas.', CURRENT_TIMESTAMP);

INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED)
VALUES (1, 2, 'Nur Sarah', 4, 'Good quality red apples. Fresh and sweet, value for money.', CURRENT_TIMESTAMP);

INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED)
VALUES (2, 1, 'Ahmad Faiz', 5, 'Cavendish banana perfectly ripe. Not bruised at all. Highly recommended!', CURRENT_TIMESTAMP);

INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED)
VALUES (9, 2, 'Nur Sarah', 5, 'Broccoli was very green and fresh. No insects, clean and crisp.', CURRENT_TIMESTAMP);

INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED)
VALUES (17, 3, 'David Tan', 5, 'Chicken breast is clean and fresh. Well packed with ice pack.', CURRENT_TIMESTAMP);

INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED)
VALUES (25, 4, 'Siti Aminah', 5, 'Farm Fresh milk with long expiry date. Trusted seller!', CURRENT_TIMESTAMP);

INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED)
VALUES (30, 3, 'David Tan', 4, 'Wholemeal bread is soft and fresh from bakery.', CURRENT_TIMESTAMP);

INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED)
VALUES (5, 5, 'Chong Wei', 2, 'Watermelon was slightly overripe upon arrival. Hope packaging can be improved.', CURRENT_TIMESTAMP);


-- ============================================================
-- BAHAGIAN 4: VERIFY - Tengok semua data yang dah masuk
-- ============================================================
SELECT ID, NAME, DESCRIPTION AS CATEGORY, PRICE, STOCK_QUANTITY,
       CASE
           WHEN STOCK_QUANTITY = 0    THEN 'OUT OF STOCK'
           WHEN STOCK_QUANTITY <= 5   THEN 'LOW STOCK'
           ELSE 'IN STOCK'
       END AS STATUS
FROM PRODUCT
ORDER BY DESCRIPTION, NAME;

SELECT r.ID, p.NAME AS PRODUCT, r.CUSTOMER_NAME, r.RATING, r.COMMENTS
FROM PRODUCT_REVIEW r
JOIN PRODUCT p ON r.PRODUCT_ID = p.ID;
