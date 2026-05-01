SET SQL_SAFE_UPDATES = 0;
DROP DATABASE IF EXISTS edu_pro;
CREATE DATABASE edu_pro;

USE edu_pro;

CREATE TABLE teachers(
    id int primary key auto_increment,
    full_name varchar(100) not null,
    salary decimal(15,2) not null
);

CREATE TABLE courses(
    id int primary key auto_increment,
    course_name varchar(100) not null,
    teacher_id int, -- Cho phép NULL vì có khóa chưa phân công
    credits int not null,
    tuition_fee decimal(15,2) not null,
    FOREIGN KEY(teacher_id) REFERENCES teachers(id)
);

CREATE TABLE students(
    id int primary key auto_increment,
    full_name varchar(100) not null,
    date_of_birth date not null,
    gender varchar(10) not null CHECK(gender IN ('Male', 'Female', 'Other'))
);

CREATE TABLE enrollments(
    id int primary key auto_increment,
    student_id int not null,
    course_id int not null,
    date date not null,
    score decimal(4,2), -- Cho phép NULL vì có thể chưa thi
    FOREIGN KEY(student_id) REFERENCES students(id),
    FOREIGN KEY(course_id) REFERENCES courses(id)
);

-- 3 giảng viên
INSERT INTO teachers (full_name, salary) VALUES
('Nguyen Van A', 15000000),
('Tran Thi B', 16000000),
('Le Van C', 14000000);

-- 6 khóa học: 1 khóa học chưa phân công giảng viên
INSERT INTO courses (course_name, teacher_id, credits, tuition_fee) VALUES
('IT Fundamentals', 1, 3, 3000000),
('Advanced IT Programming', 1, 4, 4000000),
('Database Systems', 2, 3, 3500000),
('English Communication', 3, 2, 2000000),
('Marketing Basics', 3, 3, 3000000),
('AI Introduction', NULL, 4, 5000000); -- Chưa có giảng viên

-- 10 sinh viên
INSERT INTO students (full_name, date_of_birth, gender) VALUES
('Pham Van D', '2005-01-15', 'Male'),
('Vu Thi E', '2004-05-20', 'Female'),
('Dao Van F', '2005-08-10', 'Male'),
('Le Thi G', '2003-12-05', 'Female'),
('Nguyen Van H', '2005-03-25', 'Male'),
('Tran Thi I', '2004-07-30', 'Female'),
('Bui Van J', '2005-11-11', 'Male'),
('Hoang Thi K', '2003-09-09', 'Female'),
('Ngo Van L', '2004-02-14', 'Male'),
('Phan Thi M', '2005-06-18', 'Female');

-- 15 lượt đăng ký: 2 lượt đăng ký không có điểm vì sinh viên chưa thi
INSERT INTO enrollments (student_id, course_id, date, score) VALUES
(1, 1, '2026-01-10', 8.5),
(1, 2, '2026-01-10', 7.0),
(2, 3, '2026-01-11', 9.0),
(3, 4, '2026-01-12', 6.5),
(4, 5, '2026-01-13', 8.0),
(5, 1, '2026-01-14', 7.5),
(6, 2, '2026-01-15', 8.5),
(7, 3, '2026-01-16', 9.5),
(8, 4, '2026-01-17', 7.0),
(9, 5, '2026-01-18', 8.0),
(10, 1, '2026-01-19', 6.0),
(2, 4, '2026-01-20', 8.5),
(3, 5, '2026-01-21', 7.5),
(4, 1, '2026-04-20', NULL), -- Chưa thi, không có điểm
(5, 2, '2026-04-21', NULL); -- Chưa thi, không có điểm

-- Các giảng viên môn 'IT' vừa được duyệt tăng lương cơ bản thêm 10%.
UPDATE teachers 
SET salary = salary * 1.10 
WHERE id IN (
    SELECT teacher_id 
    FROM courses 
    WHERE course_name LIKE '%IT%' AND teacher_id IS NOT NULL
);


-- In ra danh sách tất cả Khóa học kèm theo tên giảng viên dạy khóa đó. Đảm bảo khóa học chưa có giảng viên vẫn phải xuất hiện trong báo cáo. 
SELECT c.course_name AS Ten_Khoa_Hoc, t.full_name AS Ten_Giang_Vien
FROM courses c
LEFT JOIN teachers t ON c.teacher_id = t.id;

-- Tìm danh sách sinh viên sinh năm 2005.
SELECT * 
FROM students 
WHERE YEAR(date_of_birth) = 2005;

-- In ra bảng điểm của riêng môn "Lập trình Web" (Gồm: Tên SV, Mã SV, Điểm thi). Sắp xếp điểm từ cao xuống thấp.
SELECT s.full_name AS Ten_SV, s.id AS Ma_SV, e.score AS Diem_Thi
FROM students s
JOIN enrollments e ON s.id = e.student_id
JOIN courses c ON e.course_id = c.id
WHERE c.course_name = 'Lập trình Web'
ORDER BY e.score DESC;

-- In ra 1 báo cáo tổng hợp toàn trung tâm gồm: Tên Sinh Viên, Tên Khóa Học, và Tên Giảng Viên phụ trách khóa đó. 
SELECT s.full_name AS Ten_Sinh_Vien, c.course_name AS Ten_Khoa_Hoc, t.full_name AS Ten_Giang_Vien
FROM students s
JOIN enrollments e ON s.id = e.student_id
JOIN courses c ON e.course_id = c.id
LEFT JOIN teachers t ON c.teacher_id = t.id;