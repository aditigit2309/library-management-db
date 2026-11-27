2)CREATE TABLE
CREATE TABLE authors (
    author_id SERIAL PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    country   VARCHAR(50)
);

CREATE TABLE books (
    book_id          SERIAL PRIMARY KEY,
    title            VARCHAR(200) NOT NULL,
    isbn             VARCHAR(20) NOT NULL UNIQUE,
    published_year   INTEGER CHECK (published_year > 0),
    total_copies     INTEGER NOT NULL CHECK (total_copies >= 0),
    available_copies INTEGER NOT NULL CHECK (available_copies >= 0),
    CHECK (available_copies <= total_copies)
);

CREATE TABLE members (
    member_id SERIAL PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    email     VARCHAR(100) NOT NULL UNIQUE,
    join_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE book_authors (
    book_id   INTEGER NOT NULL REFERENCES books(book_id)     ON DELETE CASCADE,
    author_id INTEGER NOT NULL REFERENCES authors(author_id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, author_id)
);

CREATE TABLE borrowings (
    borrowing_id SERIAL PRIMARY KEY,
    member_id    INTEGER NOT NULL REFERENCES members(member_id),
    book_id      INTEGER NOT NULL REFERENCES books(book_id),
    borrow_date  DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date     DATE NOT NULL,
    return_date  DATE,
    CHECK (due_date >= borrow_date)
);
3)INSERT
INSERT INTO authors (name, country) VALUES
('Humayun Ahmed', 'Bangladesh'),
('Rabindranath Tagore', 'India'),
('J.K. Rowling', 'UK'),
('George Orwell', 'UK'),
('Agatha Christie', 'UK');

INSERT INTO books (title, isbn, published_year, total_copies, available_copies) VALUES
('Himu', 'ISBN-001', 1993, 3, 3),
('Gitanjali', 'ISBN-002', 1910, 2, 2),
('Harry Potter 1', 'ISBN-003', 1997, 5, 5),
('1984', 'ISBN-004', 1949, 4, 4),
('Murder on the Orient Express', 'ISBN-005', 1934, 2, 2);

INSERT INTO members (name, email, join_date) VALUES
('Rahim', 'rahim@mail.com', '2026-11-03'),
('Karim', 'karim@mail.com', '2026-11-03'),
('Sumi',  'sumi@mail.com',  '2026-11-03'),
('Tania', 'tania@mail.com', '2026-11-03'),
('Arif',  'arif@mail.com',  '2026-11-03');

INSERT INTO book_authors (book_id, author_id) VALUES
(1, 1), (2, 2), (3, 3), (4, 4), (5, 5);

INSERT INTO borrowings (member_id, book_id, borrow_date, due_date, return_date) VALUES
(1, 1, '2026-09-01', '2026-09-15', NULL),
(2, 3, '2026-10-01', '2026-10-15', '2026-10-10'),
(1, 3, '2026-10-20', '2026-11-03', NULL),
(3, 4, '2026-10-25', '2026-11-08', NULL),
(2, 1, '2026-08-01', '2026-08-15', '2026-08-12'),
(4, 2, '2026-11-03', '2026-11-17', NULL),
(2, 1, '2026-11-08', '2026-11-22', NULL);
4)Queries
A)Books by a given author
SELECT b.title
FROM books b
JOIN book_authors ba ON ba.book_id = b.book_id
JOIN authors a       ON a.author_id = ba.author_id
WHERE a.name = 'George Orwell';

B) overdue
SELECT m.member_id, m.name, b.title, br.due_date
FROM borrowings br
JOIN members m ON m.member_id = br.member_id
JOIN books b   ON b.book_id   = br.book_id
WHERE br.return_date IS NULL
  AND br.due_date < CURRENT_DATE;
C)Top 3 
SELECT b.title, COUNT(*) AS times_borrowed
FROM borrowings br
JOIN books b ON b.book_id = br.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC
LIMIT 3;
D)Borrow
SELECT m.member_id, m.name
FROM members m
LEFT JOIN borrowings br ON br.member_id = m.member_id
WHERE br.borrowing_id IS NULL;

5)Transaction: “Borrow a book”
sql
BEGIN;
UPDATE books
SET available_copies = available_copies - 1
WHERE book_id = 5 AND available_copies > 0;
INSERT INTO borrowings (member_id, book_id, borrow_date, due_date)
VALUES (5, 5, CURRENT_DATE, CURRENT_DATE + INTERVAL '14 days');
COMMIT;
FOR CHECKING
SELECT book_id, title, available_copies FROM books WHERE book_id = 5;
6)Optimize: Index + EXPLAIN ANALYZE
i) Index (before) 
DROP INDEX IF EXISTS idx_borrowings_member_open; 
EXPLAIN ANALYZE 
SELECT * FROM borrowings WHERE member_id = 3 AND return_date IS NULL;
 ii) Index CREATE
CREATE INDEX idx_borrowings_member_open ON borrowings (member_id) WHERE return_date IS NULL; 
ANALYZE borrowings;
iii) Index (after)
 EXPLAIN ANALYZE 
SELECT * FROM borrowings WHERE member_id = 3 AND return_date IS NULL;
INSERT INTO borrowings (member_id, book_id, borrow_date, due_date, return_date)
SELECT (random()*4 + 1)::int, (random()*4 + 1)::int,
       DATE '2026-01-01', DATE '2026-01-15', DATE '2026-01-14'
FROM generate_series(1, 20);
ANALYZE borrowings;
7) Python script
import os
import psycopg2
from dotenv import load_dotenv
load_dotenv()
conn = psycopg2.connect(
    host=os.getenv("DB_HOST", "localhost"),
    dbname=os.getenv("DB_NAME", "library"),
    user=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    port=os.getenv("DB_PORT", 5432),
)
author_name = input("Author name: ")
query = """
    SELECT b.title
    FROM books b
    JOIN book_authors ba ON ba.book_id = b.book_id
    JOIN authors a       ON a.author_id = ba.author_id
    WHERE a.name = %s;
"""
try:
    with conn, conn.cursor() as cur:
        cur.execute(query, (author_name,))
        rows = cur.fetchall()
        if rows:
            for (title,) in rows:
                print(title)
        else:
            print("No books found.")
finally:
    conn.close()