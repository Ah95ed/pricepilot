Migration Name: 011_coupons

Module: Coupons and Promotions

Tables to Generate:
- coupons
- coupon_rules
- coupon_usage

Business Rules:
- Coupon code must be unique.
- Usage must respect per-user and global limits.
- Expired coupons cannot be redeemed.

Expected Output:
- One complete migration SQL file for coupon tables.
