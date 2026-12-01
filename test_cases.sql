--FD Database - business rule tests
-- Run after running demo_data.sql.
-- Invalid operations are expected to return errors.

--Test 1: Valid order item and automatic price copying 
INSERT INTO FD_ORDERITEM (order_id, item_id, quantity)
VALUES (99000003, 990002, 2);
SELECT order_id, item_id, quantity, unit_price
FROM FD_ORDERITEM WHERE order_id = 99000003 AND item_id = 990002;

--Essentially reverts back to original data 
DELETE FROM FD_ORDERITEM WHERE order_id = 99000003 AND item_id = 990002;


--Test 2: Duplicate customer email 
INSERT INTO FD_CUSTOMER (customer_id, name, email)
VALUES (990003, 'Duplicate Email', 'personc-demo1@example.com');


--Test 3: Negative menu price 
INSERT INTO FD_MENUITEM (item_id, restaurant_id, name, price)
VALUES (990007, 990001, 'Invalid Price', -1);


--Test 4: Zero quantity 
INSERT INTO FD_ORDERITEM (order_id, item_id, quantity)
VALUES (99000003, 990002, 0);


--Test 5: Item from a different restaurant 
INSERT INTO FD_ORDERITEM (order_id, item_id, quantity)
VALUES (99000003, 990004, 1);


--Test 6: Unavailable menu item 
INSERT INTO FD_ORDERITEM (order_id, item_id, quantity)
VALUES (99000003, 990003, 1);


--Test 7: Inactive restaurant
INSERT INTO FD_ORDERS (order_id, customer_id, restaurant_id, address_id)
VALUES (99000004, 990001, 990003, 990001);


--Test 8: Review for an undelivered order
INSERT INTO FD_REVIEW (review_id, order_id, rating)
VALUES (99000002, 99000003, 4);


--Test 9: Second review for a delivered order 
INSERT INTO FD_REVIEW (review_id, order_id, rating)
VALUES (99000002, 99000001, 4);


--Test 10: Rating outside 1-5 
UPDATE FD_REVIEW SET rating = 6 WHERE review_id = 99000001;


--Test 11: Expired coupon 
INSERT INTO FD_ORDERS (order_id, customer_id, restaurant_id, address_id, coupon_id, placed_at)
VALUES (99000004, 990001, 990001, 990001, 990002, DATE '2026-11-30');


--Test 12: Order below coupon minimum 
INSERT INTO FD_ORDERS (order_id, customer_id, restaurant_id, address_id, coupon_id, placed_at)
VALUES (99000004, 990001, 990001, 990001, 990001, DATE '2026-11-30');
INSERT INTO FD_ORDERITEM (order_id, item_id, quantity) VALUES (99000004, 990001, 1);
UPDATE FD_ORDERS SET status = 'preparing' WHERE order_id = 99000004;

-- Delete the test order to revert back to original data
DELETE FROM FD_ORDERS WHERE order_id = 99000004;


--Test 13: Empty order cannot advance 
INSERT INTO FD_ORDERS (order_id, customer_id, restaurant_id, address_id)
VALUES (99000004, 990001, 990001, 990001);
UPDATE FD_ORDERS SET status = 'preparing' WHERE order_id = 99000004;

-- Delete the test order to revert back to original data
DELETE FROM FD_ORDERS WHERE order_id = 99000004;


--Test 14: Delivery address belongs to a different customer
INSERT INTO FD_ORDERS (order_id, customer_id, restaurant_id, address_id)
VALUES (99000004, 990001, 990001, 990002);


--Test 15: Second default address
INSERT INTO FD_ADDRESS (address_id, customer_id, street, city, state, zip, is_default)
VALUES (990003, 990001, '300 Demo Street', 'Villanova', 'PA', '19085', 'Y');


--Test 16: Driver with an existing active delivery 
UPDATE FD_ORDERS SET driver_id = 990001, status = 'preparing'
WHERE order_id = 99000003;


--Test 17: Historical price remains unchanged 
UPDATE FD_MENUITEM SET price = 15 WHERE item_id = 990001;
SELECT m.name, m.price AS current_price, oi.unit_price AS historical_price
FROM FD_MENUITEM m
JOIN FD_ORDERITEM oi ON m.item_id = oi.item_id
WHERE oi.order_id = 99000001 AND oi.item_id = 990001;

-- Restore the original price.
UPDATE FD_MENUITEM SET price = 12 WHERE item_id = 990001;


--Test 18: Delivery time before order time 
UPDATE FD_ORDERS SET delivered_at = placed_at - 1 WHERE order_id = 99000001;


--Test 19: Invalid order status 
UPDATE FD_ORDERS SET status = 'unknown' WHERE order_id = 99000003;


