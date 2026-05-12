create database StudentManagement;
use StudentManagement;
create table students(
student_id varchar(5)PRIMARY KEY,
full_name VARCHAR(50)NOT NULL,
total_debt DECIMAL(10,2) DEFAULT 0
);
create table subjects(
subject_id VARCHAR(5)PRIMARY KEY,
subject_name VARCHAR(50) NOT NULL,
credits INT CHECK (credits > 0)
);
create table grades(
student_id VARCHAR(5) PRIMARY KEY,
subject_id VARCHAR(5)PRIMARY KEY,
score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
 FOREIGN KEY(student_id) REFERENCES students(student_id),
    FOREIGN KEY(subject_id) REFERENCES subjects(subject_id)
);
create table  grade_log(
log_id INT PRIMARY KEY AUTO_INCREMENT, 
student_id VARCHAR(5),
old_score DECIMAL(4,2),
new_score DECIMAL(4,2),
change_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- V. DỮ LIỆU MẪU
-- =====================================================

-- Thêm sinh viên
INSERT INTO students(student_id, full_name, total_debt) VALUES
('SV01', 'Nguyen Van An', 7000000),
('SV03', 'Tran Thi Mai', 3000000),
('SV04', 'Le Hoang Nam', 0);

-- Thêm môn học
INSERT INTO subjects(subject_id, subject_name, credits) VALUES
('MH01', 'Co So Du Lieu', 3),
('MH02', 'Lap Trinh Java', 4),
('MH03', 'Mang May Tinh', 3);

-- Thêm điểm (Trigger tg_check_score sẽ hoạt động)
INSERT INTO grades(student_id, subject_id, score) VALUES
('SV01', 'MH01', 8),
('SV01', 'MH02', 11),   -- sẽ tự thành 10
('SV03', 'MH01', -2),   -- sẽ tự thành 0
('SV04', 'MH03', 3.5);


DELIMITER //

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END //

DELIMITER ;

START TRANSACTION;
INSERT INTO students(student_id, full_name)
VALUES ('SV02', 'Ha Bich Ngoc');
UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV02';
COMMIT;
DELIMITER //

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score <> NEW.score THEN
        INSERT INTO grade_log(student_id, old_score, new_score, change_date)
        VALUES(
            OLD.student_id,
            OLD.score,
            NEW.score,
            NOW()
        );
    END IF;
END //

DELIMITER ;
DELIMITER //

CREATE PROCEDURE sp_pay_tuition()
BEGIN
    DECLARE v_debt DECIMAL(10,2);

    START TRANSACTION;

    UPDATE students
    SET total_debt = total_debt - 2000000
    WHERE student_id = 'SV01';

    SELECT total_debt INTO v_debt
    FROM students
    WHERE student_id = 'SV01';

    IF v_debt < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END //

DELIMITER ;
CALL sp_pay_tuition();