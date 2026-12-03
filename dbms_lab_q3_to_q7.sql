-- ============================================================================
-- Question 3: Sailors Database
-- ============================================================================

CREATE DATABASE sailors_db;
USE sailors_db;

CREATE TABLE SAILORS (
    sid INT PRIMARY KEY,
    sname VARCHAR(30) NOT NULL,
    rating INT,
    age INT
);

CREATE TABLE BOAT (
    bid INT PRIMARY KEY,
    bname VARCHAR(30) NOT NULL,
    color VARCHAR(20)
);

CREATE TABLE RESERVES (
    sid INT,
    bid INT,
    rdate DATE,
    PRIMARY KEY (sid, bid, rdate),
    FOREIGN KEY (sid) REFERENCES SAILORS(sid),
    FOREIGN KEY (bid) REFERENCES BOAT(bid)
);

INSERT INTO SAILORS VALUES
(22, 'Albert', 7, 45), (29, 'Brutus', 1, 42), (31, 'Lubber', 8, 55), (32, 'Andy', 8, 25),
(58, 'Rusty', 10, 40), (64, 'Horatio', 7, 35), (71, 'Zorba', 10, 60);

INSERT INTO BOAT VALUES
(101, 'Interlake', 'blue'), (102, 'Interlake', 'red'), (103, 'Clipper', 'green'),
(104, 'Marine', 'red'), (105, 'Storm Rider', 'white');

INSERT INTO RESERVES VALUES
(22, 101, '2024-10-10'), (22, 103, '2024-10-11'), (29, 103, '2024-09-08'), (29, 105, '2024-09-09'),
(31, 103, '2024-11-12'), (31, 104, '2024-11-13'), (32, 104, '2024-10-01'),
(58, 101, '2024-10-05'), (58, 102, '2024-10-06'), (58, 103, '2024-10-07'),
(58, 104, '2024-10-08'), (58, 105, '2024-10-09'), (64, 102, '2024-09-20'),
(71, 103, '2024-08-15');

-- Q1: Colours of boats reserved by Albert
SELECT DISTINCT b.color
FROM SAILORS s
JOIN RESERVES r ON s.sid = r.sid
JOIN BOAT b ON r.bid = b.bid
WHERE s.sname = 'Albert';

-- Q2: Sailor ids with rating >= 8 OR who reserved boat 103
SELECT sid FROM SAILORS WHERE rating >= 8
UNION
SELECT sid FROM RESERVES WHERE bid = 103;

-- Q3: Sailors who have NOT reserved a boat whose name contains 'storm'
SELECT sname
FROM SAILORS
WHERE sid NOT IN (
    SELECT r.sid
    FROM RESERVES r
    JOIN BOAT b ON r.bid = b.bid
    WHERE b.bname LIKE '%storm%'
)
ORDER BY sname ASC;

-- Q4: Sailors who have reserved all boats
SELECT s.sname
FROM SAILORS s
WHERE NOT EXISTS (
    SELECT b.bid FROM BOAT b
    WHERE NOT EXISTS (
        SELECT 1 FROM RESERVES r
        WHERE r.sid = s.sid AND r.bid = b.bid
    )
);

-- Q5: Name and age of the oldest sailor
SELECT sname, age
FROM SAILORS
WHERE age = (SELECT MAX(age) FROM SAILORS);

-- Q6: Boats reserved by at least 5 sailors aged >= 40, with average age
SELECT r.bid, AVG(s.age) AS avg_age
FROM RESERVES r
JOIN SAILORS s ON r.sid = s.sid
WHERE s.age >= 40
GROUP BY r.bid
HAVING COUNT(DISTINCT r.sid) >= 5;

-- Q7: View of boat names and colours reserved by a sailor with a specific rating
CREATE VIEW boats_reserved_by_rating AS
SELECT DISTINCT s.rating, b.bname, b.color
FROM SAILORS s
JOIN RESERVES r ON s.sid = r.sid
JOIN BOAT b ON r.bid = b.bid;

SELECT bname, color FROM boats_reserved_by_rating WHERE rating = 10;

-- Q8: Trigger to prevent deleting a boat that has active reservations
DELIMITER //
CREATE TRIGGER trg_no_delete_reserved_boat
BEFORE DELETE ON BOAT
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM RESERVES WHERE bid = OLD.bid) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete boat: it has active reservations';
    END IF;
END//
DELIMITER ;


-- ============================================================================
-- Question 4: Insurance Database
-- ============================================================================

CREATE DATABASE insurance_db;
USE insurance_db;

CREATE TABLE PERSON (
    driver_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(30) NOT NULL,
    address VARCHAR(60)
);

CREATE TABLE CAR (
    regno VARCHAR(15) PRIMARY KEY,
    model VARCHAR(30),
    year INT
);

CREATE TABLE ACCIDENT (
    report_number INT PRIMARY KEY,
    acc_date DATE,
    location VARCHAR(40)
);

CREATE TABLE OWNS (
    driver_id VARCHAR(10),
    regno VARCHAR(15),
    PRIMARY KEY (driver_id, regno),
    FOREIGN KEY (driver_id) REFERENCES PERSON(driver_id) ON DELETE CASCADE,
    FOREIGN KEY (regno) REFERENCES CAR(regno) ON DELETE CASCADE
);

CREATE TABLE PARTICIPATED (
    driver_id VARCHAR(10),
    regno VARCHAR(15),
    report_number INT,
    damage_amount INT,
    PRIMARY KEY (driver_id, regno, report_number),
    FOREIGN KEY (driver_id) REFERENCES PERSON(driver_id) ON DELETE CASCADE,
    FOREIGN KEY (regno) REFERENCES CAR(regno) ON DELETE CASCADE,
    FOREIGN KEY (report_number) REFERENCES ACCIDENT(report_number) ON DELETE CASCADE
);

INSERT INTO PERSON VALUES
('D01', 'Smith', 'Jayanagar, Bengaluru'), ('D02', 'Rahul', 'VV Mohalla, Mysuru'),
('D03', 'Anita', 'Kodialbail, Mangaluru'), ('D04', 'John', 'Vidyanagar, Hubli'),
('D05', 'Meena', 'T Nagar, Chennai');

INSERT INTO CAR VALUES
('KA09MA1234', 'Mazda', 2019), ('KA01AB1111', 'Honda City', 2020),
('KA05CD2222', 'Swift', 2018), ('KA03EF3333', 'Hyundai i20', 2021),
('KA19GH4444', 'Innova', 2017);

INSERT INTO ACCIDENT VALUES
(1001, '2021-03-12', 'Bengaluru'), (1002, '2021-07-21', 'Mysuru'),
(1003, '2021-11-05', 'Mangaluru'), (1004, '2022-01-15', 'Hubli'),
(1005, '2022-06-30', 'Bengaluru');

INSERT INTO OWNS VALUES
('D01', 'KA09MA1234'), ('D01', 'KA01AB1111'), ('D02', 'KA05CD2222'),
('D03', 'KA03EF3333'), ('D04', 'KA19GH4444');

INSERT INTO PARTICIPATED VALUES
('D01', 'KA09MA1234', 1001, 25000), ('D01', 'KA01AB1111', 1002, 12000),
('D02', 'KA05CD2222', 1002, 30000), ('D03', 'KA03EF3333', 1003, 8000),
('D04', 'KA19GH4444', 1004, 45000), ('D01', 'KA09MA1234', 1005, 15000);

-- Q1: Number of people who owned cars involved in accidents in 2021
SELECT COUNT(DISTINCT o.driver_id) AS total_people
FROM OWNS o
JOIN PARTICIPATED p ON o.regno = p.regno
JOIN ACCIDENT a ON p.report_number = a.report_number
WHERE YEAR(a.acc_date) = 2021;

-- Q2: Number of accidents in which Smith's cars were involved
SELECT COUNT(DISTINCT p.report_number) AS accidents
FROM PARTICIPATED p
JOIN OWNS o ON p.regno = o.regno
JOIN PERSON pe ON o.driver_id = pe.driver_id
WHERE pe.name = 'Smith';

-- Q3: Add a new accident
INSERT INTO ACCIDENT VALUES (1006, '2024-05-10', 'Mysuru');
INSERT INTO PARTICIPATED VALUES ('D02', 'KA05CD2222', 1006, 20000);

-- Q4: Delete the Mazda belonging to Smith
DELETE FROM CAR
WHERE model = 'Mazda'
AND regno IN (
    SELECT o.regno
    FROM OWNS o
    JOIN PERSON p ON o.driver_id = p.driver_id
    WHERE p.name = 'Smith'
);

-- Q5: Update damage amount for car KA09MA1234 in accident report 1001
UPDATE PARTICIPATED
SET damage_amount = 35000
WHERE regno = 'KA09MA1234' AND report_number = 1001;

-- Q6: View of models and year of cars involved in accidents
CREATE VIEW accident_cars AS
SELECT DISTINCT c.model, c.year
FROM CAR c
JOIN PARTICIPATED p ON c.regno = p.regno;

SELECT * FROM accident_cars;

-- Q7: Trigger preventing a driver from participating in more than 3 accidents in a year
DELIMITER //
CREATE TRIGGER trg_max_3_accidents
BEFORE INSERT ON PARTICIPATED
FOR EACH ROW
BEGIN
    DECLARE cnt INT;
    DECLARE yr INT;

    SELECT YEAR(acc_date) INTO yr
    FROM ACCIDENT
    WHERE report_number = NEW.report_number;

    SELECT COUNT(*) INTO cnt
    FROM PARTICIPATED p
    JOIN ACCIDENT a ON p.report_number = a.report_number
    WHERE p.driver_id = NEW.driver_id AND YEAR(a.acc_date) = yr;

    IF cnt >= 3 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Driver cannot participate in more than 3 accidents in a year';
    END IF;
END//
DELIMITER ;


-- ============================================================================
-- Question 5: Order Processing Database
-- ============================================================================

CREATE DATABASE order_db;
USE order_db;

CREATE TABLE CUSTOMER (
    cust_no INT PRIMARY KEY,
    cname VARCHAR(30) NOT NULL,
    city VARCHAR(30)
);

CREATE TABLE ORDERS (
    order_no INT PRIMARY KEY,
    odate DATE,
    cust_no INT,
    order_amt INT DEFAULT 0,
    FOREIGN KEY (cust_no) REFERENCES CUSTOMER(cust_no) ON DELETE CASCADE
);

CREATE TABLE ITEM (
    item_no INT PRIMARY KEY,
    unitprice INT
);

CREATE TABLE ORDER_ITEM (
    order_no INT,
    item_no INT,
    qty INT,
    PRIMARY KEY (order_no, item_no),
    FOREIGN KEY (order_no) REFERENCES ORDERS(order_no) ON DELETE CASCADE,
    FOREIGN KEY (item_no) REFERENCES ITEM(item_no)
);

CREATE TABLE WAREHOUSE (
    warehouse_no INT PRIMARY KEY,
    city VARCHAR(30)
);

CREATE TABLE SHIPMENT (
    order_no INT,
    warehouse_no INT,
    ship_date DATE,
    PRIMARY KEY (order_no, warehouse_no),
    FOREIGN KEY (order_no) REFERENCES ORDERS(order_no) ON DELETE CASCADE,
    FOREIGN KEY (warehouse_no) REFERENCES WAREHOUSE(warehouse_no)
);

-- Q6: Trigger that updates order_amt from qty and unitprice
DELIMITER //
CREATE TRIGGER trg_update_order_amt
AFTER INSERT ON ORDER_ITEM
FOR EACH ROW
BEGIN
    UPDATE ORDERS
    SET order_amt = (
        SELECT SUM(oi.qty * i.unitprice)
        FROM ORDER_ITEM oi
        JOIN ITEM i ON oi.item_no = i.item_no
        WHERE oi.order_no = NEW.order_no
    )
    WHERE order_no = NEW.order_no;
END//
DELIMITER ;

INSERT INTO CUSTOMER VALUES
(1, 'Kumar', 'Bengaluru'), (2, 'Ravi', 'Mysuru'), (3, 'Anita', 'Mangaluru'),
(4, 'Suresh', 'Hubli'), (5, 'Meena', 'Chennai');

INSERT INTO ITEM VALUES
(101, 50), (102, 120), (103, 75), (104, 200), (105, 30);

INSERT INTO ORDERS (order_no, odate, cust_no) VALUES
(11, '2024-01-10', 1), (12, '2024-01-15', 2), (13, '2024-02-01', 1),
(14, '2024-02-10', 3), (15, '2024-03-05', 4);

INSERT INTO ORDER_ITEM VALUES
(11, 101, 2), (11, 102, 1), (12, 103, 4), (13, 104, 1), (13, 105, 3),
(14, 101, 5), (15, 102, 2), (15, 103, 1);

INSERT INTO WAREHOUSE VALUES
(1, 'Bengaluru'), (2, 'Mysuru'), (3, 'Mangaluru'), (4, 'Hubli'), (5, 'Chennai');

INSERT INTO SHIPMENT VALUES
(11, 2, '2024-01-12'), (12, 2, '2024-01-18'), (13, 1, '2024-02-03'),
(14, 5, '2024-02-12'), (15, 3, '2024-03-07');

SELECT * FROM ORDERS;

-- Q1: Order# and ship date for orders shipped from warehouse W2
SELECT order_no, ship_date
FROM SHIPMENT
WHERE warehouse_no = 2;

-- Q2: Warehouse info from which Kumar was supplied his orders
SELECT s.order_no, w.warehouse_no, w.city
FROM CUSTOMER c
JOIN ORDERS o ON c.cust_no = o.cust_no
JOIN SHIPMENT s ON o.order_no = s.order_no
JOIN WAREHOUSE w ON s.warehouse_no = w.warehouse_no
WHERE c.cname = 'Kumar';

-- Q3: Cname, number of orders, and average order amount
SELECT c.cname, COUNT(o.order_no) AS no_of_orders, AVG(o.order_amt) AS avg_order_amt
FROM CUSTOMER c
JOIN ORDERS o ON c.cust_no = o.cust_no
GROUP BY c.cust_no, c.cname;

-- Q4: Delete all orders of Kumar
DELETE FROM ORDERS
WHERE cust_no IN (SELECT cust_no FROM CUSTOMER WHERE cname = 'Kumar');

-- Q5: Item with the maximum unit price
SELECT *
FROM ITEM
WHERE unitprice = (SELECT MAX(unitprice) FROM ITEM);

-- Q7: View of order id and shipment date for orders shipped from warehouse 5
CREATE VIEW orders_from_warehouse5 AS
SELECT order_no AS orderID, ship_date
FROM SHIPMENT
WHERE warehouse_no = 5;

SELECT * FROM orders_from_warehouse5;


-- ============================================================================
-- Question 6: Student Enrollment and Book Adoption Database
-- ============================================================================

CREATE DATABASE student_db;
USE student_db;

CREATE TABLE STUDENT (
    regno VARCHAR(10) PRIMARY KEY,
    name VARCHAR(30) NOT NULL,
    major VARCHAR(20),
    bdate DATE
);

CREATE TABLE COURSE (
    course_no INT PRIMARY KEY,
    cname VARCHAR(30) NOT NULL,
    dept VARCHAR(20)
);

CREATE TABLE ENROLL (
    regno VARCHAR(10),
    course_no INT,
    sem INT,
    marks INT,
    PRIMARY KEY (regno, course_no, sem),
    FOREIGN KEY (regno) REFERENCES STUDENT(regno) ON DELETE CASCADE,
    FOREIGN KEY (course_no) REFERENCES COURSE(course_no) ON DELETE CASCADE
);

CREATE TABLE TEXT (
    book_isbn INT PRIMARY KEY,
    book_title VARCHAR(60) NOT NULL,
    publisher VARCHAR(30),
    author VARCHAR(30)
);

CREATE TABLE BOOK_ADOPTION (
    course_no INT,
    sem INT,
    book_isbn INT,
    PRIMARY KEY (course_no, sem, book_isbn),
    FOREIGN KEY (course_no) REFERENCES COURSE(course_no) ON DELETE CASCADE,
    FOREIGN KEY (book_isbn) REFERENCES TEXT(book_isbn) ON DELETE CASCADE
);

INSERT INTO STUDENT VALUES
('S101', 'Asha', 'CS', '2003-05-14'), ('S102', 'Bharath', 'CS', '2002-11-02'),
('S103', 'Chitra', 'ECE', '2003-01-23'), ('S104', 'Deepak', 'ISE', '2002-08-17'),
('S105', 'Esha', 'CS', '2003-03-09');

INSERT INTO COURSE VALUES
(1, 'DBMS', 'CS'), (2, 'DSA', 'CS'), (3, 'OS', 'CS'), (4, 'Signals', 'ECE'),
(5, 'Calculus', 'MATH');

INSERT INTO TEXT VALUES
(5001, 'Fundamentals of Database Systems', 'Pearson', 'Elmasri'),
(5002, 'Database System Concepts', 'McGraw-Hill', 'Silberschatz'),
(5003, 'Database Management Systems', 'McGraw-Hill', 'Ramakrishnan'),
(5004, 'Data Structures Using C', 'Pearson', 'Tanenbaum'),
(5005, 'Operating System Concepts', 'Wiley', 'Galvin'),
(5006, 'Signals and Systems', 'Pearson', 'Oppenheim');

INSERT INTO BOOK_ADOPTION VALUES
(1, 5, 5001), (1, 5, 5002), (1, 5, 5003), (2, 3, 5004), (3, 4, 5005),
(4, 4, 5006), (5, 2, 5004);

INSERT INTO ENROLL VALUES
('S101', 1, 5, 78), ('S102', 1, 5, 85), ('S104', 1, 5, 85), ('S103', 4, 4, 62),
('S105', 2, 3, 35), ('S101', 2, 3, 66);

-- Q1: Add a new textbook and make it adopted by a department
INSERT INTO TEXT VALUES (5007, 'Introduction to Algorithms', 'MIT Press', 'Cormen');
INSERT INTO BOOK_ADOPTION VALUES (2, 3, 5007);

-- Q2: Textbooks of CS courses using more than two books in alphabetical order
SELECT c.course_no, t.book_isbn, t.book_title
FROM COURSE c
JOIN BOOK_ADOPTION b ON c.course_no = b.course_no
JOIN TEXT t ON b.book_isbn = t.book_isbn
WHERE c.dept = 'CS'
AND c.course_no IN (
    SELECT course_no
    FROM BOOK_ADOPTION
    GROUP BY course_no
    HAVING COUNT(*) > 2
)
ORDER BY t.book_title;

-- Q3: Departments whose adopted books are all from a specific publisher
SELECT c.dept
FROM COURSE c
JOIN BOOK_ADOPTION b ON c.course_no = b.course_no
JOIN TEXT t ON b.book_isbn = t.book_isbn
GROUP BY c.dept
HAVING COUNT(DISTINCT t.publisher) = 1 AND MIN(t.publisher) = 'Pearson';

-- Q4: Students with maximum marks in DBMS
SELECT s.regno, s.name, e.marks
FROM STUDENT s
JOIN ENROLL e ON s.regno = e.regno
JOIN COURSE c ON e.course_no = c.course_no
WHERE c.cname = 'DBMS'
AND e.marks = (
    SELECT MAX(e2.marks)
    FROM ENROLL e2
    JOIN COURSE c2 ON e2.course_no = c2.course_no
    WHERE c2.cname = 'DBMS'
);

-- Q5: View of all courses opted by each student with marks
CREATE VIEW student_courses AS
SELECT s.regno, s.name, c.course_no, c.cname, e.sem, e.marks
FROM STUDENT s
JOIN ENROLL e ON s.regno = e.regno
JOIN COURSE c ON e.course_no = c.course_no;

SELECT * FROM student_courses WHERE regno = 'S101';

-- Q6: Trigger blocking enrollment if marks prerequisite is less than 40
DELIMITER //
CREATE TRIGGER trg_marks_prerequisite
BEFORE INSERT ON ENROLL
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM ENROLL
        WHERE regno = NEW.regno AND sem < NEW.sem AND marks < 40
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot enroll: marks prerequisite (minimum 40) not met';
    END IF;
END//
DELIMITER ;


-- ============================================================================
-- Question 7: Company Database
-- ============================================================================

CREATE DATABASE company_db;
USE company_db;

CREATE TABLE EMPLOYEE (
    SSN VARCHAR(10) PRIMARY KEY,
    Name VARCHAR(40) NOT NULL,
    Address VARCHAR(60),
    Sex CHAR(1),
    Salary INT,
    SuperSSN VARCHAR(10),
    DNo INT
);

CREATE TABLE DEPARTMENT (
    DNo INT PRIMARY KEY,
    DName VARCHAR(30) NOT NULL,
    MgrSSN VARCHAR(10),
    MgrStartDate DATE
);

ALTER TABLE EMPLOYEE
ADD FOREIGN KEY (SuperSSN) REFERENCES EMPLOYEE(SSN),
ADD FOREIGN KEY (DNo) REFERENCES DEPARTMENT(DNo);

ALTER TABLE DEPARTMENT
ADD FOREIGN KEY (MgrSSN) REFERENCES EMPLOYEE(SSN);

CREATE TABLE DLOCATION (
    DNo INT,
    DLoc VARCHAR(30),
    PRIMARY KEY (DNo, DLoc),
    FOREIGN KEY (DNo) REFERENCES DEPARTMENT(DNo)
);

CREATE TABLE PROJECT (
    PNo INT PRIMARY KEY,
    PName VARCHAR(30) NOT NULL,
    PLocation VARCHAR(30),
    DNo INT,
    FOREIGN KEY (DNo) REFERENCES DEPARTMENT(DNo)
);

CREATE TABLE WORKS_ON (
    SSN VARCHAR(10),
    PNo INT,
    Hours DECIMAL(5,1),
    PRIMARY KEY (SSN, PNo),
    FOREIGN KEY (SSN) REFERENCES EMPLOYEE(SSN),
    FOREIGN KEY (PNo) REFERENCES PROJECT(PNo)
);

INSERT INTO DEPARTMENT (DNo, DName) VALUES
(1, 'Accounts'), (2, 'HR'), (3, 'IT'), (4, 'Sales'), (5, 'Research');

INSERT INTO EMPLOYEE VALUES
('E01', 'James Scott', 'Mysuru', 'M', 700000, NULL, 1),
('E02', 'Anita Rao', 'Bengaluru', 'F', 650000, 'E01', 1),
('E03', 'Ravi Kumar', 'Mangaluru', 'M', 800000, NULL, 5),
('E04', 'Meena Iyer', 'Chennai', 'F', 620000, 'E03', 5),
('E05', 'Suresh Nair', 'Kochi', 'M', 550000, 'E03', 5),
('E06', 'Priya Shetty', 'Udupi', 'F', 720000, 'E03', 5),
('E07', 'Arjun Bhat', 'Hubli', 'M', 480000, 'E03', 5),
('E08', 'Kavya Hegde', 'Mysuru', 'F', 900000, 'E03', 5),
('E09', 'Rahul Scott', 'Bengaluru', 'M', 500000, 'E03', 3),
('E10', 'Nisha Pai', 'Mysuru', 'F', 450000, 'E03', 2),
('E11', 'Karan Shah', 'Mumbai', 'M', 520000, 'E03', 4);

UPDATE DEPARTMENT SET MgrSSN = 'E01', MgrStartDate = '2015-04-01' WHERE DNo = 1;
UPDATE DEPARTMENT SET MgrSSN = 'E10', MgrStartDate = '2018-06-15' WHERE DNo = 2;
UPDATE DEPARTMENT SET MgrSSN = 'E09', MgrStartDate = '2019-01-10' WHERE DNo = 3;
UPDATE DEPARTMENT SET MgrSSN = 'E11', MgrStartDate = '2017-09-20' WHERE DNo = 4;
UPDATE DEPARTMENT SET MgrSSN = 'E03', MgrStartDate = '2016-02-01' WHERE DNo = 5;

INSERT INTO DLOCATION VALUES
(1, 'Bengaluru'), (2, 'Mysuru'), (3, 'Bengaluru'), (4, 'Mumbai'), (5, 'Mangaluru'),
(5, 'Mysuru');

INSERT INTO PROJECT VALUES
(101, 'IoT', 'Bengaluru', 5), (102, 'Payroll', 'Bengaluru', 1),
(103, 'WebPortal', 'Mysuru', 3), (104, 'Recruit', 'Mysuru', 2),
(105, 'CRM', 'Mumbai', 4), (106, 'AI Vision', 'Mangaluru', 5);

INSERT INTO WORKS_ON VALUES
('E03', 101, 20), ('E03', 106, 15), ('E04', 101, 30), ('E04', 106, 10), ('E05', 101, 25),
('E06', 101, 12), ('E08', 106, 20), ('E09', 103, 40), ('E01', 102, 35), ('E02', 102, 40),
('E10', 104, 30), ('E11', 105, 32);

-- Q1: Projects involving an employee named Scott as worker or manager
SELECT DISTINCT p.PNo
FROM PROJECT p
WHERE p.PNo IN (
    SELECT w.PNo
    FROM WORKS_ON w
    JOIN EMPLOYEE e ON w.SSN = e.SSN
    WHERE e.Name LIKE '% Scott'
)
OR p.DNo IN (
    SELECT d.DNo
    FROM DEPARTMENT d
    JOIN EMPLOYEE e ON d.MgrSSN = e.SSN
    WHERE e.Name LIKE '% Scott'
);

-- Q2: Resulting salaries after a 10 percent raise for employees working on the IoT project
SELECT e.SSN, e.Name, e.Salary AS old_salary, e.Salary * 1.10 AS new_salary
FROM EMPLOYEE e
JOIN WORKS_ON w ON e.SSN = w.SSN
JOIN PROJECT p ON w.PNo = p.PNo
WHERE p.PName = 'IoT';

-- Q3: Sum, max, min, and average salary of the Accounts department
SELECT SUM(e.Salary) AS total_salary, MAX(e.Salary) AS max_salary,
       MIN(e.Salary) AS min_salary, AVG(e.Salary) AS avg_salary
FROM EMPLOYEE e
JOIN DEPARTMENT d ON e.DNo = d.DNo
WHERE d.DName = 'Accounts';

-- Q4: Employees who work on all projects controlled by department 5
SELECT e.Name
FROM EMPLOYEE e
WHERE NOT EXISTS (
    SELECT p.PNo FROM PROJECT p
    WHERE p.DNo = 5
    AND NOT EXISTS (
        SELECT 1 FROM WORKS_ON w
        WHERE w.SSN = e.SSN AND w.PNo = p.PNo
    )
);

-- Q5: Departments with more than five employees and count earning above Rs. 6,00,000
SELECT DNo, COUNT(*) AS emp_above_6_lakh
FROM EMPLOYEE
WHERE Salary > 600000
AND DNo IN (SELECT DNo FROM EMPLOYEE GROUP BY DNo HAVING COUNT(*) > 5)
GROUP BY DNo;

-- Q6: View of employee name, department name, and location
CREATE VIEW emp_dept_location AS
SELECT e.Name, d.DName, l.DLoc
FROM EMPLOYEE e
JOIN DEPARTMENT d ON e.DNo = d.DNo
JOIN DLOCATION l ON d.DNo = l.DNo;

SELECT * FROM emp_dept_location;

-- Q7: Trigger preventing deletion of a project that an employee is working on
DELIMITER //
CREATE TRIGGER trg_no_delete_active_project
BEFORE DELETE ON PROJECT
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM WORKS_ON WHERE PNo = OLD.PNo) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete project: employees are working on it';
    END IF;
END//
DELIMITER ;
