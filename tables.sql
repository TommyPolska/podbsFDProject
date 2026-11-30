-- customers who use the app
CREATE TABLE FD_CUSTOMER (
    customer_id NUMBER(6),
    name VARCHAR2(50) NOT NULL,
    email VARCHAR2(100) NOT NULL UNIQUE,
    phone VARCHAR2(20),
    created_at DATE DEFAULT SYSDATE,
    PRIMARY KEY (customer_id)
);

-- a customer can have many addresses
CREATE TABLE FD_ADDRESS (
    address_id NUMBER(6),
    customer_id NUMBER(6) NOT NULL,
    street VARCHAR2(100) NOT NULL,
    city VARCHAR2(100) NOT NULL,
    state CHAR(2) NOT NULL,
    zip CHAR(5) NOT NULL,
    is_default CHAR(1) DEFAULT 'N',
    PRIMARY KEY (address_id),
    FOREIGN KEY (customer_id) REFERENCES FD_CUSTOMER(customer_id) ON DELETE CASCADE,
    CONSTRAINT fd_default_ok CHECK (is_default IN ('Y', 'N'))
);

CREATE TABLE FD_RESTAURANT (
    restaurant_id NUMBER(6),
    name VARCHAR2(50) NOT NULL,
    cuisine VARCHAR2(30),
    phone VARCHAR2(15),
    address VARCHAR2(150) NOT NULL,
    opens_at CHAR(5),
    closes_at CHAR(5),
    is_active CHAR(1) DEFAULT 'Y',
    PRIMARY KEY (restaurant_id),
    CONSTRAINT fd_active_ok CHECK (is_active IN ('Y', 'N'))
);

-- parent_item_id is used for add-ons (like extra cheese on a pizza)
CREATE TABLE FD_MENUITEM (
    item_id NUMBER(6),
    restaurant_id NUMBER(6) NOT NULL,
    name VARCHAR2(50) NOT NULL,
    description VARCHAR2(200),
    price NUMBER(6,2) NOT NULL,
    category VARCHAR2(30),
    is_available CHAR(1) DEFAULT 'Y',
    parent_item_id NUMBER(6),
    PRIMARY KEY (item_id),
    FOREIGN KEY (restaurant_id) REFERENCES FD_RESTAURANT(restaurant_id),
    FOREIGN KEY (parent_item_id) REFERENCES FD_MENUITEM(item_id),
    CONSTRAINT fd_price_ok CHECK (price >= 0),
    CONSTRAINT fd_available_ok CHECK (is_available IN ('Y', 'N'))
);

CREATE TABLE FD_ALLERGEN (
    allergen_id NUMBER(4),
    name VARCHAR2(30) NOT NULL UNIQUE,
    PRIMARY KEY (allergen_id)
);

-- which menu items have which allergens
CREATE TABLE FD_MENUITEM_ALLERGEN (
    item_id NUMBER(6),
    allergen_id NUMBER(4),
    PRIMARY KEY (item_id, allergen_id),
    FOREIGN KEY (item_id) REFERENCES FD_MENUITEM(item_id) ON DELETE CASCADE,
    FOREIGN KEY (allergen_id) REFERENCES FD_ALLERGEN(allergen_id) ON DELETE CASCADE
);

CREATE TABLE FD_DRIVER (
    driver_id NUMBER(6),
    name VARCHAR2(50) NOT NULL,
    phone VARCHAR2(15) NOT NULL,
    vehicle_type VARCHAR2(15),
    status VARCHAR2(15) DEFAULT 'offline',
    PRIMARY KEY (driver_id),
    CONSTRAINT fd_driver_status_ok CHECK (status IN ('available', 'on_delivery', 'offline'))
);

CREATE TABLE FD_COUPON (
    coupon_id NUMBER(6),
    code VARCHAR2(20) NOT NULL UNIQUE,
    discount_pct NUMBER(5,2) NOT NULL,
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL,
    min_order_amt NUMBER(7,2) DEFAULT 0,
    PRIMARY KEY (coupon_id),
    CONSTRAINT fd_pct_ok CHECK (discount_pct > 0 AND discount_pct <= 100),
    CONSTRAINT fd_dates_ok CHECK (valid_to >= valid_from)
);

-- driver_id and coupon_id can be empty
CREATE TABLE FD_ORDERS (
    order_id NUMBER(8),
    customer_id NUMBER(6) NOT NULL,
    restaurant_id NUMBER(6) NOT NULL,
    address_id NUMBER(6) NOT NULL,
    driver_id NUMBER(6),
    coupon_id NUMBER(6),
    status VARCHAR2(20) DEFAULT 'placed',
    placed_at DATE DEFAULT SYSDATE,
    delivered_at DATE,
    tip NUMBER(6,2) DEFAULT 0,
    total NUMBER(8,2) DEFAULT 0,
    PRIMARY KEY (order_id),
    FOREIGN KEY (customer_id) REFERENCES FD_CUSTOMER(customer_id),
    FOREIGN KEY (restaurant_id) REFERENCES FD_RESTAURANT(restaurant_id),
    FOREIGN KEY (address_id) REFERENCES FD_ADDRESS(address_id),
    FOREIGN KEY (driver_id) REFERENCES FD_DRIVER(driver_id),
    FOREIGN KEY (coupon_id) REFERENCES FD_COUPON(coupon_id),
    CONSTRAINT fd_status_ok CHECK (status IN ('placed', 'preparing', 'out_for_delivery', 'delivered', 'cancelled')),
    CONSTRAINT fd_delivered_ok CHECK (delivered_at > placed_at),
    CONSTRAINT fd_tip_ok CHECK (tip >= 0)
);

-- the items in each order
CREATE TABLE FD_ORDERITEM (
    order_id NUMBER(8),
    item_id NUMBER(6),
    quantity NUMBER(3) NOT NULL,
    unit_price NUMBER(6,2),
    PRIMARY KEY (order_id, item_id),
    FOREIGN KEY (order_id) REFERENCES FD_ORDERS(order_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES FD_MENUITEM(item_id),
    CONSTRAINT fd_qty_ok CHECK (quantity >= 1),
    CONSTRAINT fd_unit_price_ok CHECK (unit_price >= 0)
);

-- one review per order
CREATE TABLE FD_REVIEW (
    review_id NUMBER(8),
    order_id NUMBER(8) NOT NULL UNIQUE,
    rating NUMBER(1) NOT NULL,
    review_comment VARCHAR2(500),
    created_at DATE DEFAULT SYSDATE,
    PRIMARY KEY (review_id),
    FOREIGN KEY (order_id) REFERENCES FD_ORDERS(order_id) ON DELETE CASCADE,
    CONSTRAINT fd_rating_ok CHECK (rating BETWEEN 1 AND 5)
);
