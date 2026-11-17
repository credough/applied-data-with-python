-- =====================================================================
-- FreshTrack : File 2 of 4 : SAMPLE DATA
-- Run AFTER 01_freshtrack_ddl.sql.  Dates are relative to today
-- (CURDATE()), so there are always batches that are near expiry/expired.
-- =====================================================================
USE freshtrack;

-- ---------------------------------------------------------------------
-- 1. Users (6)
-- ---------------------------------------------------------------------
INSERT INTO Users (username, password_hash, full_name, role_name) VALUES
('mreyes',    '2y10$demoHashForMariaReyes000000000000000000000000000000', 'Maria Reyes',    'inventory_clerk'),
('jsantos',   '2y10$demoHashForJoseSantos000000000000000000000000000000', 'Jose Santos',    'warehouse_manager'),
('lcruz',     '2y10$demoHashForLizaCruz0000000000000000000000000000000',  'Liza Cruz',      'compliance_auditor'),
('pos_lane1', '2y10$demoHashForPosLaneOne00000000000000000000000000000',  'POS Lane 1',     'pos_service'),
('pos_lane2', '2y10$demoHashForPosLaneTwo00000000000000000000000000000',  'POS Lane 2',     'pos_service'),
('rdelgado',  '2y10$demoHashForRamonDelgado000000000000000000000000000',  'Ramon Delgado',  'inventory_clerk');

-- ---------------------------------------------------------------------
-- 2. Categories (6)
-- ---------------------------------------------------------------------
INSERT INTO Categories (category_name) VALUES
('Dairy'), ('Meat'), ('Produce'), ('Bakery'), ('Beverages'), ('Frozen');

-- ---------------------------------------------------------------------
-- 3. Products (10)   category_id: 1 Dairy, 2 Meat, 3 Produce, 4 Bakery, 5 Beverages, 6 Frozen
-- ---------------------------------------------------------------------
INSERT INTO Products (category_id, sku, product_name, unit_of_measure, unit_price, min_threshold) VALUES
(1, 'DAI-001', 'Fresh Milk 1L',          'pc',   65.00,  50),
(1, 'DAI-002', 'Greek Yogurt Cup',       'pc',   30.00,  40),
(2, 'MEA-001', 'Chicken Breast Fillet',  'kg',  250.00,  30),
(3, 'PRO-001', 'Bananas Lakatan',        'kg',   90.00,  40),
(4, 'BAK-001', 'Sliced Bread Loaf',      'pc',   55.00,  30),
(1, 'DAI-003', 'Cheddar Cheese Block',   'pc',  140.00,  15),
(3, 'PRO-002', 'Romaine Lettuce',        'kg',  120.00,  20),
(1, 'DAI-004', 'Eggs Tray (30s)',        'pack',245.00,  25),
(5, 'BEV-001', 'Orange Juice 1L',        'pc',   95.00,  25),
(6, 'FRZ-001', 'Frozen Pork Cuts',       'kg',  280.00,  20);   -- no batches yet (shows in LEFT JOIN)

-- ---------------------------------------------------------------------
-- 4. Inventory_Batches (12)
-- ---------------------------------------------------------------------
INSERT INTO Inventory_Batches
(product_id, supplier_name, batch_number, manufacturing_date, expiration_date,
 initial_quantity, remaining_quantity, unit_cost, current_selling_price, batch_status) VALUES
(1, 'Dairy Best Co.',      'MLK-2611-A', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 4 DAY),  100,  40,  45.00, NULL,  'Near Expiry'),
(1, 'Dairy Best Co.',      'MLK-2611-B', DATE_SUB(CURDATE(), INTERVAL 3 DAY),  DATE_ADD(CURDATE(), INTERVAL 11 DAY), 120, 110,  46.00, NULL,  'Active'),
(2, 'Dairy Best Co.',      'YOG-2611-A', DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 2 DAY),   80,  30,  18.00, 24.00, 'Marked Down'),
(3, 'Golden Poultry Inc.', 'CHK-2612-A', DATE_SUB(CURDATE(), INTERVAL 4 DAY),  DATE_ADD(CURDATE(), INTERVAL 3 DAY),   60,  25, 180.00, NULL,  'Near Expiry'),
(3, 'Golden Poultry Inc.', 'CHK-2612-B', DATE_SUB(CURDATE(), INTERVAL 1 DAY),  DATE_ADD(CURDATE(), INTERVAL 6 DAY),   50,  50, 185.00, NULL,  'Active'),
(4, 'FreshFarm Produce',   'BAN-2611-A', DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_SUB(CURDATE(), INTERVAL 2 DAY),   70,  12,  55.00, NULL,  'Expired'),
(4, 'FreshFarm Produce',   'BAN-2612-A', DATE_SUB(CURDATE(), INTERVAL 2 DAY),  DATE_ADD(CURDATE(), INTERVAL 5 DAY),   90,  80,  56.00, NULL,  'Active'),
(5, 'Daily Loaf Bakery',   'BRD-2612-A', DATE_SUB(CURDATE(), INTERVAL 5 DAY),  DATE_ADD(CURDATE(), INTERVAL 1 DAY),  100,  20,  30.00, 41.25, 'Marked Down'),
(6, 'Dairy Best Co.',      'CHD-2610-A', DATE_SUB(CURDATE(), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 60 DAY),  40,  35,  95.00, NULL,  'Active'),
(7, 'FreshFarm Produce',   'LET-2611-A', DATE_SUB(CURDATE(), INTERVAL 9 DAY),  DATE_SUB(CURDATE(), INTERVAL 1 DAY),   50,   8,  40.00, NULL,  'Expired'),
(8, 'Golden Poultry Inc.', 'EGG-2612-A', DATE_SUB(CURDATE(), INTERVAL 7 DAY),  DATE_ADD(CURDATE(), INTERVAL 20 DAY), 200, 150, 200.00, NULL,  'Active'),
(9, 'Pinoy Juice Corp.',   'OJC-2610-A', DATE_SUB(CURDATE(), INTERVAL 30 DAY), DATE_ADD(CURDATE(), INTERVAL 45 DAY),  60,   0,  60.00, NULL,  'Depleted');

-- ---------------------------------------------------------------------
-- 5. Stock_Deduction_Transactions (13)
-- ---------------------------------------------------------------------
INSERT INTO Stock_Deduction_Transactions
(batch_id, processed_by, sale_reference, quantity_deducted, unit_price, deduction_type, is_voided, transaction_timestamp) VALUES
(1,  4, 'SALE-0001', 10,  65.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 6 DAY),
(1,  4, 'SALE-0002', 20,  65.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 1 DAY),  -- one sale spanning
(2,  4, 'SALE-0002', 10,  65.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 1 DAY),  -- two batches
(3,  5, 'SALE-0003', 15,  24.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 3 DAY),
(4,  4, 'SALE-0004', 12, 250.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 2 DAY),
(6,  5, 'SALE-0005', 30,  90.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 8 DAY),
(7,  4, 'SALE-0006', 10,  90.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 1 DAY),
(8,  5, 'SALE-0007', 40,  55.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 4 DAY),
(11, 4, 'SALE-0008', 30, 245.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 2 DAY),
(9,  4, 'SALE-0009',  5, 140.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 3 DAY),
(2,  2, NULL,         5,   NULL, 'Internal Transfer', FALSE, NOW() - INTERVAL 1 DAY),
(1,  2, NULL,         3,   NULL, 'Adjustment',        FALSE, NOW() - INTERVAL 2 DAY),
(5,  5, 'SALE-0010',  8, 250.00, 'Point of Sale',     TRUE,  NOW() - INTERVAL 1 DAY),  -- voided
(12, 4, 'SALE-0011', 60,  95.00, 'Point of Sale',     FALSE, NOW() - INTERVAL 10 DAY);

-- ---------------------------------------------------------------------
-- 6. Alert_Configurations (7)   (each rule targets a product OR a category)
-- ---------------------------------------------------------------------
INSERT INTO Alert_Configurations
(product_id, category_id, warning_days_before_expiry, action_type, discount_percentage, priority) VALUES
(NULL, 1, 5, 'Flag Alert',         NULL,  100),   -- all Dairy
(2,  NULL, 3, 'Apply Markdown',    20.00,  50),   -- Greek yogurt
(NULL, 3, 3, 'Apply Markdown',     30.00,  60),   -- all Produce
(NULL, 2, 2, 'Stage for Donation', NULL,   80),   -- all Meat
(5,  NULL, 2, 'Apply Markdown',    25.00,  40),   -- Sliced bread
(NULL, 4, 1, 'Stage for Donation', NULL,   90),   -- all Bakery
(3,  NULL, 3, 'Flag Alert',        NULL,   70);   -- Chicken breast

-- ---------------------------------------------------------------------
-- 7. Disposal_And_Donations (6)
-- ---------------------------------------------------------------------
INSERT INTO Disposal_And_Donations
(batch_id, logged_by_user_id, quantity_removed, action_taken, recipient_name, reason_notes) VALUES
(6,  1, 10, 'Discarded',  NULL,                       'Expired bananas removed from shelf'),
(10, 6,  8, 'Discarded',  NULL,                       'Wilted lettuce past expiry'),
(4,  1,  5, 'Donated',    'Hope Community Kitchen',   'Near-expiry chicken staged for donation'),
(1,  2,  3, 'Liquidated', 'Metro Discount Traders',   'Sold to discount reseller'),
(3,  6, 10, 'Donated',    'Bantay Gutom Food Bank',   'Unsold marked-down yogurt'),
(7,  1,  2, 'Discarded',  NULL,                       'Damaged packaging');

-- Quick row-count check
SELECT 'Users' AS tbl, COUNT(*) AS rows_loaded FROM Users
UNION ALL SELECT 'Categories', COUNT(*) FROM Categories
UNION ALL SELECT 'Products', COUNT(*) FROM Products
UNION ALL SELECT 'Inventory_Batches', COUNT(*) FROM Inventory_Batches
UNION ALL SELECT 'Stock_Deduction_Transactions', COUNT(*) FROM Stock_Deduction_Transactions
UNION ALL SELECT 'Alert_Configurations', COUNT(*) FROM Alert_Configurations
UNION ALL SELECT 'Disposal_And_Donations', COUNT(*) FROM Disposal_And_Donations;


