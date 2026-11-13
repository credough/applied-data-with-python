USE manual;

CREATE TABLE Room (
    RoomID      INT           NOT NULL PRIMARY KEY,
    Category    CHAR(10)      NOT NULL,
    RoomDesc    VARCHAR(45),
    RoomPrice   DECIMAL(10,2) NOT NULL,   -- per person per day
    RoomStatus  CHAR(2)       NOT NULL DEFAULT 'AV',
    CONSTRAINT chk_category CHECK (Category IN ('single','twin','studio')),
    CONSTRAINT chk_status   CHECK (RoomStatus IN ('AV','UA'))
);

CREATE TABLE `Transaction` (
    RoomID         INT     NOT NULL,
    CheckInOut     CHAR(3) NOT NULL,
    CheckInOutDate DATE    NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT chk_inout CHECK (CheckInOut IN ('In','Out')),
    CONSTRAINT fk_trans_room FOREIGN KEY (RoomID) REFERENCES Room(RoomID)
);

INSERT INTO Room (RoomID, Category, RoomDesc, RoomPrice, RoomStatus) VALUES
(1, 'Single', '1 bedroom, 1 bath', 500, 'AV'),
(2, 'Twin',   '2 beds, 1 bath',    300, 'AV'),
(3, 'Studio', '1 bed, 1 bath',     200, 'AV'),
(4, 'Studio', '1 bed, 1 bath',     200, 'AV');