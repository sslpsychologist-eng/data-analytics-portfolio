-- BigQuery GoogleSQL. Substitueix YOUR_PROJECT_ID pel teu projecte (EU).
-- Executa els blocs per ordre. Les consultes de costos són proves separades.

-- NIVELL 1

-- EXERCICI 1

CREATE SCHEMA IF NOT EXISTS `YOUR_PROJECT_ID.sprint3_silver`
OPTIONS (
  location = 'EU',
  description = 'Dades netes i tipades'
);

-- Bronze: crear a la UI, regió EU.
-- Gold (Cloud Shell): bq --location=EU mk --dataset --description='Indicadors de negoci' YOUR_PROJECT_ID:sprint3_gold

-- EXERCICI 2

CREATE OR REPLACE EXTERNAL TABLE
  `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw`
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/ERP/transactions.csv'],
  field_delimiter = ';',
  skip_leading_rows = 1
);

CREATE OR REPLACE EXTERNAL TABLE
  `YOUR_PROJECT_ID.sprint3_bronze.companies_raw` (
    company_id STRING,
    company_name STRING,
    phone STRING,
    email STRING,
    country STRING,
    website STRING
  )
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/ERP/companies.csv'],
  skip_leading_rows = 1
);

CREATE OR REPLACE EXTERNAL TABLE
  `YOUR_PROJECT_ID.sprint3_bronze.american_users_raw`
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/CRM/american_users.csv'],
  skip_leading_rows = 1
);

CREATE OR REPLACE EXTERNAL TABLE
  `YOUR_PROJECT_ID.sprint3_bronze.european_users_raw`
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/CRM/european_users.csv'],
  skip_leading_rows = 1
);

CREATE OR REPLACE EXTERNAL TABLE
  `YOUR_PROJECT_ID.sprint3_bronze.credit_cards_raw`
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/CRM/credit_cards.csv'],
  skip_leading_rows = 1
);

-- EXERCICI 3: Carrega products.csv a sprint3_bronze.products_raw (taula nativa).

-- EXERCICI 4

-- a) Materialització de Dades (Assistit per IA)

CREATE OR REPLACE TABLE
  `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw_native`
AS
SELECT *
FROM `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw`;

-- b) Auditoria de Costos
SELECT id
FROM `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw`;

SELECT id
FROM `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw_native`;

-- c) El perill del LIMIT: comprovar cada consulta per separat amb Dry Run.
SELECT * FROM `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw_native`;
SELECT * FROM `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw_native` LIMIT 10;
SELECT id FROM `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw_native`;
SELECT * FROM `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw` LIMIT 10;
-- LIMIT no redueix habitualment els bytes llegits en una taula nativa no agrupada.
-- La projecció de columnes i el filtre de particions sí poden reduir-los.
-- En CSV externs el Dry Run pot no estimar els bytes reals.

-- EXERCICI 5

SELECT
  DATE(timestamp) AS data_transaccio,
  ROUND(SUM(amount), 2) AS total_ingressos
FROM `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw_native`
WHERE EXTRACT(YEAR FROM timestamp) = 2021
  AND declined = 0
GROUP BY data_transaccio
ORDER BY total_ingressos DESC
LIMIT 5;

-- EXERCICI 6
-- Informe d’operacions: inclou transaccions aprovades i rebutjades.

SELECT
  c.company_name,
  c.phone,
  c.country,
  DATE(t.timestamp) AS data_transaccio,
  ROUND(t.amount, 2) AS import_transaccio
FROM `YOUR_PROJECT_ID.sprint3_bronze.companies_raw` AS c
JOIN `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw_native` AS t
  ON c.company_id = t.business_id
WHERE t.amount BETWEEN 100 AND 200
  AND DATE(t.timestamp) IN (
    DATE '2015-04-29',
    DATE '2018-07-20',
    DATE '2024-03-13'
  )
ORDER BY t.amount DESC;

-------------------------------NIVELL 2-----------------------------------------------

-- EXERCICI 1

CREATE OR REPLACE TABLE
  `YOUR_PROJECT_ID.sprint3_silver.products_clean`
AS
SELECT
  SAFE_CAST(id AS INT64) AS product_id,
  product_name AS name,
  SAFE_CAST(REPLACE(REPLACE(CAST(price AS STRING), '$', ''), '€', '') AS FLOAT64) AS price,
  colour,
  weight,
  SAFE_CAST(REPLACE(warehouse_id, 'WH-', '') AS INT64) AS warehouse_id,
  category,
  brand,
  cost,
  launch_date
FROM `YOUR_PROJECT_ID.sprint3_bronze.products_raw`;

-- EXERCICI 2

CREATE OR REPLACE TABLE
  `YOUR_PROJECT_ID.sprint3_silver.transactions_clean`
AS
SELECT
  id AS transaction_id,
  * EXCEPT(id, timestamp, amount, lat, longitude, product_ids),
  SAFE_CAST(timestamp AS TIMESTAMP) AS timestamp,
  IFNULL(SAFE_CAST(amount AS FLOAT64), 0) AS amount,
  ARRAY(
    SELECT SAFE_CAST(TRIM(product_id) AS INT64)
    FROM UNNEST(SPLIT(product_ids, ',')) AS product_id
    WHERE SAFE_CAST(TRIM(product_id) AS INT64) IS NOT NULL
  ) AS product_ids,
  SAFE_CAST(lat AS FLOAT64) AS lat,
  SAFE_CAST(longitude AS FLOAT64) AS longitude
FROM `YOUR_PROJECT_ID.sprint3_bronze.transactions_raw`;

-- EXERCICI 3

CREATE OR REPLACE TABLE
  `YOUR_PROJECT_ID.sprint3_silver.users_combined`
AS
SELECT
  id AS user_id,
  name,
  surname,
  phone,
  email,
  birth_date,
  country,
  city,
  postal_code,
  address,
  'America' AS origin
FROM `YOUR_PROJECT_ID.sprint3_bronze.american_users_raw`
UNION ALL
SELECT
  id AS user_id,
  name,
  surname,
  phone,
  email,
  birth_date,
  country,
  city,
  postal_code,
  address,
  'Europe' AS origin
FROM `YOUR_PROJECT_ID.sprint3_bronze.european_users_raw`;

-- EXERCICI 4

CREATE OR REPLACE TABLE
  `YOUR_PROJECT_ID.sprint3_silver.companies_clean`
AS
SELECT *
FROM `YOUR_PROJECT_ID.sprint3_bronze.companies_raw`;

-- Model didàctic: utilitza exclusivament dades de targetes sintètiques autoritzades.
-- No emmagatzemis PIN, CVV ni dades de banda magnètica reals.
CREATE OR REPLACE TABLE
  `YOUR_PROJECT_ID.sprint3_silver.credit_cards_clean`
AS
SELECT
  id AS credit_cards_id,
  user_id,
  iban,
  pan,
  pin,
  cvv,
  track1,
  track2,
  expiring_date
FROM `YOUR_PROJECT_ID.sprint3_bronze.credit_cards_raw`;

---------------------------- NIVELL 3---------------------------------

-- EXERCICI 1

-- En GoogleSQL cal agrupar també els camps no agregats seleccionats.
CREATE OR REPLACE VIEW `YOUR_PROJECT_ID.sprint3_gold.v_marketing_kpis` AS
SELECT
  c.company_name,
  c.phone,
  c.country,
  ROUND(AVG(t.amount), 2) AS mitjana_compra,
  CASE
    WHEN AVG(t.amount) > 260 THEN 'Premium'
    ELSE 'Standard'
  END AS client_tier
FROM `YOUR_PROJECT_ID.sprint3_silver.companies_clean` c
JOIN `YOUR_PROJECT_ID.sprint3_silver.transactions_clean` t
  ON c.company_id = t.business_id
WHERE t.declined = 0
GROUP BY c.company_id, c.company_name, c.phone, c.country;

SELECT *
FROM `YOUR_PROJECT_ID.sprint3_gold.v_marketing_kpis`
ORDER BY client_tier ASC, mitjana_compra DESC; -- Premium precedeix Standard.

-- EXERCICI 2

CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.sprint3_gold.product_sales_ranking` AS
SELECT
  p.product_id,
  p.name,
  p.price,
  p.colour,
  IFNULL(v.total_sold, 0) AS total_sold
FROM `YOUR_PROJECT_ID.sprint3_silver.products_clean` AS p
LEFT JOIN (
  SELECT product_id_unnested, COUNT(*) AS total_sold
  FROM `YOUR_PROJECT_ID.sprint3_silver.transactions_clean` AS t
  CROSS JOIN UNNEST(t.product_ids) AS product_id_unnested
  WHERE t.declined = 0
  GROUP BY product_id_unnested
) AS v
  ON p.product_id = v.product_id_unnested;

-- EXERCICI 3
-- Exporta tots els resultats (CSV o Sheets) des de la consola.

SELECT *
FROM `YOUR_PROJECT_ID.sprint3_gold.product_sales_ranking`
ORDER BY total_sold DESC;
