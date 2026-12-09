/* =====================================================================
   Advanced Databases · Day 1 · Practical Lab
   khalti_lite: a tiny digital-wallet database
   (illustrative teaching model, NOT Khalti's real design)

   Tested on MySQL 9.6 (also fine on 8.4 / 9.7 LTS). Most of it runs on
   MariaDB/XAMPP too; differences are marked "MariaDB".

   How to run it, one statement at a time:
     SQLyog ........ F9 = query under cursor · select lines + Ctrl+F9 = selection
     Workbench ..... Ctrl/Cmd+Enter = statement · Ctrl/Cmd+Shift+Enter = all
     DBeaver ....... Ctrl/Cmd+Enter = statement · Alt+X = whole script
   ===================================================================== */


-- ── LAB 0 · Say hello to your server ──────────────────────────────────
SELECT VERSION();            -- which MySQL am I running?
SHOW DATABASES;              -- databases that already exist
SELECT @@datadir;            -- the folder on YOUR disk where the data lives


-- ── LAB 1 · Create a database and a table ─────────────────────────────
DROP DATABASE IF EXISTS khalti_lite;   -- lets you re-run the lab from scratch
CREATE DATABASE khalti_lite;
USE khalti_lite;

CREATE TABLE wallet (
  wallet_id  INT AUTO_INCREMENT PRIMARY KEY,    -- unique id for every wallet
  owner      VARCHAR(60)   NOT NULL,
  phone      CHAR(10)      NOT NULL UNIQUE,     -- no two wallets share a phone
  city       VARCHAR(30),
  balance    DECIMAL(10,2) NOT NULL DEFAULT 0,  -- money: DECIMAL, never FLOAT
  created_at DATETIME      DEFAULT CURRENT_TIMESTAMP
);

DESCRIBE wallet;


-- ── LAB 2 · INSERT rows, then SELECT them back ────────────────────────
INSERT INTO wallet (owner, phone, city, balance) VALUES
  ('Aarav Shrestha', '9841000001', 'Kathmandu',   5000.00),
  ('Bina Gurung',    '9856000002', 'Pokhara',     1200.00),
  ('Chiran Thapa',   '9842000003', 'Biratnagar',   800.00),
  ('Dipika Rai',     '9861000004', 'Lalitpur',   15000.00),
  ('Momo Palace',    '9801000005', 'Kathmandu',      0.00);   -- a merchant

SELECT * FROM wallet;
SELECT owner, balance FROM wallet WHERE city = 'Kathmandu';
SELECT owner, balance FROM wallet ORDER BY balance DESC LIMIT 3;
SELECT COUNT(*) AS wallets, SUM(balance) AS total_money FROM wallet;


-- ── LAB 3 · UPDATE and DELETE (WHERE is your seatbelt!) ───────────────
UPDATE wallet SET balance = balance + 300 WHERE wallet_id = 2;   -- Bina loads Rs 300
UPDATE wallet SET city = 'Dharan' WHERE phone = '9842000003';    -- Chiran moved

INSERT INTO wallet (owner, phone, city) VALUES ('Test User', '9999999999', 'Nowhere');
DELETE FROM wallet WHERE phone = '9999999999';                   -- remove the test account

SELECT wallet_id, owner, city, balance FROM wallet;

-- NEVER run this:  UPDATE wallet SET balance = 0;
-- (no WHERE = every wallet in the country is emptied)


-- ── LAB 4 · Pay Rs 500 for momo: a TRANSACTION ────────────────────────
CREATE TABLE txn (
  txn_id      INT AUTO_INCREMENT PRIMARY KEY,
  from_wallet INT NOT NULL,
  to_wallet   INT NOT NULL,
  amount      DECIMAL(10,2) NOT NULL,
  note        VARCHAR(100),
  created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (from_wallet) REFERENCES wallet(wallet_id),
  FOREIGN KEY (to_wallet)   REFERENCES wallet(wallet_id)
);

START TRANSACTION;
  UPDATE wallet SET balance = balance - 500 WHERE wallet_id = 1;  -- Aarav pays
  UPDATE wallet SET balance = balance + 500 WHERE wallet_id = 5;  -- Momo Palace receives
  INSERT INTO txn (from_wallet, to_wallet, amount, note)
         VALUES (1, 5, 500, 'Buff momo x2');
COMMIT;

SELECT owner, balance FROM wallet WHERE wallet_id IN (1, 5);
SELECT txn_id, from_wallet, to_wallet, amount, note FROM txn;

-- Oops-proof: ROLLBACK undoes everything since START TRANSACTION
START TRANSACTION;
  UPDATE wallet SET balance = balance - 100000 WHERE wallet_id = 3;  -- typo: 100000, not 100
  SELECT owner, balance FROM wallet WHERE wallet_id = 3;             -- -99200.00 !!
ROLLBACK;
SELECT owner, balance FROM wallet WHERE wallet_id = 3;               -- 800.00 again


-- ── LAB 5 · How retrieval works: 100,000 rows + an INDEX ──────────────
SET SESSION cte_max_recursion_depth = 1000000;   -- MariaDB: skip this line

INSERT INTO wallet (owner, phone, city, balance)
WITH RECURSIVE seq AS (
  SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 100000
)
SELECT CONCAT('User ', n),
       CONCAT('97', LPAD(n, 8, '0')),
       ELT(1 + n % 5, 'Kathmandu', 'Pokhara', 'Lalitpur', 'Biratnagar', 'Butwal'),
       ROUND(RAND() * 20000, 2)
FROM seq;

-- MariaDB / XAMPP: if the INSERT above errors, use MariaDB's built-in
-- sequence table instead (same 100,000 rows):
--   INSERT INTO wallet (owner, phone, city, balance)
--   SELECT CONCAT('User ', seq), CONCAT('97', LPAD(seq, 8, '0')),
--          ELT(1 + seq % 5, 'Kathmandu', 'Pokhara', 'Lalitpur', 'Biratnagar', 'Butwal'),
--          ROUND(RAND() * 20000, 2)
--   FROM seq_1_to_100000;

SELECT COUNT(*) FROM wallet;                                    -- 100005

-- MySQL 9.x prints EXPLAIN as a tree ("Table scan" / "Index lookup");
-- MySQL 8.4 and MariaDB print a table (type = ALL / type = ref).
EXPLAIN SELECT * FROM wallet WHERE owner = 'User 77777';        -- type = ALL : full table scan
SELECT * FROM wallet WHERE owner = 'User 77777';                -- note the time

CREATE INDEX idx_owner ON wallet(owner);

EXPLAIN SELECT * FROM wallet WHERE owner = 'User 77777';        -- type = ref : index lookup
SELECT * FROM wallet WHERE owner = 'User 77777';                -- compare the time!


-- ── LAB 6 (stretch) · A mini "vector search" in plain SQL ─────────────
-- Each movie becomes a 4-number vector: how much action, comedy, romance, horror.
-- Real AI embeddings have 384 to 3,072 numbers, but the maths is the same.
CREATE TABLE movie (
  title   VARCHAR(60) PRIMARY KEY,
  action  DECIMAL(3,2),
  comedy  DECIMAL(3,2),
  romance DECIMAL(3,2),
  horror  DECIMAL(3,2)
);

INSERT INTO movie VALUES
  ('Kabaddi Kabaddi',   0.10, 0.85, 0.50, 0.00),
  ('Chhakka Panja',     0.10, 0.95, 0.30, 0.00),
  ('3 Idiots',          0.05, 0.85, 0.40, 0.00),
  ('Loot',              0.75, 0.35, 0.10, 0.05),
  ('Avengers: Endgame', 0.95, 0.40, 0.10, 0.05),
  ('RRR',               0.95, 0.20, 0.25, 0.00),
  ('Titanic',           0.20, 0.05, 0.95, 0.00),
  ('The Conjuring',     0.15, 0.00, 0.05, 0.95);

-- My taste, as a vector: lots of action, lots of comedy
SET @a = 0.9, @c = 0.8, @r = 0.1, @h = 0.0;

-- Cosine similarity: 1.000 = same direction (same "meaning"), 0 = unrelated
SELECT title,
       ROUND( (action*@a + comedy*@c + romance*@r + horror*@h)
            / ( SQRT(action*action + comedy*comedy + romance*romance + horror*horror)
              * SQRT(@a*@a + @c*@c + @r*@r + @h*@h) ), 3) AS similarity
FROM movie
ORDER BY similarity DESC
LIMIT 3;

-- Try another taste and run the SELECT again:
--   date night   SET @a = 0.0, @c = 0.6, @r = 0.9, @h = 0.0;
--   scare me     SET @a = 0.2, @c = 0.0, @r = 0.0, @h = 0.9;
