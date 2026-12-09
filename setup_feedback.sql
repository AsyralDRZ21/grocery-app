-- ============================================================
-- FRESHCART - CUSTOMER FEEDBACK & REVIEWS SETUP SCRIPT
-- ============================================================
-- CARA RUN DALAM NETBEANS:
-- 1. Services > Databases > freshcart [app on APP]
-- 2. Klik kanan > Execute Command
-- 3. Paste semua kod ini > Tekan Run (▶️)
-- ============================================================

-- 1. Table: CUSTOMER_REVIEW (matches com.freshcart.entity.Review)
CREATE TABLE CUSTOMER_REVIEW (
    ID                INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    CUSTOMER_ORDER_ID INTEGER NOT NULL UNIQUE,
    CUSTOMER_ID       INTEGER NOT NULL,
    RATING            INTEGER NOT NULL,
    REVIEW_TEXT       VARCHAR(2000) NOT NULL,
    ADMIN_REPLY       VARCHAR(2000),
    CREATED_AT        TIMESTAMP
);

-- 2. VERIFY TABLE
SELECT ID, CUSTOMER_ORDER_ID, CUSTOMER_ID, RATING, REVIEW_TEXT, ADMIN_REPLY, CREATED_AT
FROM CUSTOMER_REVIEW
ORDER BY CREATED_AT DESC;
