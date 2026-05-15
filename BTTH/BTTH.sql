USE RikkeiClinicDB;

-- PHAN A: PHAN TICH KIEN TRUC TRIGGER
-- Su kien:
-- BEFORE INSERT ON Service_Usages
-- Ly do:
-- Can kiem tra va tinh toan truoc khi du lieu duoc luu vao database.
-- Bien cuc bo can dung:
-- v_service_price : Gia dich vu
-- v_wallet_balance: So du vi
-- v_wallet_status : Trang thai vi


-- PHAN B: TAO TRIGGER
DROP TRIGGER IF EXISTS AutoDeductWallet;

DELIMITER //

CREATE TRIGGER AutoDeductWallet
BEFORE INSERT ON Service_Usages
FOR EACH ROW
BEGIN
    DECLARE v_service_price DECIMAL(18,2);
    DECLARE v_wallet_balance DECIMAL(18,2);
    DECLARE v_wallet_status VARCHAR(20);
    SELECT price
    INTO v_service_price
    FROM Services
    WHERE service_id = NEW.service_id;
    SELECT balance, status
    INTO v_wallet_balance, v_wallet_status
    FROM Wallets
    WHERE patient_id = NEW.patient_id;
    SET NEW.actual_price = v_service_price;
    IF v_wallet_status = 'Inactive' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: Vi tra truoc dang bi khoa';
    END IF;
    IF v_wallet_balance < v_service_price THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: So du vi khong du de thanh toan';
    END IF;
    UPDATE Wallets
    SET balance = balance - v_service_price
    WHERE patient_id = NEW.patient_id;

END //

DELIMITER ;


-- PHAN C: KIEM THU
-- 1. Giao dich hop le
-- Benh nhan 1:
-- Vi Active + du tien

INSERT INTO Service_Usages (
    patient_id,
    service_id
)
VALUES (
    1,
    1
);

-- Kiem tra tien da bi tru
SELECT * FROM Wallets
WHERE patient_id = 1;


-- 2. The khoa
-- Benh nhan 3:
-- Vi Inactive

INSERT INTO Service_Usages (
    patient_id,
    service_id
)
VALUES (
    3,
    1
);


-- 3. Chay vi
-- Benh nhan 2:
-- Chi co 50k
-- Dich vu 200k

INSERT INTO Service_Usages (
    patient_id,
    service_id
)
VALUES (
    2,
    1
);