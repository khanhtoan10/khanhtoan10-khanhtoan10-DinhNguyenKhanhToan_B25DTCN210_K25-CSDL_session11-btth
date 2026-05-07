DROP DATABASE IF EXISTS RikkeiClinicDB;
CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(18,2) NOT NULL
);

CREATE TABLE Departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);

CREATE TABLE Beds (
    bed_id INT PRIMARY KEY,
    dept_id INT NOT NULL,
    patient_id INT DEFAULT NULL,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

INSERT INTO Patients VALUES (1, 'Nguyen Van An', '0901111222', '1990-05-15');
INSERT INTO Patients VALUES (2, 'Tran Thi Binh', '0912222333', '1985-08-20');
INSERT INTO Patients VALUES (3, 'Le Hoang Cuong', '0923333444', '2000-12-01');
INSERT INTO Employees VALUES (101, 'Dr. Hoang Minh', 'Doctor', 20000.00);
INSERT INTO Medicines VALUES (1, 'Amoxicillin 500mg', 15000, 100);
INSERT INTO Medicines VALUES (2, 'Panadol Extra', 5000, 5);
INSERT INTO Patient_Invoices (patient_id, total_due) VALUES (1, 0), (2, 0), (3, 0);

DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_promo_code VARCHAR(50),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_current_stock INT DEFAULT 0;
    DECLARE v_price DECIMAL(18,2) DEFAULT 0;
    DECLARE v_total_amount DECIMAL(18,2) DEFAULT 0;

    SELECT stock, price INTO v_current_stock, v_price 
    FROM Medicines 
    WHERE medicine_id = p_medicine_id;

    IF v_current_stock IS NULL THEN
        SET p_message = 'Thất bại: Thuốc không tồn tại';
    ELSEIF v_current_stock < p_quantity THEN
        SET p_message = 'Thất bại: Kho không đủ thuốc';
    ELSE
        SET v_total_amount = p_quantity * v_price;

        IF p_promo_code = 'NV-RIKKEI' THEN
            SET v_total_amount = v_total_amount * 0.5;
        END IF;

        UPDATE Medicines 
        SET stock = stock - p_quantity 
        WHERE medicine_id = p_medicine_id;

        UPDATE Patient_Invoices 
        SET total_due = total_due + v_total_amount,
            last_updated = NOW()
        WHERE patient_id = p_patient_id;

        SET p_message = 'Thành công: Đã xử lý đơn thuốc';
    END IF;
END //

DELIMITER ;

CALL ProcessPrescription(1, 1, 2, NULL, @msg1);
SELECT @msg1;

CALL ProcessPrescription(2, 1, 2, 'NV-RIKKEI', @msg2);
SELECT @msg2;

CALL ProcessPrescription(3, 2, 10, NULL, @msg3);
SELECT @msg3;

SELECT * FROM Medicines;
SELECT * FROM Patient_Invoices;