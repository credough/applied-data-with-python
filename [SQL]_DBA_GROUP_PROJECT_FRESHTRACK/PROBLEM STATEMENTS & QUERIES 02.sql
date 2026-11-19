-- =====================================================================
-- FreshTrack : File 4 of 4: PROBLEM STATEMENTS + QUERIES
-- Run AFTER files 1 and 2. Run each section one at a time during the demo.
-- =====================================================================
-- 4. STORED PROCEDURE : simple FEFO sale
-- PROBLEM: At the POS, a cashier sells N units of a product. The system
-- must take them from the batch that expires FIRST, log the sale, and
-- reject it if that batch doesn't have enough stock.
-- =====================================================================

DROP PROCEDURE IF EXISTS sp_sell_earliest_batch;

DELIMITER $$
CREATE PROCEDURE sp_sell_earliest_batch(
    IN p_product_id INT,
    IN p_qty        INT,
    IN p_user_id    INT,
    IN p_sale_ref   VARCHAR(50)
)
BEGIN
    DECLARE v_batch_id  INT;
    DECLARE v_remaining INT;
    DECLARE v_price     DECIMAL(10,2);

    START TRANSACTION;

    -- Pick the earliest-expiring usable batch (FEFO) and lock it
    SELECT b.batch_id, b.remaining_quantity,
           COALESCE(b.current_selling_price, p.unit_price)
      INTO v_batch_id, v_remaining, v_price
    FROM Inventory_Batches b
    JOIN Products p ON p.product_id = b.product_id
    WHERE b.product_id = p_product_id
      AND b.remaining_quantity > 0
      AND b.expiration_date >= CURDATE()
    ORDER BY b.expiration_date
    LIMIT 1
    FOR UPDATE;

    IF v_batch_id IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No usable batch for this product';
    ELSEIF v_remaining < p_qty THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough stock in the earliest batch';
    ELSE
        -- 1) log the sale
        INSERT INTO Stock_Deduction_Transactions
            (batch_id, processed_by, sale_reference, quantity_deducted, unit_price, deduction_type)
        VALUES
            (v_batch_id, p_user_id, p_sale_ref, p_qty, v_price, 'Point of Sale');

        -- 2) reduce the batch quantity
        UPDATE Inventory_Batches
        SET remaining_quantity = remaining_quantity - p_qty
        WHERE batch_id = v_batch_id;

        -- 3) mark Depleted if it hit zero
        UPDATE Inventory_Batches
        SET batch_status = 'Depleted', status_updated_at = NOW()
        WHERE batch_id = v_batch_id AND remaining_quantity = 0;

        COMMIT;
    END IF;
END$$
DELIMITER ;

-- ---- DEMO: sell 10 Fresh Milk (product 1). Batch 1 expires first (40 left).
SELECT batch_id, batch_number, expiration_date, remaining_quantity, batch_status
FROM Inventory_Batches WHERE product_id = 1 ORDER BY expiration_date;   -- BEFORE

CALL sp_sell_earliest_batch(1, 10, 4, 'SALE-2001');

SELECT batch_id, batch_number, expiration_date, remaining_quantity, batch_status
FROM Inventory_Batches WHERE product_id = 1 ORDER BY expiration_date;   -- AFTER (batch 1: 30)

SELECT transaction_id, batch_id, sale_reference, quantity_deducted, unit_price
FROM Stock_Deduction_Transactions WHERE sale_reference = 'SALE-2001';   -- the log row

-- ---- DEMO (error case): ask for more than the batch has
-- CALL sp_sell_earliest_batch(1, 500, 4, 'SALE-2002');
-- -> ERROR 1644: Not enough stock in the earliest batch

-- =====================================================================
-- 5. TRIGGER
-- PROBLEM: When staff log a disposal or donation, the batch's
-- remaining_quantity must drop automatically. If it reaches zero, the
-- batch must be marked 'Depleted'.
-- =====================================================================

DROP TRIGGER IF EXISTS trg_disposal_after_insert;

DELIMITER $$
CREATE TRIGGER trg_disposal_after_insert
AFTER INSERT ON Disposal_And_Donations
FOR EACH ROW
BEGIN
    -- reduce the stock
    UPDATE Inventory_Batches
    SET remaining_quantity = remaining_quantity - NEW.quantity_removed
    WHERE batch_id = NEW.batch_id;

    -- mark Depleted if nothing is left
    UPDATE Inventory_Batches
    SET batch_status = 'Depleted', status_updated_at = NOW()
    WHERE batch_id = NEW.batch_id AND remaining_quantity = 0;
END$$
DELIMITER ;

-- ---- DEMO
SELECT batch_id, batch_number, remaining_quantity, batch_status
FROM Inventory_Batches WHERE batch_id IN (7, 8);          -- BEFORE: 80 and 20

INSERT INTO Disposal_And_Donations
    (batch_id, logged_by_user_id, quantity_removed, action_taken, recipient_name, reason_notes)
VALUES
    (7, 1, 5,  'Discarded', NULL, 'Bruised bananas'),
    (8, 2, 20, 'Donated', 'Bantay Gutom Food Bank', 'Unsold bread donated');

SELECT batch_id, batch_number, remaining_quantity, batch_status
FROM Inventory_Batches WHERE batch_id IN (7, 8);          -- AFTER: 75 and 0 (Depleted)

-- =====================================================================
-- 6. VIEW : v_simple_expiry
-- PROBLEM: Managers want a ready-to-use list of every batch still in
-- stock, with days left before expiry and a simple risk label:
-- Expired / Critical / Use Soon / Fresh.
-- =====================================================================

CREATE OR REPLACE VIEW v_simple_expiry AS
SELECT b.batch_id,
       p.product_name,
       b.batch_number,
       b.expiration_date,
       b.remaining_quantity,
       DATEDIFF(b.expiration_date, CURDATE()) AS days_to_expiry,
       CASE
           WHEN DATEDIFF(b.expiration_date, CURDATE()) < 0 THEN 'Expired'
           WHEN DATEDIFF(b.expiration_date, CURDATE()) <= 2 THEN 'Critical'
           WHEN DATEDIFF(b.expiration_date, CURDATE()) <= 5 THEN 'Use Soon'
           ELSE 'Fresh'
       END AS risk_tier
FROM Inventory_Batches b
JOIN Products p ON p.product_id = b.product_id
WHERE b.remaining_quantity > 0;

-- ---- DEMO
SELECT * FROM v_simple_expiry ORDER BY days_to_expiry;

-- Handy follow-up:
-- SELECT * FROM v_simple_expiry WHERE risk_tier IN ('Critical', 'Expired');


