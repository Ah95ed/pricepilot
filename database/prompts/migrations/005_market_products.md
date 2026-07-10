Migration Name: 005_market_products

Module: Market Products and Pricing

Tables to Generate:
- market_products
- price_updates
- stock_updates
- availability_status

Business Rules:
- Product and branch pair must be unique.
- Price and stock audit tables are immutable.
- Only one active availability status per market product.

Expected Output:
- One complete migration SQL file for market product tables.
