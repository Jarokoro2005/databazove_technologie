{{ config(indexes=[{'columns': ['time_id'], 'unique': true}]) }}
SELECT DISTINCT TO_CHAR(rated_at, 'HH24MISS')::INT AS time_id,
       rated_at::TIME AS full_time,
       EXTRACT(HOUR FROM rated_at)::INT AS hour,
       EXTRACT(MINUTE FROM rated_at)::INT AS minute,
       EXTRACT(SECOND FROM rated_at)::INT AS second
FROM {{ ref('stg_ratings') }}
