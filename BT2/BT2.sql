USE RikkeiClinicDB;

-- PHAN A: PHAN TICH LOI
-- Thu cap nhat lich kham tu Pending -> Completed
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;
-- Giai thich:
-- Can dung OLD.status de kiem tra trang thai truoc khi UPDATE.
-- Vi quy tac can biet lich kham da Completed truoc do hay chua.
-- Neu dung NEW.status thi he thong se chan ca cac cap nhat hop le
-- khi nguoi dung vua doi sang Completed.


-- PHAN B: SUA CHUA MA NGUON
-- Xoa trigger cu
DROP TRIGGER IF EXISTS PreventStatusRevert;

-- Tao lai trigger dung logic
DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Khong duoc phep cap nhat lich kham da Completed';
    END IF;
END //

DELIMITER ;