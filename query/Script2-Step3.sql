CREATE OR REPLACE TABLE `your-project-id.youth_literacy.dm_youth_literacy_analysis` AS
WITH raw_literacy AS (
  SELECT 
    c.country_code,
    c.short_name AS country_name,
    c.region,
    c.income_group,
    e.year,
    e.value AS youth_literacy_rate
  FROM `bigquery-public-data.world_bank_intl_education.international_education` e
  JOIN `bigquery-public-data.world_bank_intl_education.country_summary` c
    ON e.country_code = c.country_code
  WHERE e.indicator_code = 'SE.ADT.1524.LT.ZS'
    AND e.year BETWEEN 2010 AND 2020
    AND c.region IS NOT NULL
),
regional_stats AS (
  SELECT 
    country_code,
    country_name,
    region,
    income_group,
    year,
    youth_literacy_rate,
    ROUND(AVG(youth_literacy_rate) OVER(PARTITION BY region, year), 2) AS regional_avg_year,
    ROUND(AVG(youth_literacy_rate) OVER(PARTITION BY region), 2) AS regional_avg_decade
  FROM raw_literacy
)
SELECT 
  country_code,
  country_name,
  region,
  income_group,
  year,
  youth_literacy_rate,
  regional_avg_year,
  regional_avg_decade,
  CASE 
    WHEN youth_literacy_rate < regional_avg_year THEN TRUE 
    ELSE FALSE 
  END AS is_below_regional_avg,
  ROUND(youth_literacy_rate - regional_avg_year, 2) AS variance_from_regional_avg
FROM regional_stats;