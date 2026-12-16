 CREATE OR REPLACE TABLE `your-project-id.youth_literacy.dm_avg_youth_literacy_region` AS
WITH base_data AS (
  SELECT 
    c.region,
    e.country_code,
    e.country_name,
    e.year,
    e.value AS youth_literacy_rate
  FROM `bigquery-public-data.world_bank_intl_education.international_education` e
  JOIN `bigquery-public-data.world_bank_intl_education.country_summary` c
    ON e.country_code = c.country_code
  WHERE e.indicator_code = 'SE.ADT.1524.LT.ZS'
    AND e.year BETWEEN 2010 AND 2020
    AND c.region IS NOT NULL
)
SELECT 
  region,
  ROUND(AVG(youth_literacy_rate), 2) AS avg_youth_literacy_rate_pct,
  COUNT(DISTINCT country_code) AS total_countries_observed,
  COUNT(youth_literacy_rate) AS total_observations
FROM base_data
GROUP BY region
ORDER BY avg_youth_literacy_rate_pct DESC;