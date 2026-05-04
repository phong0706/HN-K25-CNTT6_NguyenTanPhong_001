CREATE DATABASE IF NOT EXISTS phongmsvs1_db;
USE phongmsvs1_db;   -- NGÀY NỘP 4/5/2026 9:11 AM

CREATE TABLE Books(
book_id varchar(5) primary key,
title varchar(150) not null unique,
author varchar(100),
category varchar(50),
price decimal(10, 2),
status varchar(20),
published_year int not null
);

CREATE TABLE Members(
member_id varchar(5) primary key,
full_name varchar(100) not null,
email varchar(100) not null unique,
phone varchar(15) not null,
membership_type varchar(50) not null
);

CREATE TABLE Loans(
loan_id int auto_increment primary key,
book_id varchar(5) not null,
member_id varchar(5) not null,
loan_date date,
return_date date,
foreign key (book_id) references Books(book_id),
foreign key(member_id) references Members(member_id)
);

CREATE TABLE Fines(
fine_id INT auto_increment primary key,
loan_id int not null,
fine_amount decimal(10, 2) not null,
fine_reason varchar(255) not null,
foreign key (loan_id) references Loans(loan_id)
);

INSERT INTO Books(book_id, title, author, category, price, status, published_year)
values
('B01', 'Đất rừng phương Nam', 'Đoàn Giỏi', 'Tiểu thuyết', 120000.00, 'Available', 2020),
('B02', 'Lập trình Python', 'Nguyễn Anh', 'Công nghệ', 250000.00, 'Borrowed', 2022),
('B03', 'Kỹ thuật lập trình C', 'Lê Nam', 'Công nghệ', 180000.00, 'Available', 2021),
('B04', 'Số đỏ', 'Vũ Trọng Phụng', 'Tiểu thuyết', 85000.00, 'Borrowed', 2019),
('B05', 'Tư duy logic', 'Phạm Minh', 'Kỹ năng', 150000.00, 'Available', 2023);

INSERT INTO Members(member_id, full_name, email, phone, membership_type)
values
('M01', 'Trần Văn An', 'an.tv@gmail.com', '0912345678', 'Student'),
('M02', 'Nguyễn Thị Bình', 'binh.nt@gmail.com', '0987654321', 'Teacher'),
('M03', 'Nguyễn Minh Hiếu', 'hieu.nm@gmail.com', '0911223344', 'Student'),
('M04', 'Phạm Bảo Ngọc', 'ngoc.pb@gmail.com', '0922334455', 'Guest'),
('M05', 'Lê Hồng Anh', 'anh.lh@gmail.com', '0933445566', 'Student');

INSERT INTO Loans(loan_id, book_id, member_id, loan_date, return_date)
values
(1, 'B02', 'M01', '2025-11-10', '2025-11-20'),
(2, 'B04', 'M03', '2025-11-12', NULL ),
(3, 'B01', 'M02', '2025-11-15', '2025-11-25'),
(4, 'B02', 'M05', '2025-12-01', NULL ),
(5, 'B03', 'M01', '2025-12-05', '2025-12-15'),
(6, 'B05', 'M03', '2025-12-10', NULL );

INSERT INTO Fines(fine_id, loan_id, fine_amount, fine_reason)
values
(1, 1, 15000.00, 'Quá hạn 5 ngày'),
(2, 3, 5000.00, 'Làm rách trang sách'),
(3, 5, 20000.00, 'Quá hạn 7 ngày');

UPDATE Members
SET membership_type = 'Teacher'
WHERE member_id = 'M01';

UPDATE Books
SET price = price *1.05
WHERE category = 'Công nghệ';

select *from Books;

SET SQL_SAFE_UPDATES = 0;

DELETE FROM Fines
WHERE fine_amount < 10000.00;

select*from Fines;

UPDATE Books
SET status ='Lost'
WHERE published_year < 2020;

select *from Books;

UPDATE Loans
SET return_date = GETDATE()
WHERE member_id = 'M01'
  AND return_date IS NULL;

select *from Loans;

SELECT book_id, title, author, category, price, status
FROM Books
WHERE price between 100000 and 500000;

SELECT full_name, email 
FROM Members
WHERE full_name LIKE 'Nguyễn %';

SELECT title, author, price
FROM Books
ORDER BY price DESC;

SELECT title, published_year, author
FROM Books
ORDER BY published_year DESC
LIMIT 3;

SELECT 
loan_id,
book_id,
member_id,
loan_date,
return_date
FROM Loans
WHERE loan_date BETWEEN '2025-11-01' AND '2025-11-30';

SELECT 
book_id,
title,
author,
category,
price,
status
FROM Books
WHERE title LIKE 'L%' OR title LIKE '%n';

SELECT loan_id, book_id, member_id, loan_date, return_date
FROM Loans
WHERE loan_date BETWEEN '2025-11-01' AND '2025-12-15';

SELECT member_id, full_name, phone
FROM Members
ORDER BY full_name ASC;

SELECT 
    l.loan_id, 
    m.full_name, 
    b.title, 
    l.loan_date
FROM Loans l
JOIN Members m ON l.member_id = m.member_id
JOIN Books b ON l.book_id = b.book_id
WHERE m.membership_type = 'Student';


SELECT 
    category AS 'Thể loại', 
    COUNT(*) AS 'Số lượng sách'
FROM Books
GROUP BY category
ORDER BY COUNT(*) DESC;

SELECT 
    m.member_id, 
    m.full_name, 
    COUNT(l.loan_id) AS total_loans
FROM 
    Members m
LEFT JOIN 
    Loans l ON m.member_id = l.member_id
GROUP BY 
    m.member_id, m.full_name;

SELECT book_id, title, author
FROM Books
WHERE book_id NOT IN (SELECT DISTINCT book_id FROM Loans);

SELECT 
    m.full_name, 
    SUM(f.fine_amount) AS total_fine
FROM 
    Members m
JOIN 
    Loans l ON m.member_id = l.member_id
JOIN 
    Fines f ON l.loan_id = f.loan_id
GROUP BY 
    m.member_id, m.full_name;

SELECT M.full_name
FROM Members M
JOIN Loans L ON M.member_id = L.member_id
GROUP BY M.member_id, M.full_name
HAVING COUNT(DISTINCT L.book_id) >= 2;

SELECT 
    M.full_name, 
    B.title, 
    B.price
FROM 
    Members M
JOIN 
    Loans L ON M.member_id = L.member_id
JOIN 
    Books B ON L.book_id = B.book_id
WHERE 
    B.price = (SELECT MAX(price) FROM Books)
LIMIT 1;

SELECT DISTINCT 
    b.book_id, 
    b.title, 
    b.author, 
    b.category, 
    b.price, 
    b.status, 
    b.published_year
FROM 
    Books b
JOIN 
    Loans l ON b.book_id = l.book_id
WHERE 
    b.category = 'Tiểu thuyết';
