CREATE DATABASE IF NOT EXISTS RikkeiClinicDB;
USE RikkeiClinicDB;

-- PHAN A: PHAN TICH LOI
-- Tai hien loi doi lich kham ve qua khu
UPDATE Appointments
SET appointment_date = '2025-01-10 08:00:00'
WHERE appointment_id = 104;

-- Giai thich:
-- OLD.appointment_date:
-- Gia tri lich kham cu truoc khi UPDATE.

-- NEW.appointment_date:
-- Gia tri lich kham moi sau khi UPDATE.

-- Trigger cu kiem tra:
-- IF OLD.appointment_date < NOW()

-- Loi logic:
-- He thong dang kiem tra ngay cu thay vi ngay moi.
-- Neu ngay cu van o tuong lai thi dieu kien FALSE.
-- Vi vay he thong van cho phep doi lich moi ve qua khu.


-- PHAN B: SUA CHUA MA NGUON
-- Xoa trigger cu
DROP TRIGGER IF EXISTS PreventPastAppointments;


-- Tao lai trigger dung logic
DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Khong the doi lich kham ve qua khu';
    END IF;
END //

DELIMITER ;