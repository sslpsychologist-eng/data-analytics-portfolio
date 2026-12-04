-- MySQL 8.0. Executa per blocs en un entorn de proves.
-- Adapta /path/to/data/ al directori autoritzat i el final de línia dels CSV.
-- No publiquis dades personals ni de targetes. Les columnes de pagament són exclusivament del model didàctic.
-- No emmagatzemis mai PIN, CVV ni dades de banda magnètica reals.

/* =========================
   NIVELL 1 - EXERCICI 1
   ========================= */

-- Executa primer els scripts originals estructura_dades i dades_introduir en una BD de proves.
USE transactions;
SHOW TABLES;
DESCRIBE company;
DESCRIBE `transaction`;


/* =========================
   NIVELL 1 - EXERCICI 2
   ========================= */

-- Exercici 2.1: Llistat dels paisos que estan generant vendes.
SELECT DISTINCT c.country
FROM company c
JOIN `transaction` t ON c.id = t.company_id
WHERE t.declined = 0;

-- Exercici 2.2: Des de quants paisos es generen les vendes?
SELECT COUNT(DISTINCT c.country) AS total_paisos
FROM company c
JOIN `transaction` t ON c.id = t.company_id
WHERE t.declined = 0;

-- Exercici 2.3: Identifica la companyia amb la mitjana mes gran de vendes.
SELECT c.company_name, ROUND(AVG(t.amount), 2) AS mitjana_vendes
FROM company c
JOIN `transaction` t ON c.id = t.company_id
WHERE t.declined = 0
GROUP BY c.id, c.company_name
ORDER BY AVG(t.amount) DESC, c.id
LIMIT 1;


/* =========================
   NIVELL 1 - EXERCICI 3: Utilitzant nomes subconsultes, sense JOIN
   ========================= */

-- 3.1 Transaccions d’Alemanya: totes les operacions, incloses les rebutjades.
-- En canvi, els indicadors de vendes només inclouen declined = 0.
SELECT *
FROM `transaction` t
WHERE EXISTS (
    SELECT 1
    FROM company c
    WHERE c.id = t.company_id
      AND c.country = 'Germany'
);

-- 3.2 Llista les empreses que han realitzat transaccions per un amount superior a la mitjana de totes les transaccions.
SELECT c.id, c.company_name
FROM company c
WHERE EXISTS (
    SELECT 1
    FROM `transaction` t
    WHERE t.company_id = c.id
      AND t.amount > (
          SELECT AVG(t2.amount)
          FROM `transaction` t2
      )
);

-- 3.3 Llista les empreses que no tenen transaccions registrades (no s’eliminen).
SELECT *
FROM company c
WHERE NOT EXISTS (
    SELECT 1
    FROM `transaction` t
    WHERE c.id = t.company_id
);


/* =========================
   NIVELL 1 - EXERCICI 4
   ========================= */

-- Executa aquest bloc una sola vegada sobre les dades inicials.

CREATE TABLE credit_card (
    id VARCHAR(15) PRIMARY KEY,
    iban VARCHAR(34),
    pan VARCHAR(25),
    pin VARCHAR(4),
    cvv VARCHAR(3),
    expiring_date VARCHAR(8)
);

-- Executa aquí el fitxer dades_introduir_credit.sql abans d’afegir la FK.

ALTER TABLE `transaction`
ADD CONSTRAINT fk_transaction_credit_card
FOREIGN KEY (credit_card_id)
REFERENCES credit_card(id);


/* =========================
   NIVELL 1 - EXERCICI 5
   ========================= */

SELECT id, iban
FROM credit_card
WHERE id = 'CcU-2938';

-- Substitueix IBAN_DEMO pel valor de l’enunciat només a l’entorn privat.
UPDATE credit_card
SET iban = 'IBAN_DEMO'
WHERE id = 'CcU-2938';

SELECT id, iban
FROM credit_card
WHERE id = 'CcU-2938';


/* =========================
   NIVELL 1 - EXERCICI 6
   ========================= */

INSERT INTO company (id)
VALUES ('b-9999');

INSERT INTO credit_card (id)
VALUES ('CcU-9999');

INSERT INTO `transaction` (id, credit_card_id, company_id, user_id, lat, longitude, amount, declined)
VALUES ('108B1D1D-5B23-A76C-55EF-C568E49A99DD', 'CcU-9999', 'b-9999', 9999, 829.999, -117.999, 111.11, 0);

SELECT *
FROM `transaction`
WHERE id = '108B1D1D-5B23-A76C-55EF-C568E49A99DD';


/* =========================
   NIVELL 1 - EXERCICI 7
   ========================= */

DESCRIBE credit_card;

ALTER TABLE credit_card
DROP COLUMN pan;

DESCRIBE credit_card;


/* =========================
   NIVELL 1 - EXERCICI 8
   ========================= */

-- ATENCIÓ: reinicialitza exclusivament la base de dades de pràctiques.
DROP DATABASE IF EXISTS nova_bd_transactions;
CREATE DATABASE nova_bd_transactions;
USE nova_bd_transactions;

DROP TABLE IF EXISTS companies;

CREATE TABLE companies (
    company_id VARCHAR(255) PRIMARY KEY,
    company_name VARCHAR(255),
    phone VARCHAR(255),
    email VARCHAR(255),
    country VARCHAR(255),
    website VARCHAR(255),
    merchant_category VARCHAR(255),
    merchant_price_position VARCHAR(255)
);

DROP TABLE IF EXISTS credit_cards;

CREATE TABLE credit_cards (
    id VARCHAR(255) PRIMARY KEY,
    user_id VARCHAR(255),
    iban VARCHAR(255),
    pan VARCHAR(255),
    pin VARCHAR(255),
    cvv VARCHAR(255),
    track1 VARCHAR(255),
    track2 VARCHAR(255),
    expiring_date VARCHAR(255),
    card_type VARCHAR(255),
    card_renewal_flag VARCHAR(255)
);

DROP TABLE IF EXISTS transactions;

-- Esquema de càrrega del CSV original. Cal perfilar les dades abans de reduir els VARCHAR.
CREATE TABLE transactions (
    id VARCHAR(255) PRIMARY KEY,
    card_id VARCHAR(255),
    business_id VARCHAR(255),
    timestamp VARCHAR(255),
    amount VARCHAR(255),
    declined VARCHAR(255),
    product_ids VARCHAR(255),
    user_id VARCHAR(255),
    lat VARCHAR(255),
    longitude VARCHAR(255),
    discount_amount VARCHAR(255),
    tax_amount VARCHAR(255),
    shipping_amount VARCHAR(255),
    channel VARCHAR(255),
    campaign_id VARCHAR(255),
    device_type VARCHAR(255),
    is_international VARCHAR(255),
    decline_reason VARCHAR(255),
    distance_km VARCHAR(255)
);

DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id VARCHAR(255) PRIMARY KEY,
    name VARCHAR(255),
    surname VARCHAR(255),
    phone VARCHAR(255),
    email VARCHAR(255),
    birth_date VARCHAR(255),
    country VARCHAR(255),
    city VARCHAR(255),
    postal_code VARCHAR(255),
    address VARCHAR(255),
    signup_date VARCHAR(255),
    user_segment VARCHAR(255),
    income_band VARCHAR(255),
    origin VARCHAR(10)
);

LOAD DATA
INFILE '/path/to/data/N1-Ex.8__companies.csv'
INTO TABLE companies
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA
INFILE '/path/to/data/N1-Ex.8__credit_cards.csv'
INTO TABLE credit_cards
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA
INFILE '/path/to/data/N1-Ex.8__transactions.csv'
INTO TABLE transactions
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA
INFILE '/path/to/data/N1-Ex.8__european_users.csv'
INTO TABLE users
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, name, surname, phone, email, birth_date, country, city, postal_code, address, signup_date, user_segment, income_band)
SET origin = 'Europe';

LOAD DATA
INFILE '/path/to/data/N1-Ex.8__american_users.csv'
INTO TABLE users
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, name, surname, phone, email, birth_date, country, city, postal_code, address, signup_date, user_segment, income_band)
SET origin = 'America';

-- Comprovar claus òrfenes abans de definir les FK (ha de retornar zero files).
SELECT transactions.user_id
FROM transactions
LEFT JOIN users
ON transactions.user_id = users.id
WHERE users.id IS NULL;

SELECT transactions.card_id
FROM transactions
LEFT JOIN credit_cards
ON transactions.card_id = credit_cards.id
WHERE credit_cards.id IS NULL;

SELECT transactions.business_id
FROM transactions
LEFT JOIN companies
ON transactions.business_id = companies.company_id
WHERE companies.company_id IS NULL;

-- Assignar FK.
ALTER TABLE transactions
ADD CONSTRAINT fk_transactions_users FOREIGN KEY (user_id) REFERENCES users(id),
ADD CONSTRAINT fk_transactions_credit_cards FOREIGN KEY (card_id) REFERENCES credit_cards(id),
ADD CONSTRAINT fk_transactions_companies FOREIGN KEY (business_id) REFERENCES companies(company_id);


/* =========================
   NIVELL 1 - EXERCICI 9
   ========================= */

SELECT u.id, u.name, u.surname
FROM users u
WHERE EXISTS (
    SELECT 1
    FROM transactions t
    WHERE t.user_id = u.id
    GROUP BY t.user_id
    HAVING COUNT(*) > 80
);


/* =========================
   NIVELL 1 - EXERCICI 10
   ========================= */

SELECT cc.iban,
       ROUND(AVG(t.amount), 2) AS mitjana_amount
FROM transactions t
JOIN credit_cards cc ON t.card_id = cc.id
JOIN companies c ON t.business_id = c.company_id
WHERE c.company_name = 'Donec Ltd'
GROUP BY cc.iban;


/* =========================
   NIVELL 2 - EXERCICI 1
   ========================= */

SELECT DATE(timestamp) AS data_transaccio,
       ROUND(SUM(amount), 2) AS total_vendes
FROM transactions
WHERE declined = 0
GROUP BY data_transaccio
ORDER BY total_vendes DESC
LIMIT 5;


/* =========================
   NIVELL 2 - EXERCICI 2
   ========================= */

SELECT c.company_name,
       c.phone,
       c.country,
       DATE(t.timestamp) AS data_transaccio,
       ROUND(t.amount, 2) AS import_transaccio
FROM companies c
JOIN transactions t ON c.company_id = t.business_id
WHERE t.declined = 0
  AND t.amount BETWEEN 350 AND 400
  AND DATE(t.timestamp) IN ('2015-04-29', '2018-07-20', '2024-03-13')
ORDER BY t.amount DESC;


/* =========================
   NIVELL 2 - EXERCICI 3
   ========================= */

SELECT c.company_id,
       c.company_name,
       COUNT(t.id) AS total_transaccions,
       CASE
           WHEN COUNT(t.id) >= 400 THEN 'igual o mes de 400 transaccions'
           ELSE 'menys de 400 transaccions'
       END AS transaccions_llindar400
FROM companies c
LEFT JOIN transactions t ON c.company_id = t.business_id
GROUP BY c.company_id
ORDER BY total_transaccions DESC;


/* =========================
   NIVELL 2 - EXERCICI 4
   ========================= */

USE transactions;

SELECT * FROM `transaction`
WHERE id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

DELETE FROM `transaction`
WHERE id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

SELECT * FROM `transaction`
WHERE id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

USE nova_bd_transactions;


/* =========================
   NIVELL 2 - EXERCICI 5
   ========================= */

DROP VIEW IF EXISTS VistaMarketing;

CREATE VIEW VistaMarketing AS
SELECT c.company_name,
       c.phone,
       c.country,
       ROUND(AVG(t.amount), 2) AS mitjana_compra
FROM companies c
JOIN transactions t ON c.company_id = t.business_id
WHERE t.declined = 0
GROUP BY c.company_id;

SELECT *
FROM VistaMarketing
ORDER BY mitjana_compra DESC;


/* =========================
   NIVELL 3 - EXERCICI 1
   ========================= */

DROP TABLE IF EXISTS estat_targetes;

-- Sense tres intents rebutjats ni cap aprovació, l’estat és indeterminat.
-- Les targetes sense cap transacció no formen part d’aquesta anàlisi.
CREATE TABLE estat_targetes AS
SELECT card_id,
       SUM(declined) AS total_declined,
       CASE
           WHEN SUM(declined) = 3 THEN 'inactiu'
           WHEN SUM(declined) < COUNT(*) THEN 'actiu'
           ELSE 'historial_insuficient'
       END AS estat_targeta
FROM (
    SELECT card_id,
           timestamp,
           declined,
           ROW_NUMBER() OVER (
               PARTITION BY card_id
               ORDER BY timestamp DESC, id DESC
           ) AS rn
    FROM transactions
) AS rn_table
WHERE rn <= 3
GROUP BY card_id;

SELECT COUNT(card_id) AS total_targetes_actives
FROM estat_targetes
WHERE estat_targeta = 'actiu';


/* =========================
   NIVELL 3 - EXERCICI 2
   ========================= */

DROP TABLE IF EXISTS transaction_products;
DROP TABLE IF EXISTS products;

CREATE TABLE products (
    id VARCHAR(255) PRIMARY KEY,
    product_name VARCHAR(255),
    price VARCHAR(255),
    colour VARCHAR(255),
    weight VARCHAR(255),
    warehouse_id VARCHAR(255),
    category VARCHAR(255),
    brand VARCHAR(255),
    cost VARCHAR(255),
    launch_date VARCHAR(255)
);

LOAD DATA
INFILE '/path/to/data/N1-Ex.8__products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Crear taula pont per representar els productes de cada transacció.
-- La posició conserva possibles repeticions del mateix producte.

CREATE TABLE transaction_products (
    transaction_id VARCHAR(255),
    product_id VARCHAR(255) NOT NULL,
    product_position INT UNSIGNED NOT NULL,
    PRIMARY KEY (transaction_id, product_position)
);

INSERT INTO transaction_products (transaction_id, product_id, product_position)
SELECT t.id, p.product_id, p.product_position
FROM transactions t
CROSS JOIN JSON_TABLE(
    CASE
        WHEN t.product_ids IS NULL OR TRIM(t.product_ids) = '' THEN '[]'
        ELSE CONCAT('["', REPLACE(REPLACE(t.product_ids, ' ', ''), ',', '","'), '"]')
    END,
    '$[*]' COLUMNS (
        product_id VARCHAR(255) PATH '$',
        product_position FOR ORDINALITY
    )
) AS p;

ALTER TABLE transaction_products
ADD CONSTRAINT fk_transaction_id FOREIGN KEY (transaction_id) REFERENCES transactions(id),
ADD CONSTRAINT fk_product_id FOREIGN KEY (product_id) REFERENCES products(id);

SELECT p.id AS product_id, p.product_name, COUNT(t.id) AS total_vendes
FROM products p
LEFT JOIN transaction_products tp ON p.id = tp.product_id
LEFT JOIN transactions t ON tp.transaction_id = t.id AND t.declined = 0
GROUP BY p.id
ORDER BY total_vendes DESC, p.id;
