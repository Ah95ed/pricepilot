Migration Name: 007_cart

Module: Shopping Cart

Tables to Generate:
- shopping_carts
- cart_items

Business Rules:
- One active cart per user.
- Cart items must reference valid market products.
- Item quantity must be positive.

Expected Output:
- One complete migration SQL file for cart tables.
