create database Musicdb;
use Musicdb;

-- 1. Genre and MediaType
CREATE TABLE Genre (
genre_id INT PRIMARY KEY,
name VARCHAR(120)
);
CREATE TABLE MediaType (
media_type_id INT PRIMARY KEY,
name VARCHAR(120)
);
-- 2. Employee
CREATE TABLE Employee (
employee_id INT PRIMARY KEY,
last_name VARCHAR(120),
first_name VARCHAR(120),
title VARCHAR(120),
reports_to INT,
levels VARCHAR(255),
birthdate DATE,
hire_date DATE,
address VARCHAR(255),
city VARCHAR(100),
state VARCHAR(100),
country VARCHAR(100),
postal_code VARCHAR(20),
phone VARCHAR(50),
fax VARCHAR(50),
email VARCHAR(100)
);
-- 3. Customer
CREATE TABLE Customer (
customer_id INT PRIMARY KEY,
first_name VARCHAR(120),
last_name VARCHAR(120),
company VARCHAR(120),
address VARCHAR(255),
city VARCHAR(100),
state VARCHAR(100),
country VARCHAR(100),
postal_code VARCHAR(20),
phone VARCHAR(50),
fax VARCHAR(50),
email VARCHAR(100),
support_rep_id INT,
FOREIGN KEY (support_rep_id) REFERENCES Employee(employee_id)
);
-- 4. Artist
CREATE TABLE Artist (
artist_id INT PRIMARY KEY,
name VARCHAR(120)
);
-- 5. Album
CREATE TABLE Album (
album_id INT PRIMARY KEY,
title VARCHAR(160),
artist_id INT,
FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
);
-- 6. Track
CREATE TABLE Track (
track_id INT PRIMARY KEY,
name VARCHAR(200),
album_id INT,
media_type_id INT,
genre_id INT,
composer VARCHAR(220),
milliseconds INT,
bytes INT,
unit_price DECIMAL(10,2),
FOREIGN KEY (album_id) REFERENCES Album(album_id),
FOREIGN KEY (media_type_id) REFERENCES MediaType(media_type_id),
FOREIGN KEY (genre_id) REFERENCES Genre(genre_id)
);
-- 7. Invoice
CREATE TABLE Invoice (
invoice_id INT PRIMARY KEY,
customer_id INT,
invoice_date DATE,
billing_address VARCHAR(255),
billing_city VARCHAR(100),
billing_state VARCHAR(100),
billing_country VARCHAR(100),
billing_postal_code VARCHAR(20),
total DECIMAL(10,2),
FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);
-- 8. InvoiceLine
CREATE TABLE InvoiceLine (
invoice_line_id INT PRIMARY KEY,
invoice_id INT,
track_id INT,
unit_price DECIMAL(10,2),
quantity INT,
FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
FOREIGN KEY (track_id) REFERENCES Track(track_id)
);
-- 9. Playlist
CREATE TABLE Playlist (
playlist_id INT PRIMARY KEY,
name VARCHAR(255)
);
-- 10. PlaylistTrack
CREATE TABLE PlaylistTrack (
playlist_id INT,
track_id INT,
PRIMARY KEY (playlist_id, track_id),
FOREIGN KEY (playlist_id) REFERENCES Playlist(playlist_id),
FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

-- 1. Who is the senior most employee based on job title?

SELECT *
FROM Employee
ORDER BY levels DESC
LIMIT 1;

-- 2. Which countries have the most Invoices?

SELECT billing_country,
       COUNT(*) AS total_invoices
FROM Invoice
GROUP BY billing_country
ORDER BY total_invoices DESC;

-- 3. What are the top 3 values of total invoice?

SELECT total
FROM Invoice
ORDER BY total DESC
LIMIT 3;

-- 4. Which city has the best customers?
-- City with highest sum of invoice totals

SELECT billing_city,
       SUM(total) AS total_invoice_amount
FROM Invoice
GROUP BY billing_city
ORDER BY total_invoice_amount DESC
LIMIT 1;

-- 5. Who is the best customer?
-- Customer who spent the most money

SELECT c.customer_id,
       c.first_name,
       c.last_name,
       SUM(i.total) AS total_spent
FROM Customer c
JOIN Invoice i
ON c.customer_id = i.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC
LIMIT 1;

-- 6. Email, first name, last name & Genre of all Rock Music listeners

SELECT DISTINCT c.email,
       c.first_name,
       c.last_name,
       g.name AS genre
FROM Customer c
JOIN Invoice i
ON c.customer_id = i.customer_id
JOIN InvoiceLine il
ON i.invoice_id = il.invoice_id
JOIN Track t
ON il.track_id = t.track_id
JOIN Genre g
ON t.genre_id = g.genre_id
WHERE g.name = 'Rock'
ORDER BY c.email;

-- 7. Top 10 artists who have written the most Rock music

SELECT ar.name AS artist_name,
       COUNT(t.track_id) AS total_rock_tracks
FROM Artist ar
JOIN Album al
ON ar.artist_id = al.artist_id
JOIN Track t
ON al.album_id = t.album_id
JOIN Genre g
ON t.genre_id = g.genre_id
WHERE g.name = 'Rock'
GROUP BY ar.artist_id, ar.name
ORDER BY total_rock_tracks DESC
LIMIT 10;

-- 8. Tracks longer than average song length

SELECT name,
       milliseconds
FROM Track
WHERE milliseconds > (
      SELECT AVG(milliseconds)
      FROM Track
)
ORDER BY milliseconds DESC;

-- 9. Amount spent by each customer on artists

SELECT c.first_name,
       c.last_name,
       ar.name AS artist_name,
       SUM(il.unit_price * il.quantity) AS total_spent
FROM Customer c
JOIN Invoice i
ON c.customer_id = i.customer_id
JOIN InvoiceLine il
ON i.invoice_id = il.invoice_id
JOIN Track t
ON il.track_id = t.track_id
JOIN Album al
ON t.album_id = al.album_id
JOIN Artist ar
ON al.artist_id = ar.artist_id
GROUP BY c.customer_id, ar.artist_id
ORDER BY total_spent DESC;

-- 10. Most popular music Genre for each country

WITH PopularGenre AS (
    SELECT i.billing_country AS country,
           g.name AS genre,
           COUNT(il.quantity) AS purchases,
           RANK() OVER(
               PARTITION BY i.billing_country
               ORDER BY COUNT(il.quantity) DESC
           ) AS ranking
    FROM Invoice i
    JOIN InvoiceLine il
    ON i.invoice_id = il.invoice_id
    JOIN Track t
    ON il.track_id = t.track_id
    JOIN Genre g
    ON t.genre_id = g.genre_id
    GROUP BY i.billing_country, g.name
)
SELECT country,
       genre,
       purchases
FROM PopularGenre
WHERE ranking = 1
ORDER BY country;

-- 11. Customer who spent the most on music for each country
-- If multiple customers have same highest amount, return all

WITH CustomerSpending AS (
    SELECT 
        i.billing_country AS country,
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(i.total) AS total_spent
    FROM Customer c
    JOIN Invoice i
    ON c.customer_id = i.customer_id
    GROUP BY 
        i.billing_country,
        c.customer_id,
        c.first_name,
        c.last_name
),

RankedCustomers AS (
    SELECT *,
           RANK() OVER (
               PARTITION BY country
               ORDER BY total_spent DESC
           ) AS ranking
    FROM CustomerSpending
)

SELECT 
    country,
    customer_id,
    first_name,
    last_name,
    total_spent
FROM RankedCustomers
WHERE ranking = 1
ORDER BY country;