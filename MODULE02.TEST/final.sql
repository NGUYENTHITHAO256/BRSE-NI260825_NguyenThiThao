-- PHAN 1 -- DDL - THIET KE CSDL
-- viet cau lenh tao co so du lieu dung cho he thong quan ly hoc vu
DROP DATABASE IF EXISTS courses_management_system_db;
CREATE DATABASE courses_management_system_db;
USE courses_management_system_db;

-- tao 5 bang courses, students, enrollments, enrollment_details, academic_logs 
CREATE TABLE courses (
course_id INT PRIMARY KEY AUTO_INCREMENT,
course_name VARCHAR(100) NOT NULL,
course_code VARCHAR(20) NOT NULL UNIQUE,
department VARCHAR(100) NOT NULL,
creation_date DATE NOT NULL
-- MYSQL khong ho tro CHECK dong theo ngay hien tai nen em khong de rang buoc nho hon ngay hien tai vao
); 
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    major VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    gpa DECIMAL(3,1) DEFAULT 4.0 CHECK (gpa BETWEEN 0.0 AND 4.0)
);
CREATE TABLE enrollments(
enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
course_id INT NOT NULL,
student_id INT NOT NULL,
enroll_time DATETIME NOT NULL,
credits INT CHECK(credits > 0),
status VARCHAR(50) CHECK( status IN ( 'Pending','Completed','Dropped' )),
FOREIGN KEY (course_id) REFERENCES courses(course_id),
FOREIGN KEY (student_id) REFERENCES students(student_id)
);
CREATE TABLE enrollment_details(
detail_id INT PRIMARY KEY AUTO_INCREMENT,
enrollment_id INT NOT NULL,
attendance_check VARCHAR(150) NOT NULL,
detail_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY(enrollment_id) REFERENCES enrollments(enrollment_id)
);
CREATE TABLE academic_logs(
log_id INT PRIMARY KEY AUTO_INCREMENT,
enrollment_id INT NOT NULL,
student_id INT NOT NULL,
log_time DATETIME NOT NULL,
note TEXT,
FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id),
FOREIGN KEY (student_id) REFERENCES students(student_id)
);

-- PHAN 2: DML- INSERT,UPDATE,DELETE
-- cau1: viet cau lenh chen du lieu cho cac bang su dung du lieu mau 
INSERT INTO courses (course_name, course_code, department, creation_date)
VALUES 
('Lập trình Java','JAVA01','CNTT','2023-12-03'),
('Cấu trúc dữ liệu','DSA02','Khoa học máy tính','1996-11-25'),
('Cơ sở dữ liệu','SQL03','CNTT','2001-07-08'),
('Mạng máy tính','NET04','Truyền thông','1998-01-19'),
('Trí tuệ nhân tạo','AI05','Khoa học máy tính','2000-09-30');
INSERT INTO students( full_name, major, phone_number, gpa)
VALUES
('Nguyễn Văn Hải','Hệ thống TT','0931112223',3.8),
('Trần Thu Hà','Kỹ thuật PM','0932223334',4.0),
('Lê Quốc Tuấn','Kỹ thuật PM','0933334445',3.6),
('Phạm Minh Châu','Dữ liệu lớn','0934445556',3.9),
('Hoàng Gia Bảo','Kỹ thuật PM','0935556667',3.7);
INSERT INTO enrollments( enrollment_id, course_id, student_id, enroll_time, credits, status)
VALUES
(7001,1,1,'2024-05-20 08:00',3,'Pending'),
(7002,2,2,'2024-05-20 09:30',4,'Completed'),
(7003,3,3,'2024-05-20 10:15',3,'Pending'),
(7004,4,5,'2024-05-21 07:00',3,'Completed'),
(7005,5,4,'2024-05-21 08:45',4,'Dropped');
INSERT INTO enrollment_details ( detail_id, enrollment_id, attendance_check, detail_date)
VALUES
(8001,7002,'Đủ điều kiện thi','2024-05-20 10:00'),
(8002,7004,'Vắng 1 buổi','2023-05-21 08:00'),
(8003,7001,'Đang học','2024-05-20 09:00'),
(8004,7003,'Nghỉ phép','2024-05-20 11:00'),
(8005,7005,'Không đi học','2024-05-21 09:00');
INSERT INTO academic_logs( enrollment_id, student_id, log_time, note)
VALUES
(7001,1,'2024-05-20 09:05','Bắt đầu lớp học'),
(7002,2,'2024-05-20 10:05','Hoàn tất môn học'),
(7003,3,'2024-05-20 11:10','Đang sắp xếp lịch bù'),
(7004,4,'2024-05-21 08:10','Chờ phê duyệt điểm'),
(7005,5,'2024-05-21 09:05','Hủy do vắng quá số buổi');

-- cau 2: UPDATE & DELETE 
-- 2.1: viet cau lenh tang them 1 tin chi(credits) cho cac ban ghi dang ky hoc thoa man dong thoi:
-- co trang thai completed 
-- thuoc mon hoc co nam tao (creation_date) < 2000
SET SQL_SAFE_UPDATES = 0;
UPDATE enrollments e
JOIN courses c ON e.course_id = c.course_id
SET e.credits = e.credits + 1
WHERE e.status = 'Completed' 
      AND YEAR(c.creation_date) < 2000; 
SET SQL_SAFE_UPDATES = 1;
SELECT * FROM enrollments;
-- cau2.2: viet cau lenh xoa cac ban ghi trong academic_logs thoa man:
-- co log_time truoc ngay 2024-05-20  
SET SQL_SAFE_UPDATES = 0;
DELETE FROM academic_logs
WHERE log_time < '2024-05-20';
SET SQL_SAFE_UPDATES = 1;
SELECT * FROM academic_logs;
 
-- PHAN 3: TRUY VAN CO BAN 
-- cau 1: liet ke cac thong tin sinh vien gom full_name, major, gpa cua nhung sinh vien co diem GPA
-- > 3.8 hoac thuoc chuyen nganh 'ky thuat PM'  
SELECT full_name, major, gpa
FROM students
WHERE gpa > 3.8 OR major = 'Kỹ thuật PM';

-- cau 2: liet ke cac thong tin mon hoc gom course_name va course_code cua nhung 
-- mon hoc co ngay tao trong khoang tu 1998-01-01 den 2001-12-31 va ma hoc phan bat dau bang 'A'  
SELECT course_name, course_code 
FROM courses 
WHERE creation_date BETWEEN '1998-01-01' AND '2001-12-31'
AND course_code LIKE 'A%';

-- cau 3.3: liet ke cac ban ghi dang ky hoc gom enrollment_id, enroll_time, va credits,
-- trong do danh sach duoc sap xep theo so tin chi (credits) giam dan va chi hien thi 2 ban ghi o trang thu 2
SELECT enrollment_id, enroll_time, credits
FROM enrollments
ORDER BY credits DESC LIMIT 2 OFFSET 2;

-- PHAN 4: TRUY VAN NANG CAO
-- cau 4.1: liet ke cac thong tin xu ly hoc vu gom ten mon hoc, ho ten sinh vien, chuyen nganh, so tin chi,
-- va thoi gian dang ky, voi du lieu duoc lay tu cac bang lien quan trong he thong 
SELECT c.course_name,
	   s.full_name,
       s.major, 
       e.credits, 
       e.enroll_time
FROM enrollments e
JOIN courses c ON e.course_id = c.course_id
JOIN students s ON e.student_id = s.student_id;

-- cau 4.2: liet ke cac thong tin sinh vien gom ho ten sinh vien va tong so tin chi
-- ma sinh vien do da tich luy (chi tinh cac trang thai Completed), chi hien thi nhung sinh vien co tong so tin chi > 120
SELECT s.full_name,
       SUM(e.credits) AS total_credits
FROM enrollments e 
JOIN students s ON e.student_id = s.student_id
WHERE e.status = 'Completed'
GROUP BY s.student_id, s.full_name
HAVING SUM(e.credits) > 120;

-- cau 4.3: liet ke cac thong tin sinh vien gom student_id, full_name va gpa cua nhung sinh vien co diem trung binh (GPA) cao nhat
SELECT student_id, full_name, gpa
FROM students
WHERE gpa = (
     SELECT MAX(gpa)
     FROM students
     );
     
-- PHAN 5: INDEX & VIEW
-- cau 5.1: tao mot chi muc tren bang enrollments dua tren hai thong tin la trang thai hoc va so tin chi 
-- nham phuc vu viec toi uu truy van
CREATE INDEX idx_status_credits
ON enrollments(status, credits);
SHOW INDEX FROM enrollments;

-- cau 5.2: tao mot khung nhin(view) du lieu hien thi ho ten sinh vien, tong so mon hoc da dang ky,
-- va tong so tin chi ma sinh vien do da tich luy, trong do khong tinh cac mon bi huy(dropped)
CREATE VIEW vw_students_courses_enrollments AS
SELECT s.full_name,
       COUNT(c.course_id) AS total_course,
       SUM(e.credits) AS total_credits
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE e.status <> 'Dropped'
GROUP BY s.student_id, s.full_name;

-- PHAN 6: TRIGGER
-- cau 6.1: viet mot trigger sao cho khi trang thai cua mot ban ghi dang ky trong bang enrollments duoc cap nhat
-- sang gia tri Completed thi he thong tu dong them mot ban ghi moi vao ban academic_logs voi cac thong tin sau:
-- enrollment_id: ma ban ghi dang ky vua cap nhap
-- student_id: sinh vien phu trach ban ghi
-- note: 'course completed'
-- log_time: thoi gian hien tai cua he thong

DELIMITER $$ 
CREATE TRIGGER trg_enrollments_status_insert_academic_logs
AFTER UPDATE ON enrollments
FOR EACH ROW 
BEGIN
     IF NEW.status = 'Completed' THEN 
        INSERT INTO academic_logs ( 
             enrollment_id,
             student_id,
             note,
             log_time
             )
		VALUES ( 
             NEW.enrollment_id,
             NEW.student_id,
             'Course completed',
             CURRENT_TIMESTAMP
             );
	  END IF;
END$$
DELIMITER ; 

-- cau 6.2: viet mot trigger sao cho khi them moi mot ban ghi vao bang enrollments co trang thai
-- Completed thi he thong tu dong tang diem trung binh GPA cua sinh vien tuong ung trong bang students
-- them 0.1, nhung dam bao diem GPA khong vuot qua 4.0
DELIMITER $$
CREATE TRIGGER trg_enrollments_status_students_gpa
AFTER INSERT ON enrollments
FOR EACH ROW
BEGIN
	IF NEW.status = 'Completed' THEN
	UPDATE students
    SET gpa = LEAST(4.0, gpa + 0.1)
    WHERE students.student_id = NEW.student_id;
    END IF;
END $$
DELIMITER ;

-- PHAN 7: STORED PROCEDURE
-- cau1: viet mot stored procedure nhan vao ma sinh vien va tra ve mot thong bao ket qua, trong do:
-- neu tong so tin chi cua sinh vien > 100 thi tra ve 'Excellent progress'
-- neu bang 100 thi tra ve 'Target me'
-- neu nho hon 100 thi tra ve 'Normal progress'
DROP PROCEDURE IF EXISTS CheckStudentProgress;
DELIMITER $$
CREATE PROCEDURE CheckStudentProgress (
       IN p_student_id INT,
       OUT p_result VARCHAR(45)
       )
BEGIN
       DECLARE v_total_credits INT DEFAULT 0;
       SELECT SUM(credits) INTO v_total_credits
       FROM enrollments e
       WHERE e.student_id = p_student_id;
       IF v_total_credits > 100 THEN
           SET p_result = 'Excellent progress'; 
       ELSEIF v_total_credits = 100 THEN
           SET p_result = 'Target me';
	   ELSE
           SET p_result ='Normal progress';
       END IF;
END $$
DELIMITER ;
CALL CheckStudentProgress(1, @result);
SELECT @result;

-- cau 7.2: viet mot stored procedure de thuc hien viec chuyen nhuong quyen tham gia lop hoc
-- (doi sinh vien) cho mot ma dang ky、 gom cac buoc sau:
-- buoc 1: bat dau qua trinh xu ly(transaction)
-- buoc 2: cap nhat ma sinh vien moi cho ban ghi dang ky trong bang enrollments
-- buoc 3: ghi mot ban ghi moi vao bang academic_logs voi ghi chu 'Student reassigned'
-- buoc 4: neu toan bo qua trinh thanh cong thi hoan tat(Commit), neu xay ra loi o bat ky buoc nao thi
-- huy toan bo thao tac(Rollback).
