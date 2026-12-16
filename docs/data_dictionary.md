# Data Dictionary | Youth Literacy Rate Analysis

## 1. Document Purpose

This document defines the source fields, derived fields, metric logic, and interpretation rules used in the Youth Literacy Rate Analysis project.

The project uses the World Bank public BigQuery dataset `bigquery-public-data.world_bank_intl_education` and focuses on indicator `SE.ADT.1524.LT.ZS`.

## 2. Source Tables

### 2.1 `international_education`

Contains country-level education indicator observations over time.

| Field | Role | Description |
|---|---|---|
| `country_code` | Join key | Country or economy code used to link the observation to country metadata. |
| `year` | Time dimension | Calendar year associated with the observation. |
| `indicator_code` | Indicator filter | World Bank indicator identifier. The analysis filters to `SE.ADT.1524.LT.ZS`. |
| `value` | Measure | Numeric value of the selected indicator, expressed as a percentage. |

The analysis uses `value` as the youth literacy rate and filters the year range to 2010–2020 for the decade analysis.

### 2.2 `country_summary`

Provides country-level descriptive metadata.

| Field | Role | Description |
|---|---|---|
| `country_code` | Join key | Country code used to join to `international_education`. |
| `short_name` | Descriptive attribute | Short country or economy name used in output. |
| `region` | Grouping attribute | World Bank regional classification. Rows with a null region are excluded from the analysis. |
| `income_group` | Descriptive attribute | World Bank income-group classification included in the analytical data mart. |

## 3. Indicator Definition

| Attribute | Definition |
|---|---|
| Indicator code | `SE.ADT.1524.LT.ZS` |
| Indicator name | Literacy rate, youth total (% of people ages 15–24) |
| Population group | People aged 15–24 |
| Unit | Percent (%) |
| Valid conceptual range | 0–100 |
| Analysis period | 2010–2020 for decade-level analysis and data mart |
| Benchmark comparison year | 2016 in the submitted below-average country analysis |

**Important:** The 2016 benchmark is distinct from the 2010–2020 analysis period. It was used because the submitted source extract did not provide a 2020 observation for the selected comparison.

## 4. Output A — Regional Summary

The regional summary groups available observations by `region` for years 2010–2020.

| Output field | Data type (conceptual) | Definition | Calculation |
|---|---|---|---|
| `region` | STRING | World Bank region name. | Source metadata from `country_summary.region`. |
| `avg_youth_literacy_rate_pct` | NUMERIC | Average youth literacy rate for available observations in the region. | `ROUND(AVG(youth_literacy_rate), 2)` grouped by region. |
| `total_countries_observed` | INTEGER | Number of distinct countries represented in the regional period extract. | `COUNT(DISTINCT country_code)`. |
| `total_observations` | INTEGER | Number of non-null youth literacy values in the regional period extract. | `COUNT(youth_literacy_rate)`. |

### Interpretation

The average is computed over available country-year observations. It is not a population-weighted average and may give more influence to countries with more reported years. `total_countries_observed` and `total_observations` should be read together to understand coverage.

## 5. Output B — Countries Below Regional Average (2016)

This output compares each country's 2016 youth literacy rate with the average of available 2016 observations in the same region.

| Output field | Data type (conceptual) | Definition |
|---|---|---|
| `region` | STRING | World Bank region of the country. |
| `country_code` | STRING | Country or economy code. |
| `country_name` | STRING | Country name from `country_summary.short_name`. |
| `data_year` | INTEGER | Benchmark year; 2016 in the submitted analysis. |
| `youth_literacy_rate_2016` | NUMERIC | Country's observed youth literacy rate for 2016. |
| `region_avg_literacy_rate_2016` | NUMERIC | Average 2016 youth literacy rate among available observations in the same region. |
| `gap_below_avg_pct` | NUMERIC | Difference between regional average and country rate, in percentage points. |
| `data_note` | STRING | Text note explaining the benchmark-year limitation in the submitted output. |

### Calculation

```sql
gap_below_avg_pct =
  region_avg_literacy_rate_2016 - youth_literacy_rate_2016
```

Only countries satisfying:

```sql
youth_literacy_rate_2016 < region_avg_literacy_rate_2016
```

are included.

A positive gap indicates that the country is below its regional benchmark. A small positive gap should not be interpreted in the same way as a large gap; always consider the country's absolute literacy rate as well.

## 6. Output C — Country-Year Analytical Data Mart

The submitted data mart contains one available country-year observation for the selected indicator in the extract. Its reported output has 259 rows.

| Output field | Data type (conceptual) | Definition | Origin / logic |
|---|---|---|---|
| `country_code` | STRING | Country or economy code. | `international_education.country_code`. |
| `country_name` | STRING | Country or economy display name. | `country_summary.short_name`. |
| `region` | STRING | World Bank region. | `country_summary.region`. |
| `income_group` | STRING | World Bank income classification. | `country_summary.income_group`. |
| `year` | INTEGER | Observation year. | `international_education.year`. |
| `youth_literacy_rate` | NUMERIC | Youth literacy rate for ages 15–24 (%). | `international_education.value`. |
| `regional_avg_year` | NUMERIC | Average youth literacy rate for the same region and year. | `AVG(youth_literacy_rate) OVER (PARTITION BY region, year)`, rounded to 2 decimals. |
| `regional_avg_decade` | NUMERIC | Average youth literacy rate for the region across all available country-year records in the selected period. | `AVG(youth_literacy_rate) OVER (PARTITION BY region)`, rounded to 2 decimals. |
| `is_below_regional_avg` | BOOLEAN | Indicates whether the country rate is below the same-year regional average. | `TRUE` when `youth_literacy_rate < regional_avg_year`; otherwise `FALSE`. |
| `variance_from_regional_avg` | NUMERIC | Country rate minus same-year regional average, in percentage points. | `ROUND(youth_literacy_rate - regional_avg_year, 2)`. |

### Grain

The intended grain is one available observation per country and year for the selected indicator. The source extract should be checked for duplicate country-year-indicator combinations before relying on this grain.

### Metric interpretation

- `regional_avg_year` is the preferred benchmark for comparing countries in the same year.
- `regional_avg_decade` provides a broader period-level reference but can be affected by uneven reporting across countries and years.
- `variance_from_regional_avg` is signed: negative values indicate below-average performance; positive values indicate above-average performance.
- `is_below_regional_avg` is based on the same-year regional average, not the decade-level average.

## 7. Reported Analytical Results

### 7.1 Regional summary, 2010–2020

| Region | Average (%) | Countries observed | Observations |
|---|---:|---:|---:|
| Europe & Central Asia | 99.58 | 26 | 49 |
| Latin America & Caribbean | 97.95 | 22 | 72 |
| East Asia & Pacific | 97.08 | 16 | 29 |
| Middle East & North Africa | 96.05 | 13 | 39 |
| South Asia | 78.43 | 8 | 13 |
| Sub-Saharan Africa | 74.38 | 37 | 57 |

### 7.2 Selected below-average countries, 2016

| Region | Country | Country rate (%) | Regional average (%) | Gap (pp) |
|---|---|---:|---:|---:|
| Sub-Saharan Africa | Chad | 30.79 | 57.89 | 27.10 |
| East Asia & Pacific | Myanmar | 84.75 | 96.04 | 11.29 |
| Latin America & Caribbean | Honduras | 96.13 | 98.21 | 2.08 |
| Middle East & North Africa | Oman | 98.70 | 99.04 | 0.34 |
| Europe & Central Asia | Spain | 99.62 | 99.82 | 0.20 |
| Europe & Central Asia | Serbia | 99.72 | 99.82 | 0.10 |

These are results reported in the submitted analysis extract, not guaranteed current values. Re-run the queries against the source to refresh them.

## 8. Data Quality Rules

Recommended validation checks for a refreshed pipeline:

| Check | Rule | Reason |
|---|---|---|
| Indicator filter | All rows use `SE.ADT.1524.LT.ZS`. | Prevent mixing different education measures. |
| Year range | `year` is between 2010 and 2020 for decade outputs. | Enforce analysis scope. |
| Non-null geography | `region` is not null. | Ensure regional aggregation is possible. |
| Valid percentage | `value` is between 0 and 100, where present. | Detect invalid or unexpected values. |
| Country-year uniqueness | No duplicate `country_code` + `year` rows for the selected indicator. | Protect the intended data mart grain. |
| Benchmark alignment | Country rate and regional benchmark use the same year. | Avoid misleading comparisons. |
| Coverage reporting | Record country counts and observation counts by region and year. | Make unbalanced reporting visible. |

Example duplicate check:

```sql
SELECT
  country_code,
  year,
  indicator_code,
  COUNT(*) AS row_count
FROM `bigquery-public-data.world_bank_intl_education.international_education`
WHERE indicator_code = 'SE.ADT.1524.LT.ZS'
  AND year BETWEEN 2010 AND 2020
GROUP BY country_code, year, indicator_code
HAVING COUNT(*) > 1;
```

Example range check:

```sql
SELECT *
FROM `bigquery-public-data.world_bank_intl_education.international_education`
WHERE indicator_code = 'SE.ADT.1524.LT.ZS'
  AND year BETWEEN 2010 AND 2020
  AND value IS NOT NULL
  AND (value < 0 OR value > 100);
```

## 9. Assumptions and Limitations

1. Regional and decade-level averages use available observations only.
2. A country with more reported years can contribute more rows to an unweighted average.
3. The regional summary is not population-weighted.
4. The submitted below-average comparison uses 2016; it is not a 2020 comparison.
5. The data mart's 259 rows describe the submitted extract and may change after refreshing the public source.
6. A country below its regional average is not necessarily low in absolute terms.
7. These descriptive statistics do not establish causal relationships or explain the drivers of literacy outcomes.

## 10. Suggested Extensions

- Add a latest-available-year benchmark at country level.
- Add reporting coverage by region and year.
- Add population-weighted regional averages if appropriate population denominators are available.
- Add year-over-year change and multi-year trend metrics.
- Add a country-level completeness flag and data freshness metadata.
- Add automated validation tests before publishing refreshed output tables.
