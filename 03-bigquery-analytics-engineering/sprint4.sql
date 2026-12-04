-- BigQuery GoogleSQL. Requereix les taules Silver del projecte anterior.
-- Substitueix YOUR_PROJECT_ID. Les dates simulades només serveixen per al benchmark.
-- Executa les consultes de benchmark individualment amb Dry Run.

-- NIVELL 1
-- EXERCICI 1 (sense executar)

SELECT *
FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_clean` AS t
JOIN `YOUR_PROJECT_ID.sprint3_silver.companies_clean` AS c
  ON t.business_id = c.company_id
WHERE DATE(t.timestamp) = DATE '2022-03-12'
  AND c.country = 'Germany';

-- EXERCICI 2
-- Pas 1

CREATE OR REPLACE TABLE
  `YOUR_PROJECT_ID.sprint3_silver.transactions_recent`
AS
SELECT
  * EXCEPT(timestamp),
  TIMESTAMP_SUB(
    CURRENT_TIMESTAMP(),
    INTERVAL CAST(FLOOR(RAND() * 50) AS INT64) DAY
  ) AS timestamp
FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_clean`;

-- Pas 2

CREATE OR REPLACE TABLE
  `YOUR_PROJECT_ID.sprint3_gold.fact_transactions_optimized`
PARTITION BY DATE(timestamp)
CLUSTER BY business_id
AS
SELECT *
FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_recent`;

-- EXERCICI 3
-- Pas 1

SELECT *
FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_recent`
WHERE DATE(timestamp) BETWEEN DATE_SUB(CURRENT_DATE(), INTERVAL 29 DAY) AND CURRENT_DATE();

-- Pas 2
SELECT *
FROM `YOUR_PROJECT_ID.sprint3_gold.fact_transactions_optimized`
WHERE DATE(timestamp) BETWEEN DATE_SUB(CURRENT_DATE(), INTERVAL 29 DAY) AND CURRENT_DATE();

-- Estalvi (%) = (bytes originals - bytes optimitzats) / bytes originals * 100.

-- EXERCICI 4

CREATE OR REPLACE MATERIALIZED VIEW `YOUR_PROJECT_ID.sprint3_gold.mv_daily_sales`
AS
SELECT DATE(timestamp) AS data_venda, SUM(amount) AS vendes_totals
FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_clean`
WHERE declined = 0
GROUP BY data_venda;

SELECT *
FROM `YOUR_PROJECT_ID.sprint3_gold.mv_daily_sales`
ORDER BY data_venda;

-- NIVELL 2

-- EXERCICI 1

WITH vip_stats AS (
  SELECT
    user_id,
    ROUND(SUM(amount), 2) AS total_gastat,
    COUNT(transaction_id) AS num_compres,
    ROUND(AVG(amount), 2) AS tiquet_mig,
    ROUND(MAX(amount), 2) AS max_compra
  FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_clean`
  WHERE declined = 0
  GROUP BY user_id
  HAVING SUM(amount) > 500
)
SELECT
  u.user_id,
  CONCAT(u.name, ' ', u.surname) AS nom_complet,
  u.email,
  v.num_compres,
  v.tiquet_mig,
  v.max_compra,
  v.total_gastat
FROM vip_stats AS v
JOIN `YOUR_PROJECT_ID.sprint3_silver.users_combined` AS u
ON v.user_id = u.user_id
ORDER BY total_gastat DESC;

-- EXERCICI 2

-- LAG retorna la fila anterior; si falta un dia, no pressuposem vendes zero.
WITH vendes_comparades AS (
  SELECT
    data_venda,
    vendes_totals AS vendes_avui,
    IF(
      DATE_DIFF(data_venda, LAG(data_venda) OVER (ORDER BY data_venda), DAY) = 1,
      LAG(vendes_totals) OVER (ORDER BY data_venda),
      NULL
    ) AS vendes_ahir
  FROM `YOUR_PROJECT_ID.sprint3_gold.mv_daily_sales`
)
SELECT
  data_venda,
  ROUND(vendes_avui, 2) AS vendes_avui,
  ROUND(vendes_ahir, 2) AS vendes_ahir,
  ROUND(SAFE_DIVIDE(vendes_avui - vendes_ahir, vendes_ahir) * 100, 2) AS diff_percentual
FROM vendes_comparades
ORDER BY data_venda;

-- EXERCICI 3

SELECT
  data_venda,
  ROUND(vendes_totals, 2) AS vendes_avui,
  ROUND(
      SUM(vendes_totals) OVER (
          PARTITION BY EXTRACT(YEAR FROM data_venda)
          ORDER BY data_venda
          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
          ), 2) AS vendes_acumulades
FROM `YOUR_PROJECT_ID.sprint3_gold.mv_daily_sales`
ORDER BY data_venda;

-- EXERCICI 4

WITH tres_compres AS (
  SELECT
    user_id,
    timestamp,
    amount,
    ROW_NUMBER() OVER (
      PARTITION BY user_id
      ORDER BY timestamp, transaction_id
    ) AS num_compra
  FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_clean`
  WHERE declined = 0
  QUALIFY num_compra <= 3
),
tiquet_mitja AS (
  SELECT
    user_id,
    ROUND(AVG(amount), 2) AS mitjana_3_primeres_compres
  FROM tres_compres
  GROUP BY user_id
)

SELECT
  u.user_id,
  CONCAT(u.name, ' ', u.surname) AS nom_complet,
  u.email,
  DATE(tc.timestamp) AS data_tercera_compra,
  ROUND(tc.amount, 2) AS import_tercera_compra,
  tm.mitjana_3_primeres_compres
FROM `YOUR_PROJECT_ID.sprint3_silver.users_combined` AS u
JOIN tres_compres AS tc
  ON u.user_id = tc.user_id
  AND tc.num_compra = 3
JOIN tiquet_mitja AS tm
  ON u.user_id = tm.user_id;

-- NIVELL 3
-- EXERCICI 1

CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.sprint3_gold.dim_transactions_flat`
AS
SELECT
  tc.transaction_id,
  tc.timestamp,
  tc.amount AS total_ticket,
  product_id_unnested AS product_sku,
  pc.name AS product_name,
  pc.price AS product_price
FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_clean` AS tc
CROSS JOIN UNNEST(tc.product_ids) AS product_id_unnested
JOIN `YOUR_PROJECT_ID.sprint3_silver.products_clean` AS pc
  ON product_id_unnested = pc.product_id
WHERE tc.declined = 0;

-- EXERCICI 2
-- Cada SKU identifica un únic nom al catàleg; ANY_VALUE permet agrupar per SKU.

SELECT
  product_sku,
  ANY_VALUE(product_name) AS product_name,
  COUNT(*) AS total_vendes
FROM `YOUR_PROJECT_ID.sprint3_gold.dim_transactions_flat`
GROUP BY product_sku
ORDER BY total_vendes DESC, product_sku
LIMIT 5;

-- EXERCICI 3

CREATE OR REPLACE FUNCTION `YOUR_PROJECT_ID.sprint3_gold.calculate_tax`(amount FLOAT64)
RETURNS FLOAT64
AS (
  amount * 1.21
);

CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.sprint3_gold.dim_transactions_flat`
AS
SELECT
  tc.transaction_id,
  tc.timestamp,
  tc.amount AS total_ticket,
  product_id_unnested AS product_sku,
  pc.name AS product_name,
  pc.price AS product_price,
  ROUND(`YOUR_PROJECT_ID.sprint3_gold.calculate_tax`(pc.price), 2) AS product_price_tax_inc
FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_clean` AS tc
CROSS JOIN UNNEST(tc.product_ids) AS product_id_unnested
JOIN `YOUR_PROJECT_ID.sprint3_silver.products_clean` AS pc
  ON product_id_unnested = pc.product_id
WHERE tc.declined = 0;

-- Programa només el darrer CREATE TABLE a les 07:00 (zona horària del negoci).
-- Looker Studio: indica EUR als KPIs monetaris; no sumis total_ticket (es repeteix per producte).
