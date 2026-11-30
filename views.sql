-- DRIVER VIEW: what a driver needs for their current deliveries. Also where to pick up, where to drop off, and who to call
CREATE OR REPLACE VIEW FD_DRIVER_VIEW AS
SELECT O.driver_id, O.order_id,
    O.status,
    R.name AS restaurant_name,
    R.address AS restaurant_address,
    R.phone AS restaurant_phone,
    C.name AS customer_name,
    C.phone AS customer_phone,
    A.street,
    A.city,
    A.state,
    A.zip,
    O.tip
FROM FD_ORDERS O, FD_RESTAURANT R, FD_CUSTOMER C, FD_ADDRESS A
WHERE O.restaurant_id = R.restaurant_id
AND O.customer_id = C.customer_id
AND O.address_id = A.address_id
AND O.status IN ('preparing', 'out_for_delivery');

-- CUSTOMER VIEW: a customer's orders and what was in them
CREATE OR REPLACE VIEW FD_CUSTOMER_VIEW AS
SELECT O.customer_id,
    O.order_id,
    R.name AS restaurant_name,
    O.status,
    O.placed_at,
    O.delivered_at,
    M.name AS item_name,
    OI.quantity,
    OI.unit_price,
    OI.quantity * OI.unit_price AS item_total
FROM FD_ORDERS O, FD_RESTAURANT R, FD_ORDERITEM OI, FD_MENUITEM M
WHERE O.restaurant_id = R.restaurant_id
AND O.order_id = OI.order_id
AND OI.item_id = M.item_id;

-- RESTAURANT VIEW: what the kitchen needs to make: open orders and their items
CREATE OR REPLACE VIEW FD_RESTAURANT_VIEW AS
SELECT O.restaurant_id,
    O.order_id,
    O.status,
    O.placed_at,
    M.name AS item_name,
    OI.quantity
FROM FD_ORDERS O, FD_ORDERITEM OI, FD_MENUITEM M
WHERE O.order_id = OI.order_id
AND OI.item_id = M.item_id
AND O.status IN ('placed', 'preparing');
