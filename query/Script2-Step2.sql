CREATE OR REPLACE TABLE `your-project-id.youth_literacy.countries_below_regional_avg_2016` AS
WITH literacy_2016 AS (
  SELECT 
    c.region,
    c.country_code,
    c.short_name AS country_name,
    e.year AS data_year,
    e.value AS youth_literacy_rate_2016,
    ROUND(AVG(e.value) OVER(PARTITION BY c.region), 2) AS region_avg_literacy_rate_2016
  FROM `bigquery-public-data.world_bank_intl_education.international_education` e
  JOIN `bigquery-public-data.world_bank_intl_education.country_summary` c
    ON e.country_code = c.country_code
  WHERE e.indicator_code = 'SE.ADT.1524.LT.ZS'
    AND e.year = 2016
    AND c.region IS NOT NULL
)
SELECT 
  region,
  country_code,
  country_name,
  data_year,
  youth_literacy_rate_2016,
  region_avg_literacy_rate_2016,
  ROUND(region_avg_literacy_rate_2016 - youth_literacy_rate_2016, 2) AS gap_below_avg_pct,
  'Data pelaporan terakhir diperbarui pada tahun 2016' AS data_note
FROM literacy_2016
WHERE youth_literacy_rate_2016 < region_avg_literacy_rate_2016
ORDER BY region ASC, gap_below_avg_pct DESC;