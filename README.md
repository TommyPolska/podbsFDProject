Food Delivery Database

A food delivery service requires a lot of coordination as it has to keep track of
customers, restaurants, drivers, and orders. Our database stores all of that in Oracle
and uses triggers to make sure every order actually makes sense.
We used the same sql dev that we had in class.

Files

tables.sql makes all 11 tables.
triggers.sql makes the triggers that check the business rules.
views.sql makes the 3 views.

How to use it

We only used CSDB2 so connect to that under Villanova's wifi.
Copy and paste the files into the worksheet and run them in this order. tables.sql first,
then triggers.sql, then views.sql. The order matters because the triggers and views
need the tables to already be there.
Use Run Script instead of the normal run button or else only the first part runs.
The test data is optional. Feel free to make or use your own.

Build queries as you please.

Rules

A customer can only have one default address.
An order needs at least one item and every item has to come from the same restaurant.
You can't order from a restaurant that isn't active or order an item that isn't available.
A driver can only have one active delivery at a time.
A coupon only works if it is within its dates and the order hits the minimum.
Only delivered orders can be reviewed and only once.
The price gets copied into the order so changing the menu later doesn't mess up old orders.
The delivery address has to belong to the customer who placed the order.

Views

3 views are supported.
FD_DRIVER_VIEW shows a driver their active deliveries, where to pick up, where to drop off, and who to call.
FD_CUSTOMER_VIEW shows a customer their orders and what was in them.
FD_RESTAURANT_VIEW shows a restaurant the open orders they still need to make.
Just add a WHERE with the id to see one person, like SELECT * FROM FD_CUSTOMER_VIEW WHERE customer_id = 1;

