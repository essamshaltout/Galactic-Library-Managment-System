DROP DATABASE library;
CREATE DATABASE library;
USE library;

CREATE TABLE planet (
	planet_id INT PRIMARY KEY,
    name VARCHAR(10) NOT NULL
);

CREATE TABLE branch (
	branch_id INT PRIMARY KEY,
    name VARCHAR(30) DEFAULT 'Undecided',
    planet_id INT,
    FOREIGN KEY (planet_id) REFERENCES planet(planet_id) ON DELETE CASCADE
);

CREATE TABLE librarian (
	librarian_id INT PRIMARY KEY,
    first_name VARCHAR(10),
    last_name VARCHAR(10),
    branch_id INT,
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id) ON DELETE SET NULL
);

CREATE TABLE book (
	book_id INT PRIMARY KEY,
    name VARCHAR(30),
    format VARCHAR(10),
    translated_from INT DEFAULT -1,
    branch_id INT,
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

CREATE TABLE author (
	author_id INT PRIMARY KEY,
    first_name VARCHAR(10),
    last_name VARCHAR(10)
);

CREATE TABLE author_book (
	author_id INT,
    book_id INT,
    PRIMARY KEY(author_id, book_id),
    FOREIGN KEY (author_id) REFERENCES author (author_id),
	FOREIGN KEY (book_id) REFERENCES book (book_id)
);

CREATE TABLE member (
	member_id INT PRIMARY KEY,
    first_name VARCHAR(10),
    last_name VARCHAR(10),
    card_number INT,
    branch_id INT
);

CREATE TABLE borrowing_record (
	member_id INT,
    book_id INT,
    start_date DATE,
    end_date DATE,
    PRIMARY KEY (member_id,book_id, start_date),
    FOREIGN KEY (member_id) REFERENCES member (member_id),
	FOREIGN KEY (book_id) REFERENCES book (book_id)
);


-- PLANETS
INSERT INTO planet (planet_id, name) VALUES
(1, 'Earth'),
(2, 'Mars'),
(3, 'Titan');

-- BRANCHES
INSERT INTO branch (branch_id, name, planet_id) VALUES
(1, 'Earth Central', 1),
(2, 'Mars Nexus', 2),
(3, 'Titan Vault', 3);

-- LIBRARIANS
INSERT INTO librarian (librarian_id, first_name, last_name, branch_id) VALUES
(1, 'Alice', 'Nova', 1),
(2, 'Bob', 'Xenon', 2),
(3, 'Clara', 'Void', 3),
(4, 'David', 'Quark', NULL);  -- Librarian currently not assigned

-- AUTHORS
INSERT INTO author (author_id, first_name, last_name) VALUES
(1, 'Isaac', 'Asimov'),
(2, 'Arthur', 'Clarke'),
(3, 'Frank', 'Herbert'),
(4, 'Jane', 'Star');

-- BOOKS
INSERT INTO book (book_id, name, format, translated_from,branch_id) VALUES
(1, 'Foundation', 'Print', -1,2),
(2, '2001 Odyssey', 'Digital', -1,3),
(3, 'Dune', 'Print', -1,1),
(4, 'Dune - Martian Ed.', 'Holo', 3,2), -- translation of book 3
(5, 'Stars Beyond', 'VR', -1,3);

-- AUTHOR_BOOK (M:N RELATIONSHIP)
INSERT INTO author_book (author_id, book_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(3, 4),
(4, 5);

-- MEMBERS
INSERT INTO member (member_id, first_name, last_name, card_number, branch_id) VALUES
(1, 'Eli', 'Stone', 1001,1),
(2, 'Zara', 'Nebula', 1002,2),
(3, 'Milo', 'Vega', 1003,3);

-- BORROWING RECORDS
INSERT INTO borrowing_record (member_id, book_id, start_date, end_date) VALUES
(1, 1, '2025-07-01', '2025-07-10'),
(1, 2, '2025-07-12', '2025-07-22'),
(2, 3, '2025-08-01', '2025-08-10'),
(2, 4, '2025-08-02', '2025-08-12'),
(3, 5, '2025-08-05', '2025-08-15');



-- Queries

SELECT first_name as Forename, last_name as Surname
FROM member
WHERE branch_id IN (
SELECT branch.branch_id
FROM branch
WHERE branch.name = 'Titan Vault'
);

-- Find members who borrowed from either Mars or Titan libraries.
SELECT member.first_name as Forename, member.last_name as Surname
FROM member
WHERE member_id IN (
	SELECT borrowing_record.member_id
	FROM borrowing_record
	WHERE book_id IN (
		SELECT book.book_id
		FROM book
		WHERE book.branch_id IN (
			SELECT branch_id
			FROM branch
			WHERE branch.name LIKE '%Mars%' OR branch.name LIKE '%Titan%'
		)
	)
);

SELECT planet.name
FROM planet
JOIN branch
on planet.planet_id = branch.planet_id;

-- Get all books that are translations and list the original book name too

SELECT b2.name AS Original, b1.name AS Translation
FROM book b1
JOIN book b2
ON b1.translated_from = b2.book_id;

-- List all members along with the names of the books they have borrowed

SELECT member.first_name as Forename, member.last_name as Surname, book.name as Book
FROM borrowing_record
JOIN member
ON member.member_id = borrowing_record.member_id
JOIN book
ON book.book_id = borrowing_record.book_id;


-- Find names of all librarians and members combining them in a single list.

SELECT librarian.first_name as Forename, librarian.last_name as Surname
FROM librarian
UNION
SELECT member.first_name as Forename, member.last_name as Surname
FROM member;

-- Find members who have borrowed both 'Dune' and 'Dune - Martian Ed.'

SELECT member.first_name as Forename, member.last_name as Surname
FROM member
WHERE member.member_id IN (
	SELECT borrowing_record.member_id
    FROM borrowing_record
    WHERE borrowing_record.book_id IN (
		SELECT book.book_id
        FROM book
        WHERE book.name = 'Dune'
	)
AND member.member_id IN (
	SELECT borrowing_record.member_id
    FROM borrowing_record
    WHERE borrowing_record.book_id IN (
		SELECT book.book_id
        FROM book
        WHERE book.name = 'Dune - Martian Ed.'
	)
)
);

-- List all books ordered by format alphabetically and then by name descending.

SELECT book.name
FROM book
ORDER BY format ASC, name DESC;

-- Count how many books each branch holds

SELECT branch.name AS 'Branch Name', COUNT(branch.branch_id) AS 'Number of Books'
FROM book
JOIN branch
ON branch.branch_id = book.branch_id
GROUP BY branch.branch_id;

-- Find members whose last names start with 'N'

SELECT member.first_name as Forename, member.last_name as Surname
FROM member
WHERE member.last_name LIKE 'N%';

-- For each member, show the total number of days they have borrowed books (sum of all durations).

SELECT m.first_name as Forename, m.last_name as Surname, SUM(end_date - start_date) as 'Number of Days'
FROM borrowing_record b
JOIN member m
ON m.member_id = b.member_id
GROUP BY m.member_id;

-- Find authors who have written books currently located on Mars

SELECT author.first_name, author.last_name
FROM author
WHERE author_id IN (
	SELECT author_book.author_id
    FROM author_book
    WHERE author_book.book_id IN (
		SELECT book.book_id
        FROM book
        WHERE book.branch_id IN (
			SELECT branch.branch_id
            FROM branch
            WHERE branch.planet_id IN (
				SELECT planet.planet_id
                FROM planet
                WHERE planet.name = 'Mars'
			)
		)
	)
);

-- List all books and their authors, ordered by book name

SELECT b.name, a.first_name as Forename, a.last_name as Surname
FROM author_book ab
JOIN book b
ON ab.book_id = b.book_id
JOIN author a
ON ab.author_id = a.author_id
ORDER BY b.book_id;