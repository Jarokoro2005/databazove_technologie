SELECT age_group, avg_rating
FROM dbt_reporting.rpt_ratings_by_age_group
ORDER BY CASE
    WHEN age_group = 'Under 18' THEN 0
    WHEN age_group ~ '^[0-9]+' THEN SUBSTRING(age_group FROM '^[0-9]+')::INT
    ELSE 999
END, age_group;
