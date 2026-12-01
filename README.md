# Food Delivery Database

A food delivery service requires a lot of coordination as it has to keep track of customers, restaurants, drivers, and orders. Our database stores all of that in Oracle and uses triggers to make sure every order actually makes sense. We used the same SQL Developer that we had in class.

## Files

- `tables.sql` makes all 11 tables.
- `triggers.sql` makes the triggers that check the business rules.
- `views.sql` makes the 3 views.
- `sample_data.sql` inserts sample data into the tables.
- `queries.sql` contains 13 queries that demonstrate the functionality of the database.
- `test_cases.sql` contains 19 test cases that check the business rules.
- `test_results.md` contains a summary of the test results.
- `test_output.txt` contains the output from testing.

## How to use it

We only used CSDB2 so connect to that under Villanova's Wi-Fi. Copy and paste the files into the worksheet and run them in this order:

1. `tables.sql`
2. `triggers.sql`
3. `views.sql`
4. `sample_data.sql`
5. `queries.sql`
6. `test_cases.sql`

The order matters because the triggers and views need the tables to already be there. 

The sample data is needed to run the provided queries and test cases and should only be inserted once. 

Errors in the test cases are intentional when testing invalid operations.

## Rules

- A customer can only have one default address.
- An order needs at least one item before advancing in status, and every item has to come from the same restaurant.
- You can't order from a restaurant that isn't active or order an item that isn't available.
- A driver can only have one active delivery at a time.
- A coupon only works if it is within its dates and the order hits the minimum.
- Only delivered orders can be reviewed and only once.
- The price gets copied into the order so changing the menu later doesn't mess up old orders.
- The delivery address has to belong to the customer who placed the order.

## Views

3 views are supported.

- `FD_DRIVER_VIEW` shows a driver their active deliveries, where to pick up, where to drop off, and who to call.
- `FD_CUSTOMER_VIEW` shows a customer their orders and what was in them.
- `FD_RESTAURANT_VIEW` shows a restaurant the open orders they still need to make.

Just add a WHERE with the id to see one person, like `SELECT * FROM FD_CUSTOMER_VIEW WHERE customer_id = 990001;`

## Sample Data

The sample dataset contains 29 records across all 11 tables. It includes active and inactive restaurants, available and unavailable menu items, and orders at different stages.

## Queries and Testing

We successfully ran 13 SQL queries using joins, subqueries, aggregate functions, and views. These queries demonstrate things like searching for available menu items, filtering allergens, calculating restaurant sales, and retrieving delivery information.

All 19 test cases passed. We tested both valid and invalid operations to make sure the constraints and triggers worked as intended. We also tested that changing the price of a menu item does not affect the price stored in previous orders.
