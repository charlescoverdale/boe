# The forecasts in the Monetary Policy Report

What the Bank expected for inflation, growth and unemployment, and the
path of Bank Rate that it assumed, in every report since February 2004.
Also the scenarios it has published since April 2026.

## Usage

``` r
boe_mpr_forecasts(
  series = c("cpi_inflation", "gdp_growth", "gdp_level", "unemployment", "bank_rate"),
  month = NULL,
  year = NULL,
  cache = TRUE
)
```

## Source

<https://www.bankofengland.co.uk/monetary-policy-report/monetary-policy-report>

## Arguments

- series:

  One or more of `"cpi_inflation"`, `"gdp_growth"`, `"gdp_level"`,
  `"unemployment"` and `"bank_rate"`, which are the default, and the
  four scenario series.

- month, year:

  The report, such as `month = "february", year = 2026`. The default is
  the latest. Reports come out four times a year, not always in the same
  months.

- cache:

  `TRUE` uses a saved copy if it is less than a day old. `FALSE`
  downloads again (about 10 MB).

## Value

A data frame with one row for each report, quarter, series and scenario:

- date:

  First day of the month of the report.

- horizon:

  The quarter, such as `"2026 Q1"`.

- horizon_date:

  First day of the quarter.

- series:

  The series.

- scenario:

  Name of the scenario, or `NA` for the central projection. Some reports
  give the central projection again among the scenarios, as
  `"Memo: central projection"`.

- value:

  Per cent, except that `gdp_level` is an index (2008 = 100) and
  `energy_prices` is the percentage points that energy adds to CPI
  inflation. Inflation, growth, earnings and export prices are changes
  on a year earlier. `output_gap` is per cent of potential GDP, and
  negative when output is below it.

- projection:

  `TRUE` for a projection, `FALSE` for past data.

There is a warning if the report does not have one of the series.

## Details

You get the projections of the report you ask for and of every report
before it. The central projections start in February 2004 for CPI
inflation, November 2004 for Bank Rate, August 2007 for GDP and August
2013 for unemployment.

`"bank_rate"` is not the Bank's forecast of its own decisions. It is the
path implied by market interest rates in the days before the report,
which the projections take as given. August 2013 is an exception: that
report assumed that Bank Rate would stay at 0.5 per cent, but the Bank's
workbook, and so this function, has the market path. For May 2013, three
quarters differ by 0.1 from the table in the report.

Four series come as scenarios only: `"output_gap"`, `"energy_prices"`,
`"average_earnings"` (regular pay in the private sector) and
`"world_export_prices"`. For the first three the Bank's workbook also
has central projections by year, which this function does not read,
because everything here is by quarter. Scenarios come from the report
you ask for, not from earlier ones. The April 2026 report had scenarios
and no central projection, so asking for it gives its scenarios alone.
Its path for Bank Rate is in the workbooks of later reports: leave out
`month` and `year` to get it.

Each path starts with past data, except Bank Rate. The first report with
a series has none, and each later one has about a quarter more, so
recent reports have many years. `projection` tells them apart: it is
`TRUE` from the quarter of the report on, or from one quarter earlier
for GDP and unemployment, whose data come out later. That is how the
Bank shades its workbook.

Reports before November 2025 have no databank of their own. Their
projections are read from the newest one, which keeps those of every
past report as they were.

## See also

Other monetary policy:
[`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
# What the Bank expected for inflation in its latest report
try({
  cpi <- boe_mpr_forecasts("cpi_inflation")
  subset(cpi, date == max(date) & projection & is.na(scenario))
})
#> Downloading from the Bank of England.
#> Downloading from the Bank of England.
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#>            date horizon horizon_date        series scenario value projection
#> 5616 2026-11-01 2026 Q4   2026-10-01 cpi_inflation     <NA>   3.8       TRUE
#> 5620 2026-11-01 2027 Q1   2027-01-01 cpi_inflation     <NA>   4.4       TRUE
#> 5624 2026-11-01 2027 Q2   2027-04-01 cpi_inflation     <NA>   4.9       TRUE
#> 5628 2026-11-01 2027 Q3   2027-07-01 cpi_inflation     <NA>   4.8       TRUE
#> 5632 2026-11-01 2027 Q4   2027-10-01 cpi_inflation     <NA>   4.0       TRUE
#> 5636 2026-11-01 2028 Q1   2028-01-01 cpi_inflation     <NA>   3.1       TRUE
#> 5640 2026-11-01 2028 Q2   2028-04-01 cpi_inflation     <NA>   2.5       TRUE
#> 5644 2026-11-01 2028 Q3   2028-07-01 cpi_inflation     <NA>   2.0       TRUE
#> 5648 2026-11-01 2028 Q4   2028-10-01 cpi_inflation     <NA>   2.0       TRUE
#> 5652 2026-11-01 2029 Q1   2029-01-01 cpi_inflation     <NA>   1.9       TRUE
#> 5656 2026-11-01 2029 Q2   2029-04-01 cpi_inflation     <NA>   1.9       TRUE
#> 5660 2026-11-01 2029 Q3   2029-07-01 cpi_inflation     <NA>   1.9       TRUE
#> 5664 2026-11-01 2029 Q4   2029-10-01 cpi_inflation     <NA>   1.8       TRUE
options(op)
# }
```
