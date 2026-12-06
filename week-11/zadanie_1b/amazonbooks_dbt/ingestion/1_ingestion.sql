\set ON_ERROR_STOP on
-- Spustat z korena projektu, po: python ingestion/prepare_books.py
-- Script obnovi iba zdrojove tabulky v databaze amazonbooks_dbt.
SELECT current_database() = 'amazonbooks_dbt' AS correct_database \gset
\if :correct_database
\else
  \echo 'CHYBA: Pripojte sa k databaze amazonbooks_dbt.'
  \quit 1
\endif

BEGIN;
CREATE SCHEMA IF NOT EXISTS bronze;
CREATE TABLE IF NOT EXISTS bronze.occupations (
    occupation_id TEXT, occupation_name TEXT
);
CREATE TABLE IF NOT EXISTS bronze.education_levels (
    education_id TEXT, education_name TEXT
);
CREATE TABLE IF NOT EXISTS bronze.users (
    user_id TEXT, first_name TEXT, last_name TEXT, age TEXT,
    gender TEXT, occupation_id TEXT, education_id TEXT
);
CREATE TABLE IF NOT EXISTS bronze.books (
    source_row_id BIGINT GENERATED ALWAYS AS IDENTITY,
    isbn TEXT, title TEXT, author TEXT, release_year TEXT, publisher TEXT
);
CREATE TABLE IF NOT EXISTS bronze.ratings (
    rating_id BIGINT GENERATED ALWAYS AS IDENTITY,
    isbn TEXT, user_id TEXT, rating TEXT, rated_at TEXT
);
TRUNCATE bronze.occupations, bronze.education_levels, bronze.users,
         bronze.books, bronze.ratings RESTART IDENTITY;
\copy bronze.occupations (occupation_id, occupation_name) FROM 'ingestion/data/occupations.csv' WITH (FORMAT CSV, HEADER true, ENCODING 'UTF8');
\copy bronze.education_levels (education_id, education_name) FROM 'ingestion/data/education_levels.csv' WITH (FORMAT CSV, HEADER true, ENCODING 'UTF8');
\copy bronze.users (user_id, first_name, last_name, age, gender, occupation_id, education_id) FROM 'ingestion/data/users.csv' WITH (FORMAT CSV, HEADER true, ENCODING 'UTF8');
\copy bronze.books (isbn, title, author, release_year, publisher) FROM 'ingestion/prepared/books.csv' WITH (FORMAT CSV, HEADER true, ENCODING 'UTF8');
\copy bronze.ratings (isbn, user_id, rating, rated_at) FROM 'ingestion/data/ratings.csv' WITH (FORMAT CSV, HEADER true, ENCODING 'UTF8');
COMMIT;
SELECT 'occupations' AS source_table, COUNT(*) AS row_count FROM bronze.occupations
UNION ALL SELECT 'education_levels', COUNT(*) FROM bronze.education_levels
UNION ALL SELECT 'users', COUNT(*) FROM bronze.users
UNION ALL SELECT 'books', COUNT(*) FROM bronze.books
UNION ALL SELECT 'ratings', COUNT(*) FROM bronze.ratings;
