USE RikkeiClinicDB;

-- PHAN A: PHAN TICH & GIAI PHAP
-- Bang Price_Changes_Log dung de luu lich su bien dong gia thuoc
-- Thong tin luu:
-- + Ma thuoc
-- + Gia cu
-- + Gia moi
-- + Trang thai (TANG GIA / GIAM GIA)
-- + So tien chenh lech
-- + Thoi gian thay doi

CREATE TABLE IF NOT EXISTS Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference_amount DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);

-- Luong xu ly:
-- OLD.price = Gia cu truoc khi UPDATE
-- NEW.price = Gia moi sau khi UPDATE

-- Trigger se:
-- 1. Chan gia <= 0
-- 2. Neu gia thay doi:
--      + Tang gia -> ghi log TANG GIA
--      + Giam gia -> ghi log GIAM GIA
-- 3. Neu gia khong doi -> khong ghi log


-- PHAN B: TAO TRIGGER
DROP TRIGGER IF EXISTS TrackMedicinePriceChanges;

DELIMITER //

CREATE TRIGGER TrackMedicinePriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    -- Chan gia am hoac bang 0
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;

    -- Kiem tra neu gia thay doi
    IF NEW.price <> OLD.price THEN

        -- Truong hop tang gia
        IF NEW.price > OLD.price THEN

            INSERT INTO Price_Changes_Log (
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'TANG GIA',
                NEW.price - OLD.price
            );

        END IF;

        -- Truong hop giam gia
        IF NEW.price < OLD.price THEN

            INSERT INTO Price_Changes_Log (
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'GIAM GIA',
                OLD.price - NEW.price
            );

        END IF;

    END IF;

END //

DELIMITER ;


-- PHAN C: KIEM THU
-- 1. Tang gia hop le -> Sinh log TANG GIA
UPDATE Medicines
SET price = 20000
WHERE medicine_id = 1;


-- 2. Giam gia hop le -> Sinh log GIAM GIA
UPDATE Medicines
SET price = 12000
WHERE medicine_id = 1;


-- 3. Cap nhat ton kho -> Khong sinh log
UPDATE Medicines
SET stock = 300
WHERE medicine_id = 1;


-- 4. Gia am -> Chan giao dich + Bao loi
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;


-- Xem lich su log
SELECT * FROM Price_Changes_Log;