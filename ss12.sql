CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

-- YÊU CẦU
-- Câu 1: Tạo View

CREATE VIEW ViewStudentBasic AS
SELECT 
    s.StudentID,
    s.FullName,
    d.DeptName
FROM Student s
JOIN Department d 
ON s.DeptID = d.DeptID;
-- Truy vấn toàn bộ dữ liệu từ View
SELECT * FROM ViewStudentBasic;

-- Câu 2: Tạo Regular Index
CREATE INDEX idxFullName
ON Student(FullName);

-- Câu 3: Tạo Stored Procedure
DELIMITER //
CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        s.Gender,
        s.BirthDate,
        d.DeptName
    FROM Student s
    JOIN Department d
        ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END //

DELIMITER ;
-- Gọi Procedure để kiểm tra
CALL GetStudentsIT();

-- =========================
-- Câu 4a: Tạo View đếm số sinh viên theo khoa
-- =========================
CREATE VIEW ViewStudentCountByDept AS
SELECT 
    d.DeptName,
    COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s
    ON d.DeptID = s.DeptID
GROUP BY d.DeptName;

-- Câu 4b: Hiển thị khoa có nhiều sinh viên nhất

SELECT *
FROM ViewStudentCountByDept
WHERE TotalStudents = (
    SELECT MAX(TotalStudents)
    FROM ViewStudentCountByDept
);



-- Câu 5
-- a: Tạo Stored Procedure
DELIMITER //

CREATE PROCEDURE GetTopScoreStudent(
    IN varCourseID VARCHAR(6)
)
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        c.CourseName,
        e.Score
    FROM Enrollment e
    JOIN Student s
        ON e.StudentID = s.StudentID
    JOIN Course c
        ON e.CourseID = c.CourseID
    WHERE e.CourseID = varCourseID
      AND e.Score = (
            SELECT MAX(Score)
            FROM Enrollment
            WHERE CourseID = varCourseID
      );
END //

DELIMITER ;

-- b: Gọi Procedure

CALL GetTopScoreStudent('C00001');

-- Câu 6a: Tạo VIEW có WITH CHECK OPTION
CREATE VIEW ViewITEnrollmentDB AS
SELECT 
    s.StudentID,
    s.FullName,
    d.DeptName,
    e.CourseID,
    e.Score
FROM Student s
JOIN Department d
    ON s.DeptID = d.DeptID
JOIN Enrollment e
    ON s.StudentID = e.StudentID
WHERE d.DeptID = 'IT'
  AND e.CourseID = 'C00001'
WITH CHECK OPTION;

-- Câu 6b: Tạo Stored Procedure

DELIMITER //

CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN
    -- Nếu điểm > 10 thì gán lại = 10
    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;

    -- Cập nhật điểm thông qua VIEW
    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;
END //

DELIMITER ;
