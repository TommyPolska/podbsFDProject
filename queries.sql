-- FD SQL Query demonstrations

--1: Search active restaurants by cuisine
SELECT restaurant_id, name, cuisine, address
FROM FD_RESTAURANT
WHERE is_active = 'Y' AND LOWER(cuisine) = 'italian'
ORDER BY name;

--2: Retrieve available menu items at active restaurants
SELECT r.name AS restaurant_name, m.name AS item_name, m.category, m.price
FROM FD_RESTAURANT r
JOIN FD_MENUITEM m ON r.restaurant_id = m.restaurant_id
WHERE r.is_active = 'Y' AND m.is_available = 'Y'
ORDER BY r.name, m.price;

--3: Search menu items with no recorded peanut allergen
SELECT r.name AS restaurant_name, m.name AS item_name, m.price
FROM FD_RESTAURANT r
JOIN FD_MENUITEM m ON r.restaurant_id = m.restaurant_id
WHERE r.is_active = 'Y' AND m.is_available = 'Y'
AND m.item_id NOT IN (
    SELECT ma.item_id
    FROM FD_MENUITEM_ALLERGEN ma
    JOIN FD_ALLERGEN a ON ma.allergen_id = a.allergen_id
    WHERE LOWER(a.name) LIKE '%peanut%'
)
ORDER BY r.name, m.name;

--4: Retrieve available drivers
SELECT driver_id, name, vehicle_type, status
FROM FD_DRIVER
WHERE status = 'available'
ORDER BY name;

--5: Customer order history
SELECT c.customer_id, c.name AS customer_name, o.order_id,
       r.name AS restaurant_name, o.status, o.placed_at, o.total
FROM FD_CUSTOMER c
JOIN FD_ORDERS o ON c.customer_id = o.customer_id
JOIN FD_RESTAURANT r ON o.restaurant_id = r.restaurant_id
ORDER BY c.customer_id, o.placed_at, o.order_id;

--6: Calculate food subtotal for each order
SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS food_subtotal
FROM FD_ORDERS o
JOIN FD_ORDERITEM oi ON o.order_id = oi.order_id
GROUP BY o.order_id
ORDER BY o.order_id;

--7: Delivered food sales before discounts and tips
SELECT r.restaurant_id, r.name AS restaurant_name,
       SUM(oi.quantity * oi.unit_price) AS delivered_food_sales
FROM FD_RESTAURANT r
JOIN FD_ORDERS o ON r.restaurant_id = o.restaurant_id
JOIN FD_ORDERITEM oi ON o.order_id = oi.order_id
WHERE o.status = 'delivered'
GROUP BY r.restaurant_id, r.name
ORDER BY delivered_food_sales DESC;

--8: Average restaurant ratings
SELECT r.restaurant_id, r.name AS restaurant_name,
       COUNT(rv.review_id) AS review_count, ROUND(AVG(rv.rating), 2) AS avg_rating
FROM FD_RESTAURANT r
JOIN FD_ORDERS o ON r.restaurant_id = o.restaurant_id
JOIN FD_REVIEW rv ON o.order_id = rv.order_id
GROUP BY r.restaurant_id, r.name
ORDER BY avg_rating DESC;

--9: Most ordered menu items excluding cancelled orders
SELECT m.item_id, m.name AS item_name, SUM(oi.quantity) AS units_ordered
FROM FD_MENUITEM m
JOIN FD_ORDERITEM oi ON m.item_id = oi.item_id
JOIN FD_ORDERS o ON oi.order_id = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY m.item_id, m.name
ORDER BY units_ordered DESC, m.item_id;

--10: Active deliveries with assigned drivers (driver view)
SELECT driver_id, order_id, status, restaurant_name, restaurant_address,
       customer_name, street, city, state, zip
FROM FD_DRIVER_VIEW
WHERE driver_id IS NOT NULL
ORDER BY driver_id, order_id;

--11: Customer order details (customer view)
SELECT customer_id, order_id, restaurant_name, status, item_name,
       quantity, unit_price, item_total
FROM FD_CUSTOMER_VIEW
ORDER BY customer_id, order_id, item_name;

--12: Restaurant kitchen orders (restaurant view)
SELECT restaurant_id, order_id, status, item_name, quantity
FROM FD_RESTAURANT_VIEW
ORDER BY restaurant_id, order_id, item_name;

--13: Menu add-ons (self-join)
SELECT p.name AS main_item, a.name AS addon, a.price
FROM FD_MENUITEM p
JOIN FD_MENUITEM a ON p.item_id = a.parent_item_id
ORDER BY p.name, a.name;
