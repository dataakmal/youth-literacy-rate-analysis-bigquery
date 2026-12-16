# Youth Literacy Rate Analysis | Google BigQuery

An end-to-end SQL analytics case study examining youth literacy rates (ages 15–24) across World Bank regions from 2010 to 2020. The project uses Google BigQuery and public World Bank education data to build regional benchmarks, identify countries below their regional averages, and create a reusable country-year analytical data mart.

## Project Overview

Youth literacy is an important education and development indicator. However, a global or regional average alone can conceal substantial differences between countries. This project structures the available observations into comparable regional and country-level views.

The analysis is organized into three outputs:

1. **Regional summary (2010–2020):** average youth literacy rate by World Bank region, number of countries observed, and number of non-null observations.
2. **Below-regional-average analysis (2016):** countries whose reported youth literacy rate is below their own region's average for the same benchmark year.
3. **Country-year analytical data mart (2010–2020):** a reusable dataset containing annual country observations, annual regional benchmarks, decade-level regional benchmarks, and variance indicators.

> **Important year clarification:** The decade-level analysis covers 2010–2020. The submitted country-level below-average comparison uses 2016, not 2020, because the source extract used for that analysis did not contain a 2020 observation for the selected indicator. The 2016 comparison must not be described as a 2020 result.

## Objectives

- Analyze the available youth literacy observations across World Bank regions.
- Compare regional averages while making data coverage visible.
- Identify countries below their own regional benchmark in a specified year.
- Build a country-year data mart for repeatable analysis and downstream reporting.
- Demonstrate SQL techniques for extraction, aggregation, window calculations, and analytical modeling.
- Interpret results with appropriate attention to missingness and comparability.

## Data Source

The project uses the public World Bank BigQuery dataset:

- Project: `bigquery-public-data`
- Dataset: `world_bank_intl_education`
- Tables:
  - `international_education`
  - `country_summary`
- Indicator: `SE.ADT.1524.LT.ZS`
- Indicator meaning: literacy rate, youth total (% of people ages 15–24)

The `international_education` table provides country-year indicator values. The `country_summary` table supplies country metadata, including country name, region, and income group. The tables are joined using `country_code`.

All source data is public. This repository should contain SQL and documentation, not private credentials or exported data that violates source terms.

## Analytical Workflow

```text
World Bank Public BigQuery Tables
              |
              v
Filter indicator and years (2010–2020)
              |
              v
Join country metadata
              |
      +-------+--------------------+
      |                            |
      v                            v
Regional Summary             Country-Year Records
      |                            |
      v                            v
Regional Benchmark           Window Calculations
      |                            |
      v                            v
Below-Average Countries      Analytical Data Mart
```

### 1. Regional summary

The query filters the selected indicator to 2010–2020, excludes records without a World Bank region, and calculates:

- `avg_youth_literacy_rate_pct`: average of available country-year values by region.
- `total_countries_observed`: distinct countries represented in the selected region and period.
- `total_observations`: count of non-null literacy values.

The average is calculated over available observations. It is not population-weighted, and it is not necessarily an average of one value per country.

### 2. Country-level benchmark

For the submitted comparison, the benchmark year is 2016. A window function calculates the average youth literacy rate within each region for that year. Countries with a value below that regional benchmark are retained, and the difference is expressed in percentage points.

The gap is defined as:

`gap_below_avg_pct = regional_average - country_rate`

A positive value indicates that the country's rate is below its regional average.

### 3. Analytical data mart

The final country-year data mart includes:

- Country identifiers and descriptive attributes.
- Region and income group.
- Year and observed youth literacy rate.
- Regional average for the same year.
- Regional average across the selected decade.
- A Boolean flag identifying values below the same-year regional average.
- Variance from the same-year regional average.

The submitted extract contains 259 country-year observations.

## Key Findings

### Regional averages, 2010–2020

| World Bank region | Average youth literacy | Countries observed | Observations |
|---|---:|---:|---:|
| Europe & Central Asia | 99.58% | 26 | 49 |
| Latin America & Caribbean | 97.95% | 22 | 72 |
| East Asia & Pacific | 97.08% | 16 | 29 |
| Middle East & North Africa | 96.05% | 13 | 39 |
| South Asia | 78.43% | 8 | 13 |
| Sub-Saharan Africa | 74.38% | 37 | 57 |

Four regions have averages above 96% in the available observations, while South Asia and Sub-Saharan Africa are below 80%. The difference between the highest and lowest regional averages is greater than 25 percentage points.

### Selected countries below their regional average, 2016

| Region | Country | Country rate | Regional average | Gap |
|---|---|---:|---:|---:|
| Sub-Saharan Africa | Chad | 30.79% | 57.89% | 27.10 pp |
| East Asia & Pacific | Myanmar | 84.75% | 96.04% | 11.29 pp |
| Latin America & Caribbean | Honduras | 96.13% | 98.21% | 2.08 pp |
| Middle East & North Africa | Oman | 98.70% | 99.04% | 0.34 pp |
| Europe & Central Asia | Spain | 99.62% | 99.82% | 0.20 pp |
| Europe & Central Asia | Serbia | 99.72% | 99.82% | 0.10 pp |

A below-average result does not automatically indicate low absolute literacy. Spain and Oman are slightly below regional averages that are already close to 100%. Chad and Myanmar have substantially larger gaps in the submitted 2016 comparison.

### Data mart observations

The submitted data mart contains 259 rows. Its reported overall mean is 91.71%, with observed values ranging from 23.52% to 100.00%.

Annual regional averages can change as the set of countries reporting data changes. For example, the submitted output reports East Asia & Pacific at 95.40% in 2010 and 95.86% in 2011. Same-year comparisons are therefore preferable when evaluating relative country performance.

## SQL Techniques

- Common Table Expressions (CTEs)
- `INNER JOIN`
- `WHERE` filters and null handling
- `AVG()`, `COUNT()`, and `COUNT(DISTINCT ...)`
- Window functions with `OVER (PARTITION BY ...)`
- `CASE WHEN`
- `ROUND()`
- `CREATE OR REPLACE TABLE`
- Regional and country-year analytical modeling

## Repository Structure

Suggested structure:

```text
youth-literacy-rate-analysis-bigquery/
├── README.md
├── data_dictionary.md
├── sql/
│   ├── 01_regional_average.sql
│   ├── 02_below_regional_average_2016.sql
│   └── 03_youth_literacy_data_mart.sql
├── docs/
│   └── portfolio.pdf
└── screenshots/
    └── query_results.png
```

Only include files that actually exist. The SQL filenames above are suggested names; adjust them to match the scripts committed to the repository.

## Data Quality and Interpretation Considerations

1. **Unbalanced panel:** Countries do not necessarily have a reported value for every year.
2. **Unequal coverage:** Regional averages are based on different numbers of countries and observations.
3. **No population weighting:** The submitted regional averages are arithmetic averages of available records, not weighted by each country's youth population.
4. **Benchmark year:** The below-average country comparison is for 2016 in the submitted analysis.
5. **Descriptive analysis:** The results describe observed differences and do not establish why those differences exist.
6. **Refresh requirement:** The 259-row output reflects the submitted extract and should be refreshed before being used as a current dataset.

## Recommended Improvements

- Determine the latest available year dynamically for each country rather than assuming a common latest year.
- Add region-year coverage metrics, including reporting-country counts and coverage rates.
- Add checks for duplicate country-year-indicator records, null regions, missing years, and values outside the valid 0–100 range.
- Compare same-year regional benchmarks with decade-level benchmarks, clearly labelling each.
- Build a trend view for countries with sufficient consecutive observations.
- Consider population-weighted regional statistics as a separate metric, if appropriate population denominators are available.

## Tools

- Google BigQuery
- Standard SQL
- World Bank Open Data
- Data aggregation and window functions
- Analytical data mart design

## Limitations and Disclaimer

This is an independent analytical case study using public World Bank data. Results depend on the observations available in the queried dataset and may differ after source updates. Regional averages are unweighted descriptive statistics. The 2016 country comparison is not a 2020 result. The analysis does not establish causality or provide a complete assessment of education quality.

## Author

**Akmal Fauzan**

Data Analytics | Business Intelligence | SQL | Data Engineering
