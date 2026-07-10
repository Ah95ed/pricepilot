Migration Name: 003_catalog

Module: Product Catalog

Tables to Generate:
- categories
- brands
- units
- products

Business Rules:
- Product barcode must be unique.
- Category hierarchy is allowed via parent reference.
- Brand and unit references are optional per product.

Expected Output:
- One complete migration SQL file for catalog tables.
