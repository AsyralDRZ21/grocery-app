-- ============================================================
-- FRESHCART - CUSTOMER FEEDBACK & REVIEWS SETUP SCRIPT
-- ============================================================
-- CARA RUN DALAM NETBEANS:
-- 1. Services > Databases > freshcart [app on APP]
-- 2. Klik kanan > Execute Command
-- 3. Paste semua kod ini > Tekan Run (▶️)
-- ============================================================

-- 1. Table: PRODUCT_REVIEW
CREATE TABLE PRODUCT_REVIEW (
    ID            INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    PRODUCT_ID    INTEGER NOT NULL,
    CUSTOMER_ID   INTEGER NOT NULL,
    CUSTOMER_NAME VARCHAR(100),
    RATING        INTEGER NOT NULL,
    COMMENTS      VARCHAR(1000),
    DATE_POSTED   TIMESTAMP
);

-- 2. SAMPLE CUSTOMER REVIEWS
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

-- 3. VERIFY REVIEWS
SELECT r.ID, p.NAME AS PRODUCT_NAME, r.CUSTOMER_NAME, r.RATING, r.COMMENTS, r.DATE_POSTED
FROM PRODUCT_REVIEW r
JOIN PRODUCT p ON r.PRODUCT_ID = p.ID
ORDER BY r.DATE_POSTED DESC;
