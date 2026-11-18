-- =====================================================================
-- FreshTrack : File 3 of 4: PROBLEM STATEMENTS + QUERIES
-- Run AFTER files 1 and 2. Run each section one at a time during the demo.
-- =====================================================================
USE freshtrack;

-- =====================================================================
-- 1. JOIN (INNER + LEFT OUTER)
-- PROBLEM: Show every product with its category, and how many batches
-- each product has. Products with no batch (Frozen Pork Cuts) must
-- still appear, with a count of 0.
-- =====================================================================

-- 1a. INNER JOIN: product + its category
SELECT p.product_name, c.category_name
FROM Products p
INNER JOIN Categories c ON c.category_id = p.category_id;

-- 1b. LEFT JOIN: keep products even if they have no batches
SELECT p.product_name,
       COUNT(b.batch_id) AS batch_count
FROM Products p
LEFT JOIN Inventory_Batches b ON b.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY batch_count;

-- =====================================================================
-- 2. UNION / INTERSECT / EXCEPT
-- PROBLEM: The auditor wants ONE list of every stock outflow that is
-- NOT a sale: disposals/donations plus internal transfers/adjustments.
-- =====================================================================

SELECT batch_id, action_taken AS detail, quantity_removed AS qty
FROM Disposal_And_Donations
UNION ALL
SELECT batch_id, deduction_type, quantity_deducted
FROM Stock_Deduction_Transactions
WHERE deduction_type IN ('Internal Transfer', 'Adjustment')
ORDER BY batch_id;

-- ---- INTERSECT: batches both disposed/donated AND sold at POS
SELECT batch_id FROM Disposal_And_Donations
INTERSECT
SELECT batch_id FROM Stock_Deduction_Transactions
WHERE deduction_type = 'Point of Sale';

-- ---- EXCEPT: batches disposed/donated but NEVER sold at POS
SELECT batch_id FROM Disposal_And_Donations
EXCEPT
SELECT batch_id FROM Stock_Deduction_Transactions
WHERE deduction_type = 'Point of Sale';

-- =====================================================================
-- 3. SUBQUERY
-- PROBLEM: Which products have at least one batch expiring within the
-- next 5 days (and still in stock)?
-- =====================================================================

SELECT product_name, min_threshold
FROM Products
WHERE product_id IN (SELECT product_id
                     FROM Inventory_Batches
                     WHERE remaining_quantity > 0
                       AND expiration_date BETWEEN CURDATE()
                           AND DATE_ADD(CURDATE(), INTERVAL 5 DAY));

-- ---- Bonus: subquery with an average
-- Batches holding MORE stock than the average batch:
SELECT batch_number, remaining_quantity
FROM Inventory_Batches
WHERE remaining_quantity > (SELECT AVG(remaining_quantity) FROM Inventory_Batches);