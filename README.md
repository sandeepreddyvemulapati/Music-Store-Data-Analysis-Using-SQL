# Music Store Data Analysis using SQL

## Project Overview

This project focuses on analyzing a Music Store database using SQL queries.  
The database contains information about customers, invoices, artists, albums, tracks, playlists, genres, and employees.

The main objective of this project is to perform data analysis and answer business-related questions using SQL.

---

## Database Used

- MySQL Workbench
- CSV files imported into MySQL database

Database Name:

```sql
Musicdb
Tables Used
Genre
MediaType
Employee
Customer
Artist
Album
Track
Invoice
InvoiceLine
Playlist
PlaylistTrack
SQL Concepts Used
SELECT Statements
JOIN Operations
GROUP BY
ORDER BY
Aggregate Functions
Subqueries
Common Table Expressions (CTE)
Window Functions
RANK()
Foreign Keys
Primary Keys
Business Questions Solved
Basic Analysis
Senior most employee based on job title
Countries with the most invoices
Top 3 invoice totals
City with the highest revenue
Best customer based on total spending
Intermediate Analysis
Rock music listeners details
Top 10 rock artists
Tracks longer than average song duration
Amount spent by each customer on artists
Advanced Analysis
Most popular music genre for each country
Top customer by spending for each country
Sample Query
SELECT billing_country,
       COUNT(*) AS total_invoices
FROM Invoice
GROUP BY billing_country
ORDER BY total_invoices DESC;
Project Structure
Music-Store-Analysis/
│
├── README.md
├── music_store_schema.sql
├── queries.sql
├── csv_files/
└── screenshots/
Learning Outcomes

Through this project, I learned:

Database design
Data import using CSV files
SQL query writing
Data analysis using SQL
Working with relational databases
Handling foreign key constraints
Using CTEs and Window Functions
Author

Madhava Raju

Tools & Technologies
MySQL Workbench
SQL
CSV Dataset
GitHub
