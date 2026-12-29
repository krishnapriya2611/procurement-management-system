-- ========================================================
-- PROCUREMENT AND PURCHASE ORDER MANAGEMENT SYSTEM
-- MySQL Schema and Sample Data Script (20 Records / Division)
-- ========================================================

-- Create database only if it does not already exist.
-- This will NOT delete existing database records.

CREATE DATABASE IF NOT EXISTS procurement_db;
USE procurement_db;

-- ========================================================
-- 1. SUPPLIERS
-- ========================================================

CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    supplier_code VARCHAR(50) NOT NULL UNIQUE,
    company_name VARCHAR(150) NOT NULL,
    contact_person VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(30),
    address VARCHAR(255),
    city VARCHAR(100),
    status VARCHAR(20) NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- ========================================================
-- 2. PRODUCTS
-- ========================================================

CREATE TABLE IF NOT EXISTS products (
    product_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(50) NOT NULL UNIQUE,
    product_name VARCHAR(150) NOT NULL,
    description TEXT,
    unit VARCHAR(30),
    standard_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- ========================================================
-- 3. PURCHASE REQUISITIONS
-- ========================================================

CREATE TABLE IF NOT EXISTS purchase_requisitions (
    requisition_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    request_number VARCHAR(50) NOT NULL UNIQUE,
    request_date DATE NOT NULL,
    department VARCHAR(100) NOT NULL,
    requested_by VARCHAR(100) NOT NULL,
    required_date DATE NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Open',
    remarks TEXT
) ENGINE=InnoDB;

-- ========================================================
-- 4. REQUISITION ITEMS
-- Stored through @ElementCollection
-- ========================================================

CREATE TABLE IF NOT EXISTS requisition_items (
    requisition_id BIGINT NOT NULL,
    product_id BIGINT,
    product_sku VARCHAR(50),
    product_name VARCHAR(150) NOT NULL,
    quantity INT NOT NULL,
    estimated_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT fk_items_requisition
        FOREIGN KEY (requisition_id)
        REFERENCES purchase_requisitions(requisition_id)
) ENGINE=InnoDB;

-- ========================================================
-- 5. QUOTATIONS
-- ========================================================

CREATE TABLE IF NOT EXISTS quotations (
    quotation_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    quotation_number VARCHAR(50) NOT NULL UNIQUE,
    supplier_id BIGINT NOT NULL,
    requisition_id BIGINT NOT NULL,
    quotation_date DATE NOT NULL,
    validity_date DATE NOT NULL,
    quoted_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    delivery_days INT NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Pending Review',

    CONSTRAINT fk_quotation_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id),

    CONSTRAINT fk_quotation_requisition
        FOREIGN KEY (requisition_id)
        REFERENCES purchase_requisitions(requisition_id)
) ENGINE=InnoDB;

-- ========================================================
-- 6. PURCHASE ORDERS
-- ========================================================

CREATE TABLE IF NOT EXISTS purchase_orders (
    purchase_order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    po_number VARCHAR(50) NOT NULL UNIQUE,
    supplier_id BIGINT NOT NULL,
    requisition_id BIGINT NOT NULL,
    order_date DATE NOT NULL,
    expected_delivery_date DATE NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    status VARCHAR(30) NOT NULL DEFAULT 'Open',

    CONSTRAINT fk_po_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id),

    CONSTRAINT fk_po_requisition
        FOREIGN KEY (requisition_id)
        REFERENCES purchase_requisitions(requisition_id)
) ENGINE=InnoDB;

-- ========================================================
-- SAMPLE INITIAL DATA (20 RECORDS PER DIVISION)
-- INSERT IGNORE avoids duplicate-key errors when rerun.
-- ========================================================

INSERT IGNORE INTO suppliers
(supplier_id, supplier_code, company_name, contact_person,
 email, phone, address, city, status)
VALUES
(1, 'SUP-1001', 'Tata Steel Downstream Products Ltd', 'Sunil Deshmukh', 'contact@tatasteel.com', '+91-22-66658282', 'Bombay House, Homi Mody Street', 'Mumbai', 'Active'),
(2, 'SUP-1002', 'Larsen & Toubro Electrical & Automation', 'Pooja Iyer', 'info@ltts.com', '+91-22-67525656', 'L&T House, Ballard Estate', 'Mumbai', 'Active'),
(3, 'SUP-1003', 'Bosch Rexroth Hydraulics India', 'Karan Verma', 'orders@boschrexroth.co.in', '+91-80-67571000', 'Plot 96, Peenya Industrial Area', 'Bengaluru', 'Active'),
(4, 'SUP-1004', 'SKF India Bearings & Seals', 'Ramesh Nambiar', 'sales@skfindia.com', '+91-20-66112500', 'Chinchwad Industrial Zone', 'Pune', 'Active'),
(5, 'SUP-1005', 'Bharat Heavy Electricals Ltd', 'Rajan Pillai', 'rajan@bhel.in', '+91-11-66337000', 'BHEL House, Siri Fort', 'New Delhi', 'Active'),
(6, 'SUP-1006', 'Siemens Industrial Automation India', 'Ananya Kulkarni', 'sales@siemens-ind.in', '+91-22-39677000', 'Kalwa Works, Thane-Belapur Rd', 'Thane', 'Active'),
(7, 'SUP-1007', 'ABB Power & Robotics Solutions', 'Vikram Malhotra', 'orders@abb-india.com', '+91-80-22949150', 'Plot 5 & 6, Peenya Phase II', 'Bengaluru', 'Active'),
(8, 'SUP-1008', 'Schneider Electric India Pvt Ltd', 'Meera Krishnan', 'support@schneider-ind.com', '+91-124-3894000', 'DLF Cyber City, Phase III', 'Gurugram', 'Active'),
(9, 'SUP-1009', 'Bharat Forge Precision Components', 'Siddharth Patil', 'rfq@bharatforge.com', '+91-20-67042500', 'Mundhwa Industrial Estate', 'Pune', 'Active'),
(10, 'SUP-1010', 'Kirloskar Pneumatic Systems Ltd', 'Nikhil Joshi', 'sales@kirloskarpneumatic.com', '+91-20-26727000', 'Hadapsar Industrial Estate', 'Pune', 'Active'),
(11, 'SUP-1011', 'Thermax Process Heating & Boilers', 'Kavita Rao', 'enquiries@thermaxglobal.com', '+91-20-66051200', 'D-13, MIDC Chinchwad', 'Pune', 'Active'),
(12, 'SUP-1012', 'Crompton Greaves Industrial Motors', 'Arjun Menon', 'motors@cgglobal.com', '+91-22-24237777', 'CG House, Worli', 'Mumbai', 'Active'),
(13, 'SUP-1013', 'Festo Pneumatic Automation India', 'Divya Shetty', 'orders@festo-india.com', '+91-80-22894100', 'Bommasandra Industrial Area', 'Bengaluru', 'Active'),
(14, 'SUP-1014', 'Parker Hannifin Fluid Connectors', 'Rajesh Khanna', 'sales@parker-india.com', '+91-22-65137081', 'EL-26, TTC MIDC Mahape', 'Navi Mumbai', 'Active'),
(15, 'SUP-1015', 'Timken Tapered Roller Bearings', 'Suresh Babu', 'contact@timken-india.com', '+91-80-41362000', 'Electronic City Phase I', 'Bengaluru', 'Active'),
(16, 'SUP-1016', 'JSW Steel Coated Products Ltd', 'Neha Agarwal', 'procurement@jsw.in', '+91-22-42861000', 'JSW Centre, Bandra Kurla Complex', 'Mumbai', 'Active'),
(17, 'SUP-1017', 'Hindalco Extrusions & Alloys', 'Manoj Tiwari', 'alloys@hindalco.com', '+91-22-66917000', 'Ahura Centre, Andheri East', 'Mumbai', 'Active'),
(18, 'SUP-1018', 'Cummins Industrial Powertrain', 'Priya Nair', 'parts@cummins-india.com', '+91-20-67067000', 'Balewadi High Street', 'Pune', 'Inactive'),
(19, 'SUP-1019', 'Honeywell Process Instrumentation', 'Gaurav Bansal', 'sensors@honeywell-ind.com', '+91-124-4975000', 'Udyog Vihar Phase V', 'Gurugram', 'Active'),
(20, 'SUP-1020', 'Emerson Valve & Actuator Controls', 'Shalini Kapoor', 'valves@emerson-ind.com', '+91-44-66214000', 'Mahindra World City', 'Chennai', 'Inactive');

INSERT IGNORE INTO products
(product_id, sku, product_name, description, unit, standard_price, active)
VALUES
(1, 'PRD-RAW-001', 'Structural Steel Angles 50x50x5mm', 'High tensile structural grade mild steel angle', 'TON', 54500.00, TRUE),
(2, 'PRD-HYD-002', 'Proportional Flow Control Valve 24V', 'Electro-hydraulic proportional directional valve', 'PCS', 18250.00, TRUE),
(3, 'PRD-ELC-003', 'PLC Digital Output Module 16-Channel', '24V DC transistor output module for industrial PLC', 'PCS', 9400.00, TRUE),
(4, 'PRD-MEC-004', 'Deep Groove Ball Bearing 6208-2RS', 'Double sealed chrome steel precision bearing', 'PCS', 680.00, TRUE),
(5, 'PRD-MEC-005', 'Nitrile Rubber O-Ring Kit (Metric)', 'Standard hardness 70 Shore A assortment kit', 'SET', 1250.00, TRUE),
(6, 'PRD-ELC-006', 'VFD AC Motor Drive 7.5 kW 415V', 'Three-phase variable frequency inverter drive', 'PCS', 26800.00, TRUE),
(7, 'PRD-HYD-007', 'High-Pressure Hydraulic Hose 3/4 in', 'SAE 100R2AT double wire braided hose assembly', 'MTR', 890.00, TRUE),
(8, 'PRD-MEC-008', 'Helical Inline Gearbox 15:1 Ratio', 'Cast iron housing industrial speed reducer', 'PCS', 34200.00, TRUE),
(9, 'PRD-ELC-009', 'Inductive Proximity Sensor M18 PNP', 'Flush mount 8mm sensing distance 24V DC', 'PCS', 1450.00, TRUE),
(10, 'PRD-RAW-010', 'Cold Rolled Steel Sheet 2mm CRCA', 'IS 513 grade cold rolled annealed steel sheet', 'TON', 62400.00, TRUE),
(11, 'PRD-RAW-011', 'Aluminum 6061-T6 Extruded Bar 40mm', 'Precision machined structural alloy round bar', 'KG', 420.00, TRUE),
(12, 'PRD-PNE-012', 'Double Acting Pneumatic Cylinder 63x150', 'ISO 15552 magnetic piston air cylinder', 'PCS', 4850.00, TRUE),
(13, 'PRD-PNE-013', 'FRL Air Preparation Unit 1/2 BSP', 'Filter regulator lubricator with pressure gauge', 'SET', 3600.00, TRUE),
(14, 'PRD-ELC-014', 'Industrial Ethernet Managed Switch 8P', 'DIN rail 8-port 10/100/1000Base-T switch', 'PCS', 15900.00, TRUE),
(15, 'PRD-MEC-015', 'Tapered Roller Bearing 30208', 'Heavy radial and axial load industrial bearing', 'PCS', 1120.00, TRUE),
(16, 'PRD-HYD-016', 'Hydraulic Gear Pump 22 cc/rev', 'High efficiency aluminum body fixed displacement pump', 'PCS', 14750.00, TRUE),
(17, 'PRD-INS-017', 'Digital Pressure Transmitter 0-250 Bar', '4-20mA two-wire stainless steel transducer', 'PCS', 7300.00, TRUE),
(18, 'PRD-ELC-018', '3-Phase Induction Motor 10 HP IE3', 'Foot mounted TEFC squirrel cage electric motor', 'PCS', 31500.00, TRUE),
(19, 'PRD-SAF-019', 'Safety Light Curtain 600mm Type 4', '24V DC optical machine guarding curtain pair', 'SET', 28400.00, TRUE),
(20, 'PRD-MEC-020', 'Legacy Cast Iron Coupling 120mm', 'Discontinued rigid flange shaft coupling', 'PCS', 2100.00, FALSE);

INSERT IGNORE INTO purchase_requisitions
(requisition_id, request_number, request_date, department,
 requested_by, required_date, status, remarks)
VALUES
(1, 'REQ-2026-001', '2026-11-02', 'Production & Press Shop', 'Amitabh Roy', '2026-11-16', 'Open', 'Scheduled procurement batch #1 for Production & Press Shop'),
(2, 'REQ-2026-002', '2026-11-03', 'Electrical & Automation', 'Deepak Joshi', '2026-11-17', 'Open', 'Scheduled procurement batch #2 for Electrical & Automation'),
(3, 'REQ-2026-003', '2026-11-04', 'Mechanical Maintenance', 'Suresh Nair', '2026-11-18', 'Open', 'Scheduled procurement batch #3 for Mechanical Maintenance'),
(4, 'REQ-2026-004', '2026-11-05', 'Hydraulics & Utilities', 'Anjali Sharma', '2026-11-19', 'Open', 'Scheduled procurement batch #4 for Hydraulics & Utilities'),
(5, 'REQ-2026-005', '2026-11-06', 'Quality & Safety', 'Rohan Kulkarni', '2026-11-20', 'Open', 'Scheduled procurement batch #5 for Quality & Safety'),
(6, 'REQ-2026-006', '2026-11-07', 'Production & Press Shop', 'Amitabh Roy', '2026-11-21', 'Open', 'Scheduled procurement batch #6 for Production & Press Shop'),
(7, 'REQ-2026-007', '2026-11-08', 'Electrical & Automation', 'Deepak Joshi', '2026-11-22', 'Open', 'Scheduled procurement batch #7 for Electrical & Automation'),
(8, 'REQ-2026-008', '2026-11-09', 'Mechanical Maintenance', 'Suresh Nair', '2026-11-23', 'Open', 'Scheduled procurement batch #8 for Mechanical Maintenance'),
(9, 'REQ-2026-009', '2026-11-10', 'Hydraulics & Utilities', 'Anjali Sharma', '2026-11-24', 'Open', 'Scheduled procurement batch #9 for Hydraulics & Utilities'),
(10, 'REQ-2026-010', '2026-11-11', 'Quality & Safety', 'Rohan Kulkarni', '2026-11-25', 'Open', 'Scheduled procurement batch #10 for Quality & Safety'),
(11, 'REQ-2026-011', '2026-11-12', 'Production & Press Shop', 'Amitabh Roy', '2026-11-26', 'Open', 'Scheduled procurement batch #11 for Production & Press Shop'),
(12, 'REQ-2026-012', '2026-11-13', 'Electrical & Automation', 'Deepak Joshi', '2026-11-27', 'Open', 'Scheduled procurement batch #12 for Electrical & Automation'),
(13, 'REQ-2026-013', '2026-11-14', 'Mechanical Maintenance', 'Suresh Nair', '2026-11-28', 'Approved', 'Scheduled procurement batch #13 for Mechanical Maintenance'),
(14, 'REQ-2026-014', '2026-11-15', 'Hydraulics & Utilities', 'Anjali Sharma', '2026-11-29', 'Approved', 'Scheduled procurement batch #14 for Hydraulics & Utilities'),
(15, 'REQ-2026-015', '2026-11-16', 'Quality & Safety', 'Rohan Kulkarni', '2026-11-30', 'Approved', 'Scheduled procurement batch #15 for Quality & Safety'),
(16, 'REQ-2026-016', '2026-11-17', 'Production & Press Shop', 'Amitabh Roy', '2026-12-01', 'Approved', 'Scheduled procurement batch #16 for Production & Press Shop'),
(17, 'REQ-2026-017', '2026-11-18', 'Electrical & Automation', 'Deepak Joshi', '2026-12-02', 'Approved', 'Scheduled procurement batch #17 for Electrical & Automation'),
(18, 'REQ-2026-018', '2026-11-19', 'Mechanical Maintenance', 'Suresh Nair', '2026-12-03', 'Closed', 'Scheduled procurement batch #18 for Mechanical Maintenance'),
(19, 'REQ-2026-019', '2026-11-20', 'Hydraulics & Utilities', 'Anjali Sharma', '2026-12-04', 'Closed', 'Scheduled procurement batch #19 for Hydraulics & Utilities'),
(20, 'REQ-2026-020', '2026-11-21', 'Quality & Safety', 'Rohan Kulkarni', '2026-12-05', 'Closed', 'Scheduled procurement batch #20 for Quality & Safety');

INSERT IGNORE INTO requisition_items
(requisition_id, product_id, product_sku, product_name,
 quantity, estimated_price)
VALUES
(1, 1, 'PRD-RAW-001', 'Structural Steel Angles 50x50x5mm', 3, 54500.00),
(2, 2, 'PRD-HYD-002', 'Proportional Flow Control Valve 24V', 4, 18250.00),
(3, 3, 'PRD-ELC-003', 'PLC Digital Output Module 16-Channel', 5, 9400.00),
(4, 4, 'PRD-MEC-004', 'Deep Groove Ball Bearing 6208-2RS', 6, 680.00),
(5, 5, 'PRD-MEC-005', 'Nitrile Rubber O-Ring Kit (Metric)', 2, 1250.00),
(6, 6, 'PRD-ELC-006', 'VFD AC Motor Drive 7.5 kW 415V', 3, 26800.00),
(7, 7, 'PRD-HYD-007', 'High-Pressure Hydraulic Hose 3/4 in', 4, 890.00),
(8, 8, 'PRD-MEC-008', 'Helical Inline Gearbox 15:1 Ratio', 5, 34200.00),
(9, 9, 'PRD-ELC-009', 'Inductive Proximity Sensor M18 PNP', 6, 1450.00),
(10, 10, 'PRD-RAW-010', 'Cold Rolled Steel Sheet 2mm CRCA', 2, 62400.00),
(11, 11, 'PRD-RAW-011', 'Aluminum 6061-T6 Extruded Bar 40mm', 3, 420.00),
(12, 12, 'PRD-PNE-012', 'Double Acting Pneumatic Cylinder 63x150', 4, 4850.00),
(13, 13, 'PRD-PNE-013', 'FRL Air Preparation Unit 1/2 BSP', 5, 3600.00),
(14, 14, 'PRD-ELC-014', 'Industrial Ethernet Managed Switch 8P', 6, 15900.00),
(15, 15, 'PRD-MEC-015', 'Tapered Roller Bearing 30208', 2, 1120.00),
(16, 16, 'PRD-HYD-016', 'Hydraulic Gear Pump 22 cc/rev', 3, 14750.00),
(17, 17, 'PRD-INS-017', 'Digital Pressure Transmitter 0-250 Bar', 4, 7300.00),
(18, 18, 'PRD-ELC-018', '3-Phase Induction Motor 10 HP IE3', 5, 31500.00),
(19, 19, 'PRD-SAF-019', 'Safety Light Curtain 600mm Type 4', 6, 28400.00),
(20, 20, 'PRD-MEC-020', 'Legacy Cast Iron Coupling 120mm', 2, 2100.00);

INSERT IGNORE INTO quotations
(quotation_id, quotation_number, supplier_id, requisition_id,
 quotation_date, validity_date, quoted_amount, delivery_days, status)
VALUES
(1, 'QT-2026-001', 1, 1, '2026-11-04', '2026-11-29', 29250.00, 6, 'Pending Review'),
(2, 'QT-2026-002', 2, 2, '2026-11-05', '2026-11-30', 33500.00, 7, 'Approved'),
(3, 'QT-2026-003', 3, 3, '2026-11-06', '2026-12-01', 37750.00, 8, 'Rejected'),
(4, 'QT-2026-004', 4, 4, '2026-11-07', '2026-12-02', 42000.00, 9, 'Pending Review'),
(5, 'QT-2026-005', 5, 5, '2026-11-08', '2026-12-03', 46250.00, 10, 'Approved'),
(6, 'QT-2026-006', 6, 6, '2026-11-09', '2026-12-04', 50500.00, 11, 'Rejected'),
(7, 'QT-2026-007', 7, 7, '2026-11-10', '2026-12-05', 54750.00, 12, 'Pending Review'),
(8, 'QT-2026-008', 8, 8, '2026-11-11', '2026-12-06', 59000.00, 13, 'Approved'),
(9, 'QT-2026-009', 9, 9, '2026-11-12', '2026-12-07', 63250.00, 14, 'Rejected'),
(10, 'QT-2026-010', 10, 10, '2026-11-13', '2026-12-08', 67500.00, 5, 'Pending Review'),
(11, 'QT-2026-011', 11, 11, '2026-11-14', '2026-12-09', 71750.00, 6, 'Approved'),
(12, 'QT-2026-012', 12, 12, '2026-11-15', '2026-12-10', 76000.00, 7, 'Rejected'),
(13, 'QT-2026-013', 13, 13, '2026-11-16', '2026-12-11', 80250.00, 8, 'Pending Review'),
(14, 'QT-2026-014', 14, 14, '2026-11-17', '2026-12-12', 84500.00, 9, 'Approved'),
(15, 'QT-2026-015', 15, 15, '2026-11-18', '2026-12-13', 88750.00, 10, 'Rejected'),
(16, 'QT-2026-016', 16, 16, '2026-11-19', '2026-12-14', 93000.00, 11, 'Pending Review'),
(17, 'QT-2026-017', 17, 17, '2026-11-20', '2026-12-15', 97250.00, 12, 'Approved'),
(18, 'QT-2026-018', 18, 18, '2026-11-21', '2026-12-16', 101500.00, 13, 'Rejected'),
(19, 'QT-2026-019', 19, 19, '2026-11-22', '2026-12-17', 105750.00, 14, 'Pending Review'),
(20, 'QT-2026-020', 20, 20, '2026-11-23', '2026-12-18', 110000.00, 5, 'Approved');

INSERT IGNORE INTO purchase_orders
(purchase_order_id, po_number, supplier_id, requisition_id,
 order_date, expected_delivery_date, total_amount, status)
VALUES
(1, 'PO-2026-001', 1, 1, '2026-11-06', '2026-11-18', 28100.00, 'Open'),
(2, 'PO-2026-002', 2, 2, '2026-11-07', '2026-11-19', 32200.00, 'Delivered'),
(3, 'PO-2026-003', 3, 3, '2026-11-08', '2026-11-20', 36300.00, 'Approved'),
(4, 'PO-2026-004', 4, 4, '2026-11-09', '2026-11-21', 40400.00, 'In Transit'),
(5, 'PO-2026-005', 5, 5, '2026-11-10', '2026-11-22', 44500.00, 'Open'),
(6, 'PO-2026-006', 6, 6, '2026-11-11', '2026-11-23', 48600.00, 'Delivered'),
(7, 'PO-2026-007', 7, 7, '2026-11-12', '2026-11-24', 52700.00, 'Approved'),
(8, 'PO-2026-008', 8, 8, '2026-11-13', '2026-11-25', 56800.00, 'In Transit'),
(9, 'PO-2026-009', 9, 9, '2026-11-14', '2026-11-26', 60900.00, 'Open'),
(10, 'PO-2026-010', 10, 10, '2026-11-15', '2026-11-27', 65000.00, 'Delivered'),
(11, 'PO-2026-011', 11, 11, '2026-11-16', '2026-11-28', 69100.00, 'Approved'),
(12, 'PO-2026-012', 12, 12, '2026-11-17', '2026-11-29', 73200.00, 'In Transit'),
(13, 'PO-2026-013', 13, 13, '2026-11-18', '2026-11-30', 77300.00, 'Open'),
(14, 'PO-2026-014', 14, 14, '2026-11-19', '2026-12-01', 81400.00, 'Delivered'),
(15, 'PO-2026-015', 15, 15, '2026-11-20', '2026-12-02', 85500.00, 'Approved'),
(16, 'PO-2026-016', 16, 16, '2026-11-21', '2026-12-03', 89600.00, 'In Transit'),
(17, 'PO-2026-017', 17, 17, '2026-11-22', '2026-12-04', 93700.00, 'Open'),
(18, 'PO-2026-018', 18, 18, '2026-11-23', '2026-12-05', 97800.00, 'Delivered'),
(19, 'PO-2026-019', 19, 19, '2026-11-24', '2026-12-06', 101900.00, 'Approved'),
(20, 'PO-2026-020', 20, 20, '2026-11-25', '2026-12-07', 106000.00, 'In Transit');

-- ========================================================
-- VERIFICATION
-- ========================================================

SHOW TABLES;

SELECT COUNT(*) AS suppliers_count FROM suppliers;
SELECT COUNT(*) AS products_count FROM products;
SELECT COUNT(*) AS requisitions_count FROM purchase_requisitions;
SELECT COUNT(*) AS quotations_count FROM quotations;
SELECT COUNT(*) AS purchase_orders_count FROM purchase_orders;
