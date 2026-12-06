{{ config(indexes=[{'columns': ['isbn'], 'unique': true}]) }}
SELECT isbn, title, author, release_year, publisher
FROM {{ ref('stg_books') }}
