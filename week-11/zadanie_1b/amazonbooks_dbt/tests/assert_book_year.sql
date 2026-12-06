SELECT isbn, release_year
FROM {{ ref('stg_books') }}
WHERE release_year IS NOT NULL
  AND (release_year < 1 OR release_year > EXTRACT(YEAR FROM CURRENT_DATE))
