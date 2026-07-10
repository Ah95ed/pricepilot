Migration Name: 013_price_history

Module: Price History and Audit

Tables to Generate:
- price_history

Business Rules:
- Price history is append-only.
- Each record must link to market product and effective timestamp.

Expected Output:
- One complete migration SQL file for price history table.
