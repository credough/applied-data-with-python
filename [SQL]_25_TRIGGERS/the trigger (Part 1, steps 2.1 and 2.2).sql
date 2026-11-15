USE manual;

DELIMITER $$

CREATE TRIGGER trg_transaction_after_insert
AFTER INSERT ON `Transaction`
FOR EACH ROW
BEGIN
    IF NEW.CheckInOut = 'In' THEN
        UPDATE Room SET RoomStatus = 'UA' WHERE RoomID = NEW.RoomID;
    ELSEIF NEW.CheckInOut = 'Out' THEN
        UPDATE Room SET RoomStatus = 'AV' WHERE RoomID = NEW.RoomID;
    END IF;
END$$

DELIMITER ;