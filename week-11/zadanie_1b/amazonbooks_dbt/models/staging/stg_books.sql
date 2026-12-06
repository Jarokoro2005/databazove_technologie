WITH cleaned AS (
    SELECT source_row_id,
           UPPER(TRIM(isbn)) AS isbn,
           COALESCE(NULLIF(NULLIF({{ clean_text('title') }}, ''), '#NÁZOV?'), 'unknown') AS title,
           COALESCE(NULLIF({{ clean_text('author') }}, ''), 'unknown') AS author,
           CASE WHEN TRIM(release_year) ~ '^[0-9]{1,4}$' THEN
               CASE WHEN TRIM(release_year)::INT BETWEEN 1 AND EXTRACT(YEAR FROM CURRENT_DATE)::INT
                    THEN TRIM(release_year)::INT END
           END AS release_year,
           COALESCE(NULLIF({{ clean_text('publisher') }}, ''), 'unknown') AS publisher
    FROM {{ source('bronze', 'books') }}
), ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY isbn ORDER BY source_row_id) AS row_num
    FROM cleaned
)
SELECT isbn, title, author, release_year, publisher
FROM ranked
WHERE row_num = 1
