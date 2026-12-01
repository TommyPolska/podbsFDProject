-- FD Database - Sample Data
-- Run after tables.sql, triggers.sql, and views.sql.

INSERT INTO FD_CUSTOMER (customer_id, name, email, phone)
VALUES (990001, 'Demo Customer One', 'personc-demo1@example.com', '5550101001');
INSERT INTO FD_CUSTOMER (customer_id, name, email, phone)
VALUES (990002, 'Demo Customer Two', 'personc-demo2@example.com', '5550101002');
INSERT INTO FD_ADDRESS (address_id, customer_id, street, city, state, zip, is_default)
VALUES (990001, 990001, '100 Demo Street', 'Villanova', 'PA', '19085', 'Y');
INSERT INTO FD_ADDRESS (address_id, customer_id, street, city, state, zip, is_default)
VALUES (990002, 990002, '200 Demo Street', 'Radnor', 'PA', '19087', 'Y');

INSERT INTO FD_RESTAURANT (restaurant_id, name, cuisine, address, is_active)
VALUES (990001, 'Demo Pizza', 'Italian', '10 Sample Avenue', 'Y');
INSERT INTO FD_RESTAURANT (restaurant_id, name, cuisine, address, is_active)
VALUES (990002, 'Demo Thai', 'Thai', '20 Sample Avenue', 'Y');
INSERT INTO FD_RESTAURANT (restaurant_id, name, cuisine, address, is_active)
VALUES (990003, 'Demo Closed Cafe', 'American', '30 Sample Avenue', 'N');

INSERT INTO FD_MENUITEM (item_id, restaurant_id, name, price, category, is_available)
VALUES (990001, 990001, 'Margherita Pizza', 12, 'Entree', 'Y');
INSERT INTO FD_MENUITEM (item_id, restaurant_id, name, price, category, is_available)
VALUES (990002, 990001, 'Garden Salad', 6, 'Side', 'Y');
INSERT INTO FD_MENUITEM (item_id, restaurant_id, name, price, category, is_available)
VALUES (990003, 990001, 'Garlic Bread', 5, 'Side', 'N');
INSERT INTO FD_MENUITEM (item_id, restaurant_id, name, price, category, is_available)
VALUES (990004, 990002, 'Peanut Noodles', 14, 'Entree', 'Y');
INSERT INTO FD_MENUITEM (item_id, restaurant_id, name, price, category, is_available)
VALUES (990005, 990003, 'Cafe Sandwich', 9, 'Entree', 'Y');
INSERT INTO FD_MENUITEM (item_id, restaurant_id, name, price, category, is_available, parent_item_id)
VALUES (990006, 990001, 'Extra Cheese', 2, 'Add-on', 'Y', 990001);

INSERT INTO FD_ALLERGEN (allergen_id, name) VALUES (9901, 'Demo Peanuts');
INSERT INTO FD_ALLERGEN (allergen_id, name) VALUES (9902, 'Demo Dairy');
INSERT INTO FD_MENUITEM_ALLERGEN (item_id, allergen_id) VALUES (990004, 9901);
INSERT INTO FD_MENUITEM_ALLERGEN (item_id, allergen_id) VALUES (990001, 9902);
INSERT INTO FD_MENUITEM_ALLERGEN (item_id, allergen_id) VALUES (990006, 9902);

INSERT INTO FD_DRIVER (driver_id, name, phone, vehicle_type, status)
VALUES (990001, 'Demo Driver One', '5550102001', 'car', 'on_delivery');
INSERT INTO FD_DRIVER (driver_id, name, phone, vehicle_type, status)
VALUES (990002, 'Demo Driver Two', '5550102002', 'bike', 'available');
INSERT INTO FD_COUPON (coupon_id, code, discount_pct, valid_from, valid_to, min_order_amt)
VALUES (990001, 'PERSONC10', 10, DATE '2026-11-01', DATE '2026-12-31', 30);
INSERT INTO FD_COUPON (coupon_id, code, discount_pct, valid_from, valid_to, min_order_amt)
VALUES (990002, 'PERSONCOLD', 10, DATE '2026-01-01', DATE '2026-01-31', 10);

INSERT INTO FD_ORDERS (order_id, customer_id, restaurant_id, address_id, status, placed_at, tip, total)
VALUES (99000001, 990001, 990001, 990001, 'placed', DATE '2026-11-30', 3, 27);
INSERT INTO FD_ORDERITEM (order_id, item_id, quantity) VALUES (99000001, 990001, 2);
UPDATE FD_ORDERS SET status = 'delivered', delivered_at = placed_at + 1/24
WHERE order_id = 99000001;
INSERT INTO FD_REVIEW (review_id, order_id, rating, review_comment)
VALUES (99000001, 99000001, 5, 'Demo review');

INSERT INTO FD_ORDERS (order_id, customer_id, restaurant_id, address_id, driver_id, status, placed_at, tip, total)
VALUES (99000002, 990002, 990002, 990002, 990001, 'placed', DATE '2026-11-30', 2, 16);
INSERT INTO FD_ORDERITEM (order_id, item_id, quantity) VALUES (99000002, 990004, 1);
UPDATE FD_ORDERS SET status = 'out_for_delivery' WHERE order_id = 99000002;

INSERT INTO FD_ORDERS (order_id, customer_id, restaurant_id, address_id, status, placed_at, total)
VALUES (99000003, 990001, 990001, 990001, 'placed', DATE '2026-11-30', 12);
INSERT INTO FD_ORDERITEM (order_id, item_id, quantity) VALUES (99000003, 990001, 1);

