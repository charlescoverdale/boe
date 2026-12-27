# Monetary Policy Report forecast data

Downloads the Bank of England's Monetary Policy Report (MPR) and parses
headline projections from the Projections Databank workbook. Returns a
long-format data frame where each row is one (publication date, forecast
horizon, series) triple, for the report asked for and every report
before it.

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

<https://www.bankofengland.co.uk/monetary-policy>

## Arguments

- series:

  Character vector of series to return. The five traditional series are
  the default: `"cpi_inflation"`, `"gdp_growth"`, `"gdp_level"`,
  `"unemployment"`, and `"bank_rate"`. From the April 2026 report the
  Bank also publishes scenario paths for `"output_gap"`,
  `"energy_prices"`, `"average_earnings"`, and `"world_export_prices"`,
  which can be requested explicitly. Series not published in a given
  release are skipped with a warning: the scenario-only series are
  absent from classic releases (February 2026 and earlier), and the
  April 2026 scenario-format release drops `"gdp_level"` and
  `"bank_rate"`. Hybrid releases (July 2026 onward) publish all nine.

- month:

  Character. Publication month of the report, e.g. `"february"` or
  `"may"`. The report is published roughly quarterly, but the exact
  month drifts between years (for example, the second 2026 report
  appeared in April, not May), so any month name is accepted and its
  existence is verified against the Bank's website. Supply with `year`.
  If both are `NULL`, the most recent compatible release is selected
  automatically.

- year:

  Integer. MPR year, 2004 or later. Supply with `month`. If both are
  `NULL`, the most recent compatible release is selected automatically.

- cache:

  Logical. Use cached download if available (default `TRUE`). Archives
  from this year and last are refreshed after 24 hours; older ones do
  not change, so the cached copy is kept.

## Value

A `boe_tbl` data frame with columns:

- date:

  Date. First day of the month the report came out.

- horizon:

  Character. Quarter label (e.g. `"2026 Q1"`).

- horizon_date:

  Date. Start of the quarter.

- series:

  Character. Series identifier (e.g. `"cpi_inflation"`).

- scenario:

  Character. Scenario or vintage label in the scenario-based format
  (e.g. `"April 2026 Scenario A"`); `NA` in the classic format, which
  carries a single central projection.

- value:

  Numeric. Percent for rates and growth; an index for `gdp_level` (2008
  = 100 in recent reports). Quarters before the report are data, not
  forecasts: see `projection`.

- projection:

  Logical. `TRUE` if the quarter was a projection when the report came
  out, `FALSE` if it was past data.

## Details

CPI inflation goes back to the February 2004 report, Bank Rate to
November 2004, GDP to August 2007 and unemployment to August 2013. The
report was called the Inflation Report until August 2019.

Requires the readxl package. The MPR is published as a zip archive
containing a projections databank workbook plus chart data and slides;
this function reads only the projection sheets.

The Bank has put the databank in the report's archive since November
2025. For an earlier report the function reads the newest databank,
which keeps every past report's projections as they stood, and returns
the reports up to the one asked for.

Each path in the databank starts with years of past data and ends with
the projection. In the reports whose projections the Bank shades grey,
the shading starts in the quarter of publication for CPI inflation, and
one quarter earlier for GDP and unemployment, whose data come out later.
`projection` follows that rule for every report. The other series follow
the CPI rule. Drop the past data with `subset(x, projection)`.

In the classic format (up to February 2026) each row of a projection
sheet is one MPR publication and the columns are forecast quarters, so
the function returns one row per publication and horizon with a single
central projection (`scenario` is `NA`). In the scenario-based format
(April 2026) each sheet holds one series with the quarters down the rows
and one column per scenario, so the function returns the full quarterly
path (history and projection) for every scenario, tagged in the
`scenario` column. Hybrid releases (July 2026 onward) carry both:
central projections for all publications (`scenario` is `NA`) plus the
current report's scenario paths (labelled, e.g. `"Adverse Scenario"`),
in one output.

## Release format

Following the Bernanke review of forecasting, the Bank replaced the
single central projection of the classic "Projections Databank" with a
scenario-based "Scenario Projections Databank" in the April 2026 report,
then merged the two from the July 2026 report into one hybrid workbook
holding both the classic central-projection sheets (GDP level and Bank
Rate restored) and a "Quarterly scenarios" section. All three layouts
are parsed and share the same output columns; the format is detected
automatically from the release. The April 2026 release alone lacks a GDP
level and Bank Rate sheet (Bank Rate was published as a conditioning
assumption), so those two series are skipped with a warning for that
release.

## See also

[`boe_mpc_decisions()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_decisions.md),
[`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)

Other monetary policy:
[`boe_mpc_decisions()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_decisions.md),
[`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)

## Examples

``` r
# \donttest{
if (requireNamespace("readxl", quietly = TRUE)) {
  op <- options(boe.cache_dir = tempdir())

  # Latest CPI inflation projections. In the scenario-based format
  # this returns one path per scenario (see the `scenario` column).
  try({
    cpi <- boe_mpr_forecasts(series = "cpi_inflation")
    head(cpi)
  })

  options(op)
}
#> ℹ Downloading November 2026 MPR archive
#> ✔ Downloading November 2026 MPR archive [295ms]
#> 
# }
```
