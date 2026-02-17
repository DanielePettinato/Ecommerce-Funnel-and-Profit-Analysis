-- PRODUCTS TABLE
CREATE TABLE products (
    product_id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    product_name VARCHAR(255) NOT NULL
);

-- WEBSITE_SESSIONS TABLE
CREATE TABLE website_sessions (
    website_session_id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    user_id INT NOT NULL,
    is_repeat_session TINYINT(1) DEFAULT 0,
    utm_source VARCHAR(100),
    utm_campaign VARCHAR(100),
    utm_content VARCHAR(100),
    device_type VARCHAR(50),
    http_referer VARCHAR(255)
);

-- ORDERS TABLE
CREATE TABLE orders (
    order_id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    website_session_id INT,
    user_id INT,
    primary_product_id INT,
    items_purchased INT NOT NULL,
    price_usd DECIMAL(10,2) NOT NULL,
    cogs_usd DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (website_session_id) REFERENCES website_sessions(website_session_id),
    FOREIGN KEY (primary_product_id) REFERENCES products(product_id)
);

-- ORDER_ITEMS TABLE
CREATE TABLE order_items (
    order_item_id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    is_primary_item TINYINT(1) DEFAULT 0,
    price_usd DECIMAL(10,2) NOT NULL,
    cogs_usd DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ORDER_ITEM_REFUNDS TABLE
CREATE TABLE order_item_refunds (
    order_item_refund_id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    order_item_id INT NOT NULL,
    order_id INT NOT NULL,
    refund_amount_usd DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_item_id) REFERENCES order_items(order_item_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- WEBSITE_PAGEVIEWS TABLE
CREATE TABLE website_pageviews (
    website_pageview_id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    website_session_id INT NOT NULL,
    pageview_url VARCHAR(255),
    FOREIGN KEY (website_session_id) REFERENCES website_sessions(website_session_id)
);
