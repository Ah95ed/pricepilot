# Part 04 — Business Rules

## Core Rules

- a product is created once in the central catalog.
- a supermarket does not create the product itself; it attaches the product to its branch context.
- pricing is stored per branch or supermarket context.
- barcode should be unique in the product catalog.
- a product should not be duplicated within the same branch pricing context.
- price changes should be tracked historically.
- coupon usage should be limited by validity and quota rules.
- users may save many favorite products.
- orders should reference branch-level product availability.
- audit logs should capture important data changes.
