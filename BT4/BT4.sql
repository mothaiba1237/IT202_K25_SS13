-- PHAN A: PHAN TICH KY THUAT
-- Can tao 2 trigger:
-- 1. BEFORE INSERT
--    -> Chan them lich moi bi trung gio

-- 2. BEFORE UPDATE
--    -> Chan doi lich bi trung gio

-- Ly do dung BEFORE:
-- Can kiem tra truoc khi du lieu duoc ghi vao bang.

-- NGOAI LE 1:
-- status = 'Cancelled'
-- => Khung gio duoc xem la trong
-- => Khong tinh la trung lich

-- NGOAI LE 2:
-- Khi UPDATE chinh ban ghi do
-- => Khong duoc so sanh voi chinh no

-- Dieu kien WHERE:
-- appointment_id <> NEW.appointment_id
-- Va status <> 'Cancelled'


-- PHAN B: TAO TRIGGER
DROP TRIGGER IF EXISTS PreventDoctorDoubleBooking_Insert;
DROP TRIGGER IF EXISTS PreventDoctorDoubleBooking_Update;

DELIMITER //

-- Trigger kiem tra INSERT
CREATE TRIGGER PreventDoctorDoubleBooking_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN

    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';

    END IF;

END //


-- Trigger kiem tra UPDATE
CREATE TRIGGER PreventDoctorDoubleBooking_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
          AND appointment_id <> NEW.appointment_id
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';

    END IF;

END //

DELIMITER ;


-- PHAN C: KIEM THU
-- 1. Khung gio trong -> Thanh cong
INSERT INTO Appointments (
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES (
    200,
    1,
    101,
    '2026-07-15 14:00:00',
    'Pending'
);


-- 2. Trung lich voi ca Pending -> Bao loi
INSERT INTO Appointments (
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES (
    201,
    2,
    101,
    '2026-07-15 14:00:00',
    'Pending'
);


-- 3. Trung gio voi ca Cancelled -> Thanh cong
INSERT INTO Appointments (
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES (
    202,
    3,
    102,
    '2026-05-02 10:00:00',
    'Pending'
);


-- 4. Cap nhat trang thai Pending -> Completed
-- Khong bi nhan nham trung voi chinh no
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;