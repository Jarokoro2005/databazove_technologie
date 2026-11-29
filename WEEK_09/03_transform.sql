\set ON_ERROR_STOP ON
\encoding UTF8

BEGIN;

CREATE SCHEMA IF NOT EXISTS gold;

-- DIM_USER

CREATE TABLE IF NOT EXISTS gold.dim_user(
    user_id INT NOT NULL UNIQUE,
    gender CHAR(1) NOT NULL CHECK(gender in ('M', 'F')),
    zip_code VARCHAR(10),
    age_group VARCHAR(20) NOT NULL,
    occupation VARCHAR(50) NOT NULL
);

-- DIM_MOVIE

CREATE TABLE IF NOT EXISTS gold.dim_movie(
    movie_id INT NOT NULL UNIQUE,
    title VARCHAR(200) NOT NULL,
    release_year INT,
    genre_name VARCHAR(200) NOT NULL -- VŠETKY ŽÁNRE BUDÚ V JEDNOM RIADKU
);

-- DIM_DATE

CREATE TABLE IF NOT EXISTS gold.dim_date(
    date_id INT PRIMARY KEY,
    rated_at DATE NOT NULL UNIQUE,
    day INT NOT NULL,
    month INT NOT NULL,
    year INT NOT NULL,
    date_of_week INT NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    week INT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quartar INT NOT NULL
);

-- DIM_TIME

CREATE TABLE IF NOT EXISTS gold.dim_time(
    time_id INT PRIMARY KEY,
    rated_time TIME NOT NULL UNIQUE,
    hour INT NOT NULL,
    minute INT NOT NULL,
    second INT NOT NULL,
    time_of_day VARCHAR(10) NOT NULL
);

-- FACT_RATING

CREATE TABLE IF NOT EXISTS gold.fact_rating(
    rating_id INT PRIMARY KEY,
    user_id INT NOT NULL REFERENCES gold.dim_user(user_id),
    movie_id INT NOT NULL REFERENCES gold.dim_movie(movie_id),
    date_id INT NOT NULL REFERENCES gold.dim_date(date_id),
    time_id INT NOT NULL REFERENCES gold.dim_time(time_id),
    rating NUMERIC(2,1) NOT NULL CHECK(rating BETWEEN 1 AND 5),
    rating_count INT NOT NULL, -- POČET VŠETKÝCH HODNOTENÍ FILMU
    rating_percentage INT NOT NULL -- HODNOTENIE V PERCENTÁCH
);

-- INDEXY NA CUDZIE KĽÚČE PRETOŽE POSTGRE NEVYTVÁRA AUTOMATICKY

CREATE INDEX IF NOT EXISTS fact_rating_user_id_idx ON gold.fact_rating(user_id);
CREATE INDEX IF NOT EXISTS fact_rating_movie_id_idx ON gold.fact_rating(movie_id);
CREATE INDEX IF NOT EXISTS fact_rating_date_id_idx ON gold.fact_rating(date_id);
CREATE INDEX IF NOT EXISTS fact_rating_time_id_idx ON gold.fact_rating(time_id);

TRUNCATE gold.fact_rating,
gold.dim_user,
gold.dim_movie,
gold.dim_date,
gold.dim_time; -- gold.dim_time RESTART IDENTITY; V PRÍPADE AUTOINCREMENTU

-- DIM_USER
INSERT INTO
    gold.dim_user(
        user_id,
        gender,
        zip_code,
        age_group,
        occupation
    )
SELECT u.user_id, u.gender, u.zip_code, COALESCE(a.age_group_name, 'unknown'), COALESCE(o.occupation_name, 'unknown')
FROM silver.stg_users u
    LEFT JOIN silver.stg_age_groups a ON a.age_group_id = u.age
    LEFT JOIN silver.stg_occupations o ON o.occupation_id = u.occupation_id
ORDER BY u.user_id;

-- DIM_MOVIE

INSERT INTO
    gold.dim_movie(
        movie_id,
        title,
        release_year,
        genre_name
    )
SELECT m.movie_id, m.title, m.release_year, COALESCE(g.genre_name, 'unknown')
FROM silver.stg_movies m
    LEFT JOIN (
        SELECT gm.movie_id, STRING_AGG(
            g.genre_name, ', '
            ORDER BY g.genre_name
        ) AS genre_name
        FROM silver.stg_genres_movies gm
            JOIN silver.stg_genre g ON g.genre_id = gm.genre_id
        GROUP BY
            gm.movie_id
    ) g ON g.movie_id = m.movie_id
ORDER BY m.movie_id;

-- DIM_DATE: jeden riadok pre kazdy den, v ktorom vzniklo hodnotenie.
-- date_id ma format YYYYMMDD, date_of_week pouziva ISO: pondelok = 1.
-- Nazvy date_of_week a quartar su zachovane aj pre uz vytvorene tabulky.
INSERT INTO gold.dim_date (
    date_id, rated_at, day, month, year, date_of_week,
    day_name, week, month_name, quartar
)
SELECT
    TO_CHAR(d.rated_date, 'YYYYMMDD')::INT,
    d.rated_date,
    EXTRACT(DAY FROM d.rated_date)::INT,
    EXTRACT(MONTH FROM d.rated_date)::INT,
    EXTRACT(YEAR FROM d.rated_date)::INT,
    EXTRACT(ISODOW FROM d.rated_date)::INT,
    TO_CHAR(d.rated_date, 'FMDay'),
    EXTRACT(WEEK FROM d.rated_date)::INT,
    TO_CHAR(d.rated_date, 'FMMonth'),
    EXTRACT(QUARTER FROM d.rated_date)::INT
FROM (
    SELECT DISTINCT rated_at::DATE AS rated_date
    FROM silver.stg_ratings
) d
ORDER BY d.rated_date;

-- DIM_TIME: casy s presnostou na sekundy, time_id ma format HHMMSS.
-- Napriklad 01:02:03 ma kluc 10203; polnoc ma kluc 0.
INSERT INTO gold.dim_time (
    time_id, rated_time, hour, minute, second, time_of_day
)
SELECT
    TO_CHAR(t.rated_time, 'HH24MISS')::INT,
    t.rated_time,
    EXTRACT(HOUR FROM t.rated_time)::INT,
    EXTRACT(MINUTE FROM t.rated_time)::INT,
    EXTRACT(SECOND FROM t.rated_time)::INT,
    CASE
        WHEN EXTRACT(HOUR FROM t.rated_time) < 6 THEN 'night'
        WHEN EXTRACT(HOUR FROM t.rated_time) < 12 THEN 'morning'
        WHEN EXTRACT(HOUR FROM t.rated_time) < 18 THEN 'afternoon'
        ELSE 'evening'
    END
FROM (
    SELECT DISTINCT DATE_TRUNC('second', rated_at)::TIME AS rated_time
    FROM silver.stg_ratings
) t
ORDER BY t.rated_time;

-- FACT_RATING: jeden riadok pre kazde povodne hodnotenie.
-- rating_count je celkovy pocet hodnoteni daneho filmu v tomto importe.
-- rating_percentage premeni skalu 1 az 5 na 20 az 100 percent.
INSERT INTO gold.fact_rating (
    rating_id, user_id, movie_id, date_id, time_id,
    rating, rating_count, rating_percentage
)
SELECT
    r.rating_id,
    r.user_id,
    r.movie_id,
    TO_CHAR(r.rated_at, 'YYYYMMDD')::INT,
    TO_CHAR(r.rated_at, 'HH24MISS')::INT,
    r.rating,
    (COUNT(*) OVER (PARTITION BY r.movie_id))::INT,
    (r.rating / 5.0 * 100)::INT
FROM silver.stg_ratings r;

COMMIT;

-- Kontrola poctov po uspesnom dokonceni.
SELECT 'dim_user' AS tabulka, COUNT(*) AS pocet FROM gold.dim_user
UNION ALL
SELECT 'dim_movie', COUNT(*) FROM gold.dim_movie
UNION ALL
SELECT 'dim_date', COUNT(*) FROM gold.dim_date
UNION ALL
SELECT 'dim_time', COUNT(*) FROM gold.dim_time
UNION ALL
SELECT 'fact_rating', COUNT(*) FROM gold.fact_rating;
