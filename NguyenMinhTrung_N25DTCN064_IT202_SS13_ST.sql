CREATE DATABASE appointment_same_db;
USE appointment_same_db;

-- 1. Bảng Bệnh nhân (Patients)
CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

-- 2. Bảng Nhân sự / Bác sĩ (Employees)
CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(18,2) NOT NULL
);

-- 5. Bảng Lịch khám (Appointments)
CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending', -- 'Pending', 'Completed', 'Cancelled'
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);

-- Chèn Bệnh nhân
INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

-- Chèn Nhân sự 
INSERT INTO Employees (employee_id, full_name, position, salary) VALUES
(101, 'Dr. Hoang Minh', 'Doctor', 20000.00),
(102, 'Dr. Lan Anh', 'Doctor', 25000.00),
(103, 'Nurse Thu Ha', 'Nurse', 12000.00);

-- Chèn Lịch khám 
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');

DROP TRIGGER IF EXISTS before_insert_appointment;
DELIMITER //
CREATE TRIGGER before_insert_appointment 
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
	DECLARE status_appointment VARCHAR(20);
	SELECT status INTO status_appointment FROM Appointments WHERE appointment_date = NEW.appointment_date AND doctor_id = NEW.doctor_id AND status <> 'Cancelled';
    IF status_appointment IS NOT NULL THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
	END IF;
END //
DELIMITER ;


DROP TRIGGER IF EXISTS before_update_appointment;
DELIMITER //
CREATE TRIGGER before_update_appointment 
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
	DECLARE status_appointment VARCHAR(20);
	SELECT status INTO status_appointment 
    FROM Appointments 
    WHERE appointment_date = NEW.appointment_date AND doctor_id = NEW.doctor_id AND status <> 'Cancelled' AND appointment_id <> OLD.appointment_id;
    IF status_appointment IS NOT NULL THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
	END IF;
END //
DELIMITER ;

select * from appointments;
-- Lịch mới đưa vào khung giờ hoàn toàn trống →  Thành công.
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES
(107, 2, 101, '2026-05-03 07:00:00', 'Completed');
-- Lịch mới đưa vào khung giờ đang có ca 'Pending' →  Bị chặn & Báo lỗi.
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES
(108, 3, 101, '2026-06-10 08:30:00', 'Pending');
-- Lịch mới đưa vào khung giờ đang có ca 'Cancelled' →  Thành công.
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES -- Thêm lịch cancelled để thử
(108, 3, 101, '2026-06-15 08:30:00', 'Cancelled');
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES
(109, 2, 101, '2026-06-15 08:30:00', 'Pending');
-- Cập nhật trạng thái một ca khám từ 'Pending' sang 'Completed' →  Thành công (Vượt qua ngoại lệ 2).
UPDATE Appointments
SET status = 'Completed'
WHERE Appointment_id = 104;
