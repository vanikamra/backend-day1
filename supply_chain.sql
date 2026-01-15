--DDL
--Schema 
CREATE SCHEMA IF NOT EXISTS supply_chain;

SET search_path TO supply_chain;

-- Drop Tables
DROP TABLE IF EXISTS po_line CASCADE;
DROP TABLE IF EXISTS purchase_order CASCADE;
DROP TABLE IF EXISTS supplies CASCADE;
DROP TABLE IF EXISTS product CASCADE;
DROP TABLE IF EXISTS supplier CASCADE;

--Create Tables

CREATE TABLE supplier (
  supnr        CHAR(4) PRIMARY KEY NOT NULL,
  supname      VARCHAR(40) NOT NULL,
  supaddress   VARCHAR(50),
  supcity      VARCHAR(20),
  supstatus    SMALLINT CHECK (supstatus >= 0 AND supstatus <= 100),
  supcategory  VARCHAR(10) DEFAULT 'SILVER'
);

CREATE TABLE product (
  prodnr              CHAR(6) PRIMARY KEY NOT NULL,
  prodname            VARCHAR(60) NOT NULL UNIQUE,
  prodtype            VARCHAR(10) CHECK (prodtype IN ('white', 'red', 'rose', 'sparkling')),
  available_quantity  INTEGER,
  prodimage           BYTEA
);

DROP TABLE IF EXISTS supplies CASCADE;

CREATE TABLE supplies (
  supnr          CHAR(4) NOT NULL,
  prodnr         CHAR(6) NOT NULL,
  purchase_price DECIMAL(8,2),
  deliv_period   INTERVAL,
  CONSTRAINT pk_supplies PRIMARY KEY (supnr, prodnr),
  CONSTRAINT fk_supplies_supplier FOREIGN KEY (supnr)
    REFERENCES supplier(supnr)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_supplies_product FOREIGN KEY (prodnr)
    REFERENCES product(prodnr)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

COMMENT ON COLUMN supplies.purchase_price IS 'PURCHASE_PRICE IN EUR';
COMMENT ON COLUMN supplies.deliv_period   IS 'DELIV_PERIOD IN DAYS';

CREATE TABLE purchase_order (
  ponr    CHAR(7) PRIMARY KEY NOT NULL,
  podate  DATE,
  supnr   CHAR(4) NOT NULL,
  CONSTRAINT fk_po_supplier FOREIGN KEY (supnr)
    REFERENCES supplier(supnr)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE po_line (
  ponr      CHAR(7) NOT NULL,
  prodnr    CHAR(6) NOT NULL,
  quantity  INTEGER,
  CONSTRAINT pk_po_line PRIMARY KEY (ponr, prodnr),
  CONSTRAINT fk_pol_po FOREIGN KEY (ponr)
    REFERENCES purchase_order(ponr)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_pol_product FOREIGN KEY (prodnr)
    REFERENCES product(prodnr)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

TRUNCATE TABLE
  po_line,
  purchase_order,
  supplies,
  product,
  supplier
RESTART IDENTITY CASCADE;
--INSERT/UPDATE/DELETE
-- Insert 5 suppliers
INSERT INTO supplier (supnr, supname, supaddress, supcity, supstatus, supcategory) VALUES
('S1', 'Alpha Supply',   '10 Main St',    'Denver',  80, 'SILVER'),
('S2', 'Beta Traders',   '22 Lake Rd',    'Miami',   65, DEFAULT),
('S3', 'Gamma Vendors',  '5 Oak Ave',     'Boston',  55, 'SILVER'),
('S4', 'Delta Wholesale','99 Sunset Blvd','LA',      40, 'BRONZE'),
('S5', 'Omega Imports',  '7 Market St',   'NYC',     90, 'GOLD');

-- Insert  5 products
INSERT INTO product (prodnr, prodname, prodtype, available_quantity, prodimage) VALUES
('P1', 'White Wine A',     'white',      100, NULL),
('P2', 'Red Wine B',       'red',        200, NULL),
('P3', 'Rose Wine C',      'rose',        75, NULL),
('P4', 'Sparkling Wine D', 'sparkling',  60, NULL),
('P5', 'Red Wine E',       'red',        150, NULL);

--Insert  5 supplies 
INSERT INTO supplies (supnr, prodnr, purchase_price, deliv_period) VALUES
('S1', 'P1', 10.00, INTERVAL '2 days'),
('S2', 'P2', 12.50, INTERVAL '3 days'),
('S3', 'P3',  9.75, INTERVAL '4 days'),
('S4', 'P4', 15.00, INTERVAL '5 days'),
('S5', 'P5', 13.25, INTERVAL '6 days');

-- Insert  5 purchase orders
INSERT INTO purchase_order (ponr, podate, supnr) VALUES
('PO11', '2025-01-10', 'S1'),
('PO12', '2025-01-12', 'S2'),
('PO13', '2025-01-15', 'S3'),
('PO14', '2025-01-18', 'S4'),
('PO15', '2025-01-20', 'S5');

-- Insert 5 PO_LINE records
INSERT INTO po_line (ponr, prodnr, quantity) VALUES
('PO11', 'P1', 20),
('PO12', 'P2', 30),
('PO13', 'P3', 15),
('PO14', 'P4', 10),
('PO15', 'P5', 25);

-- View data
SELECT * FROM supplier ORDER BY supnr;
SELECT * FROM product ORDER BY prodnr;
SELECT * FROM supplies ORDER BY supnr, prodnr;
SELECT * FROM purchase_order ORDER BY ponr;
SELECT * FROM po_line ORDER BY ponr, prodnr;

-- Updates
-- Update SUPSTATUS of a specific supplier
UPDATE supplier
SET supstatus = 78
WHERE supnr = 'S4';


UPDATE product
SET available_quantity = available_quantity - 20
WHERE prodnr = 'P2';

-- View after updates 
SELECT supnr, supname, supstatus, supcategory FROM supplier ORDER BY supnr;
SELECT prodnr, prodname, available_quantity FROM product ORDER BY prodnr;

-- Delete
SELECT * FROM po_line WHERE ponr = 'PO11';


DELETE FROM purchase_order
WHERE ponr = 'PO11';


SELECT * FROM purchase_order ORDER BY ponr;
SELECT * FROM po_line ORDER BY ponr, prodnr;
