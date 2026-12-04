# Analytics engineering & SQL optimization

**Technology:** Google BigQuery (GoogleSQL), Looker Studio. **Origin:** IT Academy, Sprint 4 (revised coursework).

Optimize an e-commerce analytics model and provide analytical reports on VIP customers, sales trends, repeat purchases and product performance.

## What the SQL demonstrates
Partitioning by date, clustering by business ID, materialized views, CTEs, window functions, arrays, UDFs and a refreshable reporting table.

## Run
1. Complete [Cloud data engineering](../02-bigquery-data-engineering/) first. Replace `YOUR_PROJECT_ID` in `sprint4.sql`.
2. Use Dry Run for the diagnostic and both benchmark queries separately. Compare the same 30 calendar days and projection on both tables. Savings = `(original bytes - optimized bytes) / original bytes * 100`.
3. Execute the remaining SQL sections in order. The mock dates in `transactions_recent` are for benchmarking only; historical data are retained for business analysis.
4. Schedule only the final `CREATE OR REPLACE TABLE` statement at 07:00 in the business time zone if your BigQuery environment supports scheduled queries. Create the UDF beforehand.
5. Connect Looker Studio to `dim_transactions_flat` and label currency metrics in EUR. Use `COUNT_DISTINCT(transaction_id)` for orders. Never sum `total_ticket` across product rows, as it is repeated per line.

## Design decisions
Third-purchase ordering includes transaction ID as a deterministic tie-breaker. Daily change returns null if the prior calendar date is absent or the prior total is zero. Product counts are grouped by SKU, assuming a unique catalog name per SKU. Prices including VAT use a centralized 21% educational rule; the sum of catalog prices is not necessarily the actual charged revenue after discounts.

**Validation:** static SQL review only. No new BigQuery measurements, scheduled query deployment or Looker dashboard are claimed in this version. Use authorized synthetic data and avoid publishing customer contact fields.
