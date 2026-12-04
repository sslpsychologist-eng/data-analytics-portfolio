# Cloud data engineering & ELT

**Technology:** Google BigQuery (GoogleSQL), Cloud Storage. **Origin:** IT Academy, Sprint 3 (revised coursework).

Build a three-layer analytics pipeline for e-commerce data: ingest external CSVs, materialize and clean records, and publish marketing KPIs and product sales rankings.

```mermaid
flowchart LR
    A[Cloud Storage CSVs] --> B[Bronze: external tables]
    P[Local products CSV] --> B
    B --> C[Silver: native cleaned tables]
    C --> D[Gold: marketing view and product ranking]
```

## Run
1. Create a Google Cloud project and replace every `YOUR_PROJECT_ID` in `sprint3_final.sql` with its ID.
2. Create the Bronze dataset in EU using the UI, Silver using the SQL provided, and Gold using the commented Cloud Shell command (or the UI). All datasets and sources must have compatible locations.
3. Load `products.csv` into `sprint3_bronze.products_raw` as a native table. Access to the course bucket and this CSV is required.
4. Execute the SQL sections in order. Run each benchmark query separately using Dry Run; record actual job bytes only if you choose to execute it.
5. Export the entire `product_sales_ranking` result if authorized.

## Design decisions
- SAFE_CAST protects conversions; missing/invalid amounts become zero per the assignment. Invalid product tokens are excluded. Review source quality before using these defaults for financial reporting.
- UNION ALL retains records and identifies their origin; it is not a deduplication procedure.
- Marketing tiers are sorted Premium first. Product counts exclude declined transactions and retain products with zero sales.
- BigQuery requires non-aggregated selected fields to be grouped or otherwise aggregated; explicit grouping is retained for marketing. Product counts are aggregated by ID before joining the catalog.

**Validation:** static review only; the BigQuery jobs, CSV export and byte measurements have not been rerun. Raw personal and payment data are not included; use only authorized synthetic data for this exercise.
