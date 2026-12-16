-- ONE CONNECTED DATABASE FOR ALL FOUR DBMS PHASES
-- MySQL 8.0+ / MySQL Workbench
-- Phase 1 requirements + Phase 2 stationery relational design
-- Phase 3 Jaginka ERP normalized relational design
-- Phase 4 cursors, stored procedures, functions and triggers
-- Run the ENTIRE file from top to bottom in one Workbench query tab.
-- This script uses bridge foreign keys so legacy stationery records can be linked
-- to their corresponding Jaginka ERP master/transaction records.
CREATE DATABASE IF NOT EXISTS JAGINKA_COMPLETE_DB;
USE JAGINKA_COMPLETE_DB;

-- STATIONERY MODULE (Phase 1 requirements + Phase 2 relational design)
-- PHASE 1: Stationery Inventory Management System
-- Requirement-derived starter schema. Phase 1 report is a case study/specification;
-- the detailed relational mapping is supplied in Phase 2.
CREATE TABLE STATIONERY_CATEGORY (
  STATIONERY_CATEGORY_ID INT AUTO_INCREMENT PRIMARY KEY,
  STATIONERY_CATEGORY_Name VARCHAR(100) NOT NULL UNIQUE,
  Description VARCHAR(255),
  Storage_Location VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE Stationery_Item (
  Item_ID INT AUTO_INCREMENT PRIMARY KEY,
  Item_Name VARCHAR(150) NOT NULL,
  STATIONERY_CATEGORY_ID INT NOT NULL,
  Brand VARCHAR(100),
  Description VARCHAR(255),
  Unit_Price DECIMAL(10,2) NOT NULL,
  Reorder_Level INT NOT NULL DEFAULT 0,
  Availability_Status ENUM('Available','Unavailable','Discontinued') NOT NULL,
  CONSTRAINT chk_p1_item_price CHECK (Unit_Price >= 0),
  CONSTRAINT chk_p1_reorder CHECK (Reorder_Level >= 0),
  CONSTRAINT fk_p1_item_category FOREIGN KEY (STATIONERY_CATEGORY_ID)
    REFERENCES STATIONERY_CATEGORY(STATIONERY_CATEGORY_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE STATIONERY_SUPPLIER (
  STATIONERY_SUPPLIER_ID INT AUTO_INCREMENT PRIMARY KEY,
  STATIONERY_SUPPLIER_Name VARCHAR(150) NOT NULL,
  Contact_Person VARCHAR(120),
  Phone VARCHAR(25),
  Email VARCHAR(254),
  Street VARCHAR(150), City VARCHAR(80), State VARCHAR(80), Postal_Code VARCHAR(15),
  STATIONERY_SUPPLIER_Status ENUM('Active','Inactive') NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Employee (
  Employee_ID INT AUTO_INCREMENT PRIMARY KEY,
  First_Name VARCHAR(80) NOT NULL,
  Last_Name VARCHAR(80) NOT NULL,
  Phone VARCHAR(25),
  Email VARCHAR(254) UNIQUE,
  Role VARCHAR(30) NOT NULL,
  Employment_Status ENUM('Active','Inactive') NOT NULL
) ENGINE=InnoDB;

CREATE TABLE STATIONERY_PURCHASE (
  Purchase_ID INT AUTO_INCREMENT PRIMARY KEY,
  Purchase_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  STATIONERY_SUPPLIER_ID INT NOT NULL,
  Employee_ID INT NOT NULL,
  Total_Amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  Purchase_Status ENUM('Pending','Received','Completed','Cancelled') NOT NULL,
  CHECK (Total_Amount >= 0),
  FOREIGN KEY (STATIONERY_SUPPLIER_ID) REFERENCES STATIONERY_SUPPLIER(STATIONERY_SUPPLIER_ID),
  FOREIGN KEY (Employee_ID) REFERENCES Employee(Employee_ID)
) ENGINE=InnoDB;

CREATE TABLE STATIONERY_PURCHASE_ITEM (
  Purchase_Item_ID INT AUTO_INCREMENT PRIMARY KEY,
  Purchase_ID INT NOT NULL,
  Item_ID INT NOT NULL,
  Quantity INT NOT NULL,
  Unit_Cost DECIMAL(10,2) NOT NULL,
  Subtotal DECIMAL(12,2) GENERATED ALWAYS AS (Quantity * Unit_Cost) STORED,
  CHECK (Quantity > 0), CHECK (Unit_Cost >= 0),
  FOREIGN KEY (Purchase_ID) REFERENCES STATIONERY_PURCHASE(Purchase_ID),
  FOREIGN KEY (Item_ID) REFERENCES Stationery_Item(Item_ID)
) ENGINE=InnoDB;

CREATE TABLE Inventory (
  Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
  Item_ID INT NOT NULL UNIQUE,
  Quantity_In_Stock INT NOT NULL DEFAULT 0,
  Reorder_Level INT NOT NULL DEFAULT 0,
  Last_Updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  Stock_Status ENUM('In Stock','Low Stock','Out of Stock','Discontinued') NOT NULL,
  CHECK (Quantity_In_Stock >= 0), CHECK (Reorder_Level >= 0),
  FOREIGN KEY (Item_ID) REFERENCES Stationery_Item(Item_ID)
) ENGINE=InnoDB;

CREATE TABLE STATIONERY_CUSTOMER (
  STATIONERY_CUSTOMER_ID INT AUTO_INCREMENT PRIMARY KEY,
  First_Name VARCHAR(80) NOT NULL, Last_Name VARCHAR(80) NOT NULL,
  Phone VARCHAR(25), Email VARCHAR(254),
  Street VARCHAR(150), City VARCHAR(80), State VARCHAR(80), Postal_Code VARCHAR(15)
) ENGINE=InnoDB;

CREATE TABLE STATIONERY_SALE (
  Sale_ID INT AUTO_INCREMENT PRIMARY KEY,
  Sale_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  STATIONERY_CUSTOMER_ID INT NULL, Employee_ID INT NOT NULL,
  Total_Amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  Discount DECIMAL(12,2) NOT NULL DEFAULT 0,
  Net_Amount DECIMAL(12,2) GENERATED ALWAYS AS (Total_Amount - Discount) STORED,
  Sale_Status ENUM('Pending','Completed','Returned','Cancelled') NOT NULL,
  CHECK (Total_Amount >= 0), CHECK (Discount >= 0 AND Discount <= Total_Amount),
  FOREIGN KEY (STATIONERY_CUSTOMER_ID) REFERENCES STATIONERY_CUSTOMER(STATIONERY_CUSTOMER_ID),
  FOREIGN KEY (Employee_ID) REFERENCES Employee(Employee_ID)
) ENGINE=InnoDB;

CREATE TABLE STATIONERY_SALE_ITEM (
  Sale_Item_ID INT AUTO_INCREMENT PRIMARY KEY,
  Sale_ID INT NOT NULL, Item_ID INT NOT NULL,
  Quantity INT NOT NULL, Unit_Price DECIMAL(10,2) NOT NULL,
  Subtotal DECIMAL(12,2) GENERATED ALWAYS AS (Quantity * Unit_Price) STORED,
  CHECK (Quantity > 0), CHECK (Unit_Price >= 0),
  FOREIGN KEY (Sale_ID) REFERENCES STATIONERY_SALE(Sale_ID),
  FOREIGN KEY (Item_ID) REFERENCES Stationery_Item(Item_ID)
) ENGINE=InnoDB;

CREATE TABLE STATIONERY_PAYMENT (
  STATIONERY_PAYMENT_ID INT AUTO_INCREMENT PRIMARY KEY,
  Sale_ID INT NOT NULL,
  STATIONERY_PAYMENT_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Amount DECIMAL(12,2) NOT NULL,
  STATIONERY_PAYMENT_Method VARCHAR(20) NOT NULL,
  Transaction_Reference VARCHAR(100) UNIQUE,
  STATIONERY_PAYMENT_Status ENUM('Successful','Pending','Failed') NOT NULL,
  CHECK (Amount > 0),
  FOREIGN KEY (Sale_ID) REFERENCES STATIONERY_SALE(Sale_ID)
) ENGINE=InnoDB;

CREATE TABLE Stock_Adjustment (
  Adjustment_ID INT AUTO_INCREMENT PRIMARY KEY,
  Item_ID INT NOT NULL, Employee_ID INT NOT NULL,
  Adjustment_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Adjustment_Quantity INT NOT NULL,
  Reason VARCHAR(255) NOT NULL,
  CHECK (Adjustment_Quantity <> 0),
  FOREIGN KEY (Item_ID) REFERENCES Stationery_Item(Item_ID),
  FOREIGN KEY (Employee_ID) REFERENCES Employee(Employee_ID)
) ENGINE=InnoDB;

CREATE TABLE STATIONERY_SUPPLIER_Phone (
  STATIONERY_SUPPLIER_ID INT NOT NULL,
  Phone VARCHAR(25) NOT NULL,
  PRIMARY KEY (STATIONERY_SUPPLIER_ID, Phone),
  FOREIGN KEY (STATIONERY_SUPPLIER_ID) REFERENCES STATIONERY_SUPPLIER(STATIONERY_SUPPLIER_ID)
) ENGINE=InnoDB;




-- JAGINKA ERP RELATIONAL TABLES (PHASE 3)
CREATE TABLE `USER` (
 user_id BIGINT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(120) NOT NULL,
 email VARCHAR(180) NOT NULL UNIQUE, password_hash VARCHAR(255) NOT NULL,
 role ENUM('admin','manager','staff') NOT NULL DEFAULT 'staff',
 is_active BOOLEAN NOT NULL DEFAULT TRUE, last_login DATETIME,
 created_by BIGINT NULL, legacy_employee_id INT NULL, created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id),
 FOREIGN KEY (legacy_employee_id) REFERENCES Employee(Employee_ID)
) ENGINE=InnoDB;

CREATE TABLE CUSTOMER (
 customer_id BIGINT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(150) NOT NULL,
 phone VARCHAR(30), email VARCHAR(180), address VARCHAR(255), city VARCHAR(100),
 state VARCHAR(100) DEFAULT 'Punjab', pincode VARCHAR(15), gstin VARCHAR(20), pan VARCHAR(20),
 opening_balance DECIMAL(14,2) DEFAULT 0, current_balance DECIMAL(14,2) DEFAULT 0,
 credit_limit DECIMAL(14,2) DEFAULT 0, is_active BOOLEAN DEFAULT TRUE, notes TEXT,
 created_by BIGINT, legacy_customer_id INT NULL, created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id),
 FOREIGN KEY (legacy_customer_id) REFERENCES STATIONERY_CUSTOMER(STATIONERY_CUSTOMER_ID)
) ENGINE=InnoDB;

CREATE TABLE SUPPLIER (
 supplier_id BIGINT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(150) NOT NULL,
 phone VARCHAR(30), email VARCHAR(180), address VARCHAR(255), city VARCHAR(100),
 state VARCHAR(100) DEFAULT 'Punjab', pincode VARCHAR(15), gstin VARCHAR(20), pan VARCHAR(20),
 opening_balance DECIMAL(14,2) DEFAULT 0, current_balance DECIMAL(14,2) DEFAULT 0,
 is_active BOOLEAN DEFAULT TRUE, notes TEXT, created_by BIGINT,
 legacy_supplier_id INT NULL, created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id),
 FOREIGN KEY (legacy_supplier_id) REFERENCES STATIONERY_SUPPLIER(STATIONERY_SUPPLIER_ID)
) ENGINE=InnoDB;

CREATE TABLE CATEGORY (
 category_id BIGINT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(120) NOT NULL UNIQUE,
 description TEXT, is_active BOOLEAN DEFAULT TRUE, created_by BIGINT,
 created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE BRAND (
 brand_id BIGINT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(120) NOT NULL UNIQUE,
 description TEXT, is_active BOOLEAN DEFAULT TRUE, created_by BIGINT,
 created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE PRODUCT (
 product_id BIGINT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(160) NOT NULL,
 item_code VARCHAR(80) NOT NULL UNIQUE, sku VARCHAR(80), category_id BIGINT, brand_id BIGINT,
 hsn_code VARCHAR(30), unit VARCHAR(20) DEFAULT 'pcs', opening_qty DECIMAL(14,3) DEFAULT 0,
 opening_rate DECIMAL(14,2) DEFAULT 0, purchase_rate DECIMAL(14,2) DEFAULT 0,
 selling_rate DECIMAL(14,2) DEFAULT 0, mrp DECIMAL(14,2) DEFAULT 0,
 gst_percent DECIMAL(5,2) DEFAULT 18, available_qty DECIMAL(14,3) DEFAULT 0,
 min_stock_level DECIMAL(14,3) DEFAULT 0, is_active BOOLEAN DEFAULT TRUE, created_by BIGINT,
 legacy_item_id INT NULL, created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (category_id) REFERENCES CATEGORY(category_id),
 FOREIGN KEY (brand_id) REFERENCES BRAND(brand_id),
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id),
 FOREIGN KEY (legacy_item_id) REFERENCES Stationery_Item(Item_ID)
) ENGINE=InnoDB;

CREATE TABLE SALES_INVOICE (
 sales_invoice_id BIGINT AUTO_INCREMENT PRIMARY KEY, invoice_number VARCHAR(80) NOT NULL UNIQUE,
 invoice_date DATETIME, due_date DATE, customer_id BIGINT, customer_name_snapshot VARCHAR(150) NOT NULL,
 customer_address_snapshot VARCHAR(255), customer_gstin_snapshot VARCHAR(30),
 customer_state_snapshot VARCHAR(100), place_of_supply VARCHAR(100), seller_gstin VARCHAR(30),
 is_intra_state BOOLEAN DEFAULT TRUE, subtotal DECIMAL(14,2) DEFAULT 0,
 total_discount DECIMAL(14,2) DEFAULT 0, total_taxable DECIMAL(14,2) DEFAULT 0,
 total_cgst DECIMAL(14,2) DEFAULT 0, total_sgst DECIMAL(14,2) DEFAULT 0,
 total_igst DECIMAL(14,2) DEFAULT 0, total_gst DECIMAL(14,2) DEFAULT 0,
 grand_total DECIMAL(14,2) DEFAULT 0, round_off DECIMAL(14,2) DEFAULT 0,
 final_amount DECIMAL(14,2) DEFAULT 0, amount_in_words VARCHAR(255),
 paid_amount DECIMAL(14,2) DEFAULT 0, balance_amount DECIMAL(14,2) DEFAULT 0,
 payment_status VARCHAR(20) DEFAULT 'unpaid', notes TEXT, terms_conditions TEXT,
 is_credit_note BOOLEAN DEFAULT FALSE, original_invoice_id BIGINT,
 legacy_sale_id INT NULL, status VARCHAR(20) DEFAULT 'confirmed', created_by BIGINT, created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (customer_id) REFERENCES CUSTOMER(customer_id),
 FOREIGN KEY (original_invoice_id) REFERENCES SALES_INVOICE(sales_invoice_id),
 FOREIGN KEY (legacy_sale_id) REFERENCES STATIONERY_SALE(Sale_ID),
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE SALES_INVOICE_ITEM (
 sales_item_id BIGINT AUTO_INCREMENT PRIMARY KEY, sales_invoice_id BIGINT NOT NULL,
 product_id BIGINT, product_name_snapshot VARCHAR(160) NOT NULL, hsn_code VARCHAR(30),
 quantity DECIMAL(14,3) NOT NULL, unit VARCHAR(20) DEFAULT 'pcs', rate DECIMAL(14,2) NOT NULL,
 discount_percent DECIMAL(5,2) DEFAULT 0, discount_amount DECIMAL(14,2) DEFAULT 0,
 taxable_amount DECIMAL(14,2) DEFAULT 0, gst_percent DECIMAL(5,2) DEFAULT 18,
 cgst_amount DECIMAL(14,2) DEFAULT 0, sgst_amount DECIMAL(14,2) DEFAULT 0,
 igst_amount DECIMAL(14,2) DEFAULT 0, total_amount DECIMAL(14,2) DEFAULT 0,
 FOREIGN KEY (sales_invoice_id) REFERENCES SALES_INVOICE(sales_invoice_id),
 FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id)
) ENGINE=InnoDB;

CREATE TABLE PURCHASE (
 purchase_id BIGINT AUTO_INCREMENT PRIMARY KEY, purchase_number VARCHAR(80) NOT NULL UNIQUE,
 supplier_id BIGINT NOT NULL, invoice_number VARCHAR(100), invoice_date DATETIME,
 subtotal DECIMAL(14,2) DEFAULT 0, total_discount DECIMAL(14,2) DEFAULT 0,
 total_taxable DECIMAL(14,2) DEFAULT 0, total_cgst DECIMAL(14,2) DEFAULT 0,
 total_sgst DECIMAL(14,2) DEFAULT 0, total_igst DECIMAL(14,2) DEFAULT 0,
 total_gst DECIMAL(14,2) DEFAULT 0, grand_total DECIMAL(14,2) DEFAULT 0,
 paid_amount DECIMAL(14,2) DEFAULT 0, balance_amount DECIMAL(14,2) DEFAULT 0,
 payment_status VARCHAR(20) DEFAULT 'pending', notes TEXT, is_return BOOLEAN DEFAULT FALSE,
 original_purchase_id BIGINT, legacy_stationery_purchase_id INT NULL,
 status VARCHAR(20) DEFAULT 'confirmed', created_by BIGINT,
 created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (supplier_id) REFERENCES SUPPLIER(supplier_id),
 FOREIGN KEY (original_purchase_id) REFERENCES PURCHASE(purchase_id),
 FOREIGN KEY (legacy_stationery_purchase_id) REFERENCES STATIONERY_PURCHASE(Purchase_ID),
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE PURCHASE_ITEM (
 purchase_item_id BIGINT AUTO_INCREMENT PRIMARY KEY, purchase_id BIGINT NOT NULL,
 product_id BIGINT, product_name_snapshot VARCHAR(160) NOT NULL, hsn_code VARCHAR(30),
 quantity DECIMAL(14,3) NOT NULL, unit VARCHAR(20) DEFAULT 'pcs', rate DECIMAL(14,2) NOT NULL,
 discount_percent DECIMAL(5,2) DEFAULT 0, discount_amount DECIMAL(14,2) DEFAULT 0,
 taxable_amount DECIMAL(14,2) DEFAULT 0, gst_percent DECIMAL(5,2) DEFAULT 18,
 cgst_amount DECIMAL(14,2) DEFAULT 0, sgst_amount DECIMAL(14,2) DEFAULT 0,
 igst_amount DECIMAL(14,2) DEFAULT 0, total_amount DECIMAL(14,2) DEFAULT 0,
 FOREIGN KEY (purchase_id) REFERENCES PURCHASE(purchase_id),
 FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id)
) ENGINE=InnoDB;

CREATE TABLE PAYMENT (
 payment_id BIGINT AUTO_INCREMENT PRIMARY KEY, payment_number VARCHAR(80) NOT NULL UNIQUE,
 payment_date DATETIME, payment_type ENUM('receipt','payment') NOT NULL,
 party_id BIGINT NOT NULL, party_type ENUM('STATIONERY_CUSTOMER','STATIONERY_SUPPLIER') NOT NULL,
 party_name_snapshot VARCHAR(150) NOT NULL, amount DECIMAL(14,2) NOT NULL,
 payment_mode VARCHAR(20) NOT NULL, reference_number VARCHAR(100), bank_name VARCHAR(120),
 notes TEXT, status VARCHAR(20) DEFAULT 'completed', created_by BIGINT,
 created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE PAYMENT_ALLOCATION (
 allocation_id BIGINT AUTO_INCREMENT PRIMARY KEY, payment_id BIGINT NOT NULL,
 invoice_id BIGINT NOT NULL, invoice_type ENUM('SalesInvoice','Purchase') NOT NULL,
 invoice_number VARCHAR(80), allocated_amount DECIMAL(14,2) DEFAULT 0,
 FOREIGN KEY (payment_id) REFERENCES PAYMENT(payment_id)
) ENGINE=InnoDB;

CREATE TABLE EXPENSE (
 expense_id BIGINT AUTO_INCREMENT PRIMARY KEY, expense_date DATETIME NOT NULL,
 category VARCHAR(40) NOT NULL, description VARCHAR(255), amount DECIMAL(14,2) NOT NULL,
 payment_mode ENUM('cash','bank','upi') NOT NULL, reference_number VARCHAR(100),
 notes TEXT, created_by BIGINT, created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE STOCK_MOVEMENT (
 movement_id BIGINT AUTO_INCREMENT PRIMARY KEY, product_id BIGINT NOT NULL,
 movement_type VARCHAR(30) NOT NULL, reference_type VARCHAR(30), reference_id VARCHAR(80),
 quantity_in DECIMAL(14,3) DEFAULT 0, quantity_out DECIMAL(14,3) DEFAULT 0,
 balance_qty DECIMAL(14,3) NOT NULL, rate DECIMAL(14,2) DEFAULT 0,
 total_value DECIMAL(14,2) DEFAULT 0, notes TEXT, created_by BIGINT,
 created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id),
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE CREDIT_NOTE (
 credit_note_id BIGINT AUTO_INCREMENT PRIMARY KEY, credit_note_number VARCHAR(80) NOT NULL UNIQUE,
 credit_note_date DATETIME, customer_id BIGINT NOT NULL, original_invoice_id BIGINT,
 grand_total DECIMAL(14,2) DEFAULT 0, reason TEXT, status VARCHAR(20) DEFAULT 'confirmed',
 created_by BIGINT, created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (customer_id) REFERENCES CUSTOMER(customer_id),
 FOREIGN KEY (original_invoice_id) REFERENCES SALES_INVOICE(sales_invoice_id),
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE CREDIT_NOTE_ITEM (
 credit_note_item_id BIGINT AUTO_INCREMENT PRIMARY KEY, credit_note_id BIGINT NOT NULL,
 product_id BIGINT, product_name_snapshot VARCHAR(160) NOT NULL, hsn_code VARCHAR(30),
 quantity DECIMAL(14,3) NOT NULL, unit VARCHAR(20) DEFAULT 'pcs', rate DECIMAL(14,2) NOT NULL,
 discount_percent DECIMAL(5,2) DEFAULT 0, discount_amount DECIMAL(14,2) DEFAULT 0,
 taxable_amount DECIMAL(14,2) DEFAULT 0, gst_percent DECIMAL(5,2) DEFAULT 18,
 cgst_amount DECIMAL(14,2) DEFAULT 0, sgst_amount DECIMAL(14,2) DEFAULT 0,
 igst_amount DECIMAL(14,2) DEFAULT 0, total_amount DECIMAL(14,2) DEFAULT 0,
 FOREIGN KEY (credit_note_id) REFERENCES CREDIT_NOTE(credit_note_id),
 FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id)
) ENGINE=InnoDB;

CREATE TABLE DEBIT_NOTE (
 debit_note_id BIGINT AUTO_INCREMENT PRIMARY KEY, debit_note_number VARCHAR(80) NOT NULL UNIQUE,
 debit_note_date DATETIME, supplier_id BIGINT NOT NULL, original_purchase_id BIGINT,
 grand_total DECIMAL(14,2) DEFAULT 0, reason TEXT, status VARCHAR(20) DEFAULT 'confirmed',
 created_by BIGINT, created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (supplier_id) REFERENCES SUPPLIER(supplier_id),
 FOREIGN KEY (original_purchase_id) REFERENCES PURCHASE(purchase_id),
 FOREIGN KEY (created_by) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE DEBIT_NOTE_ITEM (
 debit_note_item_id BIGINT AUTO_INCREMENT PRIMARY KEY, debit_note_id BIGINT NOT NULL,
 product_id BIGINT, product_name_snapshot VARCHAR(160) NOT NULL, hsn_code VARCHAR(30),
 quantity DECIMAL(14,3) NOT NULL, unit VARCHAR(20) DEFAULT 'pcs', rate DECIMAL(14,2) NOT NULL,
 discount_percent DECIMAL(5,2) DEFAULT 0, discount_amount DECIMAL(14,2) DEFAULT 0,
 taxable_amount DECIMAL(14,2) DEFAULT 0, gst_percent DECIMAL(5,2) DEFAULT 18,
 cgst_amount DECIMAL(14,2) DEFAULT 0, sgst_amount DECIMAL(14,2) DEFAULT 0,
 igst_amount DECIMAL(14,2) DEFAULT 0, total_amount DECIMAL(14,2) DEFAULT 0,
 FOREIGN KEY (debit_note_id) REFERENCES DEBIT_NOTE(debit_note_id),
 FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id)
) ENGINE=InnoDB;

CREATE TABLE AUDIT_LOG (
 audit_log_id BIGINT AUTO_INCREMENT PRIMARY KEY, user_id BIGINT, user_name_snapshot VARCHAR(120),
 action VARCHAR(20) NOT NULL, module VARCHAR(80) NOT NULL, record_id VARCHAR(80),
 old_data JSON, new_data JSON, ip_address VARCHAR(60), user_agent TEXT,
 created_at DATETIME, updated_at DATETIME,
 FOREIGN KEY (user_id) REFERENCES `USER`(user_id)
) ENGINE=InnoDB;

CREATE TABLE BUSINESS_SETTINGS (
 settings_id BIGINT AUTO_INCREMENT PRIMARY KEY, business_name VARCHAR(150),
 address VARCHAR(255), city VARCHAR(100), state VARCHAR(100), pincode VARCHAR(15),
 phone VARCHAR(30), email VARCHAR(180), gstin VARCHAR(30), pan VARCHAR(20),
 bank_name VARCHAR(120), bank_account VARCHAR(80), bank_ifsc VARCHAR(20), bank_branch VARCHAR(120),
 invoice_prefix VARCHAR(20), invoice_counter BIGINT, purchase_prefix VARCHAR(20),
 purchase_counter BIGINT, gst_type VARCHAR(20), currency_symbol VARCHAR(10),
 financial_year_start VARCHAR(20), created_at DATETIME, updated_at DATETIME
) ENGINE=InnoDB;




-- ADVANCED SQL OBJECTS (PHASE 4)
DELIMITER //

DROP PROCEDURE IF EXISTS sp_cursor_customer_outstanding_report//
CREATE PROCEDURE sp_cursor_customer_outstanding_report()
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_id BIGINT;
 DECLARE v_name VARCHAR(150);
 DECLARE v_balance DECIMAL(14,2);
 DECLARE cur_customers CURSOR FOR
  SELECT customer_id, name, current_balance FROM CUSTOMER
  WHERE current_balance > 0 ORDER BY customer_id;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN RESIGNAL; END;
 DROP TEMPORARY TABLE IF EXISTS tmp_customer_outstanding;
 CREATE TEMPORARY TABLE tmp_customer_outstanding(
  customer_id BIGINT, customer_name VARCHAR(150), outstanding_amount DECIMAL(14,2)
 );
 OPEN cur_customers;
 customer_loop: LOOP
  FETCH cur_customers INTO v_id, v_name, v_balance;
  IF v_done = 1 THEN LEAVE customer_loop; END IF;
  INSERT INTO tmp_customer_outstanding VALUES(v_id, v_name, v_balance);
 END LOOP;
 CLOSE cur_customers;
 SELECT * FROM tmp_customer_outstanding ORDER BY outstanding_amount DESC;
 DROP TEMPORARY TABLE IF EXISTS tmp_customer_outstanding;
END//

DROP PROCEDURE IF EXISTS sp_cursor_low_stock_report//
CREATE PROCEDURE sp_cursor_low_stock_report()
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_id BIGINT;
 DECLARE v_code VARCHAR(80);
 DECLARE v_name VARCHAR(160);
 DECLARE v_qty DECIMAL(14,3);
 DECLARE v_min DECIMAL(14,3);
 DECLARE cur_products CURSOR FOR
  SELECT product_id, item_code, name, available_qty, min_stock_level
  FROM PRODUCT WHERE is_active = TRUE AND available_qty <= min_stock_level
  ORDER BY product_id;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN RESIGNAL; END;
 DROP TEMPORARY TABLE IF EXISTS tmp_low_stock;
 CREATE TEMPORARY TABLE tmp_low_stock(
  product_id BIGINT, item_code VARCHAR(80), product_name VARCHAR(160),
  available_qty DECIMAL(14,3), min_stock_level DECIMAL(14,3)
 );
 OPEN cur_products;
 product_loop: LOOP
  FETCH cur_products INTO v_id, v_code, v_name, v_qty, v_min;
  IF v_done = 1 THEN LEAVE product_loop; END IF;
  INSERT INTO tmp_low_stock VALUES(v_id, v_code, v_name, v_qty, v_min);
 END LOOP;
 CLOSE cur_products;
 SELECT * FROM tmp_low_stock ORDER BY available_qty ASC;
 DROP TEMPORARY TABLE IF EXISTS tmp_low_stock;
END//

DROP PROCEDURE IF EXISTS sp_record_business_expense//
CREATE PROCEDURE sp_record_business_expense(
 IN p_expense_date DATETIME, IN p_category VARCHAR(40),
 IN p_description VARCHAR(255), IN p_amount DECIMAL(14,2),
 IN p_payment_mode VARCHAR(20), IN p_reference_number VARCHAR(100),
 IN p_created_by BIGINT, OUT p_message VARCHAR(255)
)
BEGIN
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
  SET p_message = 'Expense could not be recorded due to a database error.';
 SET p_message = 'Expense not recorded.';
 IF p_expense_date IS NULL OR p_category IS NULL OR p_category = ''
  OR p_amount IS NULL OR p_payment_mode IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Required expense input is missing.';
 END IF;
 IF p_amount <= 0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Expense amount must be positive.';
 END IF;
 IF p_payment_mode NOT IN ('cash','bank','upi') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid expense payment mode.';
 END IF;
 INSERT INTO EXPENSE(expense_date,category,description,amount,payment_mode,reference_number,created_by)
 VALUES(p_expense_date,p_category,p_description,p_amount,p_payment_mode,p_reference_number,p_created_by);
 SET p_message = 'Expense recorded successfully.';
END//

DROP PROCEDURE IF EXISTS sp_update_sales_invoice_payment//
CREATE PROCEDURE sp_update_sales_invoice_payment(
 IN p_sales_invoice_id BIGINT, IN p_paid_amount DECIMAL(14,2), OUT p_message VARCHAR(255)
)
BEGIN
 DECLARE v_final DECIMAL(14,2) DEFAULT 0;
 DECLARE v_exists INT DEFAULT 0;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
  SET p_message = 'Invoice payment could not be updated due to a database error.';
 SET p_message = 'Invoice payment not updated.';
 IF p_sales_invoice_id IS NULL OR p_paid_amount IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invoice ID and paid amount are required.';
 END IF;
 IF p_paid_amount < 0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Paid amount cannot be negative.';
 END IF;
 SELECT COUNT(*) INTO v_exists FROM SALES_INVOICE WHERE sales_invoice_id = p_sales_invoice_id;
 IF v_exists = 0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sales invoice does not exist.';
 END IF;
 SELECT final_amount INTO v_final FROM SALES_INVOICE WHERE sales_invoice_id = p_sales_invoice_id;
 IF p_paid_amount > v_final THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Paid amount cannot exceed invoice final amount.';
 END IF;
 UPDATE SALES_INVOICE SET paid_amount=p_paid_amount,
  balance_amount=final_amount-p_paid_amount,
  payment_status=CASE WHEN p_paid_amount=0 THEN 'unpaid'
   WHEN p_paid_amount<final_amount THEN 'partial' ELSE 'paid' END
 WHERE sales_invoice_id=p_sales_invoice_id;
 SET p_message = 'Invoice payment updated successfully.';
END//

DROP FUNCTION IF EXISTS fn_sales_line_taxable_amount//
CREATE FUNCTION fn_sales_line_taxable_amount(
 p_quantity DECIMAL(14,3), p_rate DECIMAL(14,2), p_discount_percent DECIMAL(5,2)
) RETURNS DECIMAL(14,2) DETERMINISTIC NO SQL
BEGIN
 IF p_quantity IS NULL OR p_rate IS NULL OR p_discount_percent IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity, rate and discount are required.';
 END IF;
 IF p_quantity <= 0 OR p_rate < 0 OR p_discount_percent < 0 OR p_discount_percent > 100 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid quantity, rate or discount.';
 END IF;
 RETURN ROUND((p_quantity*p_rate)-(p_quantity*p_rate*p_discount_percent/100),2);
END//

DROP FUNCTION IF EXISTS fn_product_net_stock_movement//
CREATE FUNCTION fn_product_net_stock_movement(p_product_id BIGINT)
RETURNS DECIMAL(14,3) NOT DETERMINISTIC READS SQL DATA
BEGIN
 DECLARE v_in DECIMAL(14,3) DEFAULT 0;
 DECLARE v_out DECIMAL(14,3) DEFAULT 0;
 IF p_product_id IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product ID is required.';
 END IF;
 SELECT COALESCE(SUM(quantity_in),0), COALESCE(SUM(quantity_out),0)
 INTO v_in,v_out FROM STOCK_MOVEMENT WHERE product_id=p_product_id;
 RETURN v_in-v_out;
END//

DROP TRIGGER IF EXISTS trg_validate_expense_before_insert//
CREATE TRIGGER trg_validate_expense_before_insert
BEFORE INSERT ON EXPENSE FOR EACH ROW
BEGIN
 IF NEW.amount IS NULL OR NEW.amount <= 0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Expense amount must be positive.';
 END IF;
 IF NEW.category IS NULL OR NEW.category = '' THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Expense category is required.';
 END IF;
 IF NEW.payment_mode IS NULL OR NEW.payment_mode NOT IN ('cash','bank','upi') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid expense payment mode.';
 END IF;
END//

DROP TRIGGER IF EXISTS trg_validate_sales_item_before_insert//
CREATE TRIGGER trg_validate_sales_item_before_insert
BEFORE INSERT ON SALES_INVOICE_ITEM FOR EACH ROW
BEGIN
 IF NEW.quantity IS NULL OR NEW.quantity <= 0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sales item quantity must be positive.';
 END IF;
 IF NEW.rate IS NULL OR NEW.rate < 0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sales item rate cannot be negative.';
 END IF;
 IF NEW.discount_percent IS NULL OR NEW.discount_percent < 0 OR NEW.discount_percent > 100 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Discount percent must be between 0 and 100.';
 END IF;
 SET NEW.discount_amount = ROUND(NEW.quantity*NEW.rate*NEW.discount_percent/100,2);
 SET NEW.taxable_amount = ROUND(NEW.quantity*NEW.rate-NEW.discount_amount,2);
 SET NEW.total_amount = NEW.taxable_amount + COALESCE(NEW.cgst_amount,0)
  + COALESCE(NEW.sgst_amount,0) + COALESCE(NEW.igst_amount,0);
END//
DELIMITER ;

-- Quick checks
SHOW TABLES;
SELECT fn_sales_line_taxable_amount(10,25.00,5.00) AS Taxable_Amount;


-- FINAL VERIFICATION
USE JAGINKA_COMPLETE_DB;
SHOW TABLES;

-- Bridge columns that connect the phase designs:
-- USER.legacy_employee_id -> Employee.Employee_ID
-- CUSTOMER.legacy_customer_id -> STATIONERY_CUSTOMER.STATIONERY_CUSTOMER_ID
-- SUPPLIER.legacy_supplier_id -> STATIONERY_SUPPLIER.STATIONERY_SUPPLIER_ID
-- PRODUCT.legacy_item_id -> Stationery_Item.Item_ID
-- SALES_INVOICE.legacy_sale_id -> STATIONERY_SALE.Sale_ID
-- PURCHASE.legacy_stationery_purchase_id -> STATIONERY_PURCHASE.Purchase_ID
--
-- Example: inspect the stationery-to-ERP product link after adding matching records:
-- SELECT p.product_id, p.name, si.Item_ID, si.Item_Name
-- FROM PRODUCT p LEFT JOIN Stationery_Item si ON si.Item_ID = p.legacy_item_id;
