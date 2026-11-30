-- can't order from a restaurant that is not active
CREATE OR REPLACE TRIGGER fd_rule4_restaurant
BEFORE INSERT ON FD_ORDERS
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM FD_RESTAURANT
    WHERE restaurant_id = :NEW.restaurant_id AND is_active = 'N';

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Rule 4: this restaurant is not active');
    END IF;
END;
/

-- the coupon has to be valid on the day the order is placed
CREATE OR REPLACE TRIGGER fd_rule7_coupon_dates
BEFORE INSERT ON FD_ORDERS
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM FD_COUPON
    WHERE coupon_id = :NEW.coupon_id
    AND TRUNC(:NEW.placed_at) NOT BETWEEN valid_from AND valid_to;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Rule 7: this coupon is expired or not valid yet');
    END IF;
END;
/

-- the item has to be from the same restaurant as the order
CREATE OR REPLACE TRIGGER fd_rule2_same_restaurant
BEFORE INSERT ON FD_ORDERITEM
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM FD_MENUITEM M, FD_ORDERS O
    WHERE M.item_id = :NEW.item_id
    AND O.order_id = :NEW.order_id
    AND M.restaurant_id <> O.restaurant_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Rule 2: this item is from a different restaurant');
    END IF;
END;
/

-- can't order an item that is not available
CREATE OR REPLACE TRIGGER fd_rule4_item
BEFORE INSERT ON FD_ORDERITEM
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM FD_MENUITEM
    WHERE item_id = :NEW.item_id AND is_available = 'N';

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Rule 4: this item is not available');
    END IF;
END;
/

-- copy the price from the menu into the order item
CREATE OR REPLACE TRIGGER fd_rule9_copy_price
BEFORE INSERT ON FD_ORDERITEM
FOR EACH ROW
BEGIN
    SELECT price INTO :NEW.unit_price
    FROM FD_MENUITEM
    WHERE item_id = :NEW.item_id;
END;
/

-- an order needs at least one item before its status can change
-- (it can still be cancelled)
CREATE OR REPLACE TRIGGER fd_rule2_has_items
BEFORE UPDATE OF status ON FD_ORDERS
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM FD_ORDERITEM
    WHERE order_id = :NEW.order_id;

    IF v_count = 0 AND :NEW.status <> 'cancelled' THEN
        RAISE_APPLICATION_ERROR(-20005, 'Rule 2: an order needs at least one item');
    END IF;
END;
/

-- the food total has to reach the coupon's minimum before the status can change
CREATE OR REPLACE TRIGGER fd_rule7_coupon_min
BEFORE UPDATE OF status ON FD_ORDERS
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM FD_COUPON
    WHERE coupon_id = :NEW.coupon_id
    AND min_order_amt > (SELECT NVL(SUM(quantity * unit_price), 0)
                         FROM FD_ORDERITEM
                         WHERE order_id = :NEW.order_id);

    IF v_count > 0 AND :NEW.status <> 'cancelled' THEN
        RAISE_APPLICATION_ERROR(-20006, 'Rule 7: order is below the coupon minimum');
    END IF;
END;
/

-- only delivered orders can get a review
CREATE OR REPLACE TRIGGER fd_rule8_review
BEFORE INSERT ON FD_REVIEW
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM FD_ORDERS
    WHERE order_id = :NEW.order_id AND status <> 'delivered';

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20007, 'Rule 8: only delivered orders can be reviewed');
    END IF;
END;
/

-- the delivery address has to belong to the customer who placed the order
CREATE OR REPLACE TRIGGER fd_address_owner
BEFORE INSERT OR UPDATE ON FD_ORDERS
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM FD_ADDRESS
    WHERE address_id = :NEW.address_id AND customer_id <> :NEW.customer_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20008, 'this address belongs to a different customer');
    END IF;
END;
/

-- a customer can only have one default address
CREATE OR REPLACE TRIGGER fd_rule1_one_default
AFTER INSERT OR UPDATE ON FD_ADDRESS
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM (SELECT customer_id
          FROM FD_ADDRESS
          WHERE is_default = 'Y'
          GROUP BY customer_id
          HAVING COUNT(*) > 1);

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20009, 'Rule 1: a customer can only have one default address');
    END IF;
END;
/

-- a driver can only have one active delivery at a time
CREATE OR REPLACE TRIGGER fd_rule6_one_delivery
AFTER INSERT OR UPDATE ON FD_ORDERS
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM (SELECT driver_id
          FROM FD_ORDERS
          WHERE status IN ('preparing', 'out_for_delivery')
          AND driver_id IS NOT NULL
          GROUP BY driver_id
          HAVING COUNT(*) > 1);

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'Rule 6: this driver already has an active delivery');
    END IF;
END;
/
