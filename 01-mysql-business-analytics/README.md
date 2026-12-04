# Relational databases & business analytics

**Technology:** MySQL 8.0. **Origin:** IT Academy, Sprint 2 (revised coursework).

Analyze e-commerce transactions, build a relational/star-style model and answer business questions about companies, customers, credit-card activity and product sales.

## What the SQL demonstrates
- JOINs, EXISTS/NOT EXISTS, aggregation, CASE, views and window functions.
- Primary and foreign keys, CSV ingestion and a transaction-product bridge.
- Safe, targeted updates/deletes and pre/post checks.

## Run locally
1. Use a disposable MySQL 8.0 database. Run the original course `estructura_dades` and `dades_introduir` SQL files before level 1; load `dades_introduir_credit.sql` at the marked step before adding the foreign key.
2. Replace `/path/to/data/` with your server's permitted CSV directory. Check delimiters, encoding, column order and line endings (`\n` or `\r\n`). The original course CSV files are not included.
3. Run `codigo_sprint2.sql` section by section. The star-schema block **drops and recreates** `nova_bd_transactions`; never run it on production data.
4. Review the results and Action Output. The IBAN update uses a placeholder, not a real account identifier.

## Design decisions
Sales exclude declined transactions. Transaction-activity questions may include both statuses. A card with fewer than three declines and no approval has insufficient history; cards with no activity are excluded from that calculation. The bridge preserves repeated product IDs by their position. Raw VARCHAR widths are retained pending profiling of the source CSVs.

```mermaid
erDiagram
    companies ||--o{ transactions : processes
    users ||--o{ transactions : makes
    credit_cards ||--o{ transactions : pays
    transactions ||--o{ transaction_products : contains
    products ||--o{ transaction_products : identifies
```

**Validation:** reviewed statically; not executed against MySQL because the source SQL and CSV files were not provided. The schema contains fields from the educational exercise; use only authorized synthetic data, never real PINs, CVVs or magnetic-stripe data.
