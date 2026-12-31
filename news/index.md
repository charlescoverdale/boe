# Changelog

## boe (development version)

### Headings of stacked tables

[`rbind()`](https://rdrr.io/r/base/cbind.html) of two tables kept only
the first one’s heading, so the ten-year yield under Bank Rate was
labelled Bank Rate, with its dates. The heading now names both series
and covers the dates of both. With rows from elsewhere the result is a
plain data frame.

The heading now gives the series and dates of the rows below it. After a
filter or [`tail()`](https://rdrr.io/r/utils/head.html) it still gave
all that was asked for. `attr(x, "boe_query")` keeps the request.

### Help pages

- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md):
  month-ends are dated by the last day of the month until May 2024 and
  by the last working day since, as the Bank has them. For government
  bonds, 171 of the 575 since 1979 are not days of the daily curve.
- [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md):
  the first reports have little or no past data, not years of it.

### Corrections from the last check

- [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md),
  and the functions that use it, kept every answer for 30 days. With a
  last date such as the end of this year, figures that came out in those
  30 days were missing and nothing said so. A request that ends in the
  last 180 days or later is now kept for one day.
- The help says that some reports give the central projection a second
  time among the scenarios, and warns about long maturities in the
  1970s.

### Days on which the Bank’s database is wrong

- On some days the database repeats all the bond yields of an earlier
  day. For par yields that is 29 days since 2006, the last on 9
  November 2026.
  [`?boe_series`](https://charlescoverdale.github.io/boe/reference/boe_series.md)
  has the details.
  [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  reads other files, which are right on those days.
- [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
  said that the Bank had no projections of the output gap, energy prices
  or earnings for a past report. The Bank has them by year. The function
  reads quarters, and now says so. It also says where the path of Bank
  Rate in the April 2026 report is.
- The database now and then answers a good request with an error (HTTP
  500). The package tries again.
- The help says that the RPI is due to take on the methods of the CPIH
  in February 2030, which matters for the real and inflation curves, and
  that M4 is not the measure in the Bank’s monthly release.
- The help for
  [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)
  called `date` the day of the meeting. Since August 2015 it is the day
  of the announcement, usually the day after the meeting ended. Before
  that it is the last day of the meeting, and six decisions were
  announced later. The help lists them.

### Cut to twelve functions

The package had 19 functions. The seven that went were short
combinations of others, or lists. What stays covers the same data, with
less than half the code, so that it is quicker to repair when the Bank
of England changes a file.

| Removed | Use instead |
|----|----|
| `boe_curve_panel()` | [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md) and [`reshape()`](https://rdrr.io/r/stats/reshape.html), as below |
| `boe_mpc_decisions()` | [`boe_bank_rate()`](https://charlescoverdale.github.io/boe/reference/boe_bank_rate.md) and [`diff()`](https://rdrr.io/r/base/diff.html), as below |
| `list_exchange_rates()` | `boe_series[boe_series$category == "exchange_rates", ]` |
| `boe_browse()`, `boe_search()` | The table `boe_series` |
| `boe_yield_curve()` | It gave par yields unless told otherwise: `boe_get(c("IUDSNPY", "IUDMNPY", "IUDLNPY"))` has them for 5, 10 and 20 years. [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md) has zero-coupon yields at every maturity, which are not the same: 4.31% against 4.01% at 20 years on 2 January 2024 |
| `boe_cache_info()` | `list.files(tools::R_user_dir("boe", "cache"))` |

One column for each maturity:

``` r

x <- boe_curve("nominal", frequency = "monthly", from = "2020-01-01")
x <- x[x$maturity_years %in% c(2, 5, 10), ]
reshape(x, direction = "wide", idvar = "date", timevar = "maturity_years")
```

Every change in Bank Rate:

``` r

x <- boe_bank_rate(from = "1997-05-06")
x$change <- c(NA, diff(x$rate_pct))
x[which(x$change != 0), ]
```

### If you used a removed function

These faults are in version 0.4.1:

- `boe_mpc_decisions()` left out a change on the first day of the range.
  With its default dates it missed the Committee’s first decision, on 6
  June 1997.
- `boe_curve_panel()` had the faults of
  [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  listed below.

### Corrections: results change

Results from version 0.4.1 that use any of these should be run again.

- **`boe_exchange_rate("USD")`, the default, was upside down.** It gave
  pounds per dollar, 0.7851, where the Bank gives 1.2737 dollars per
  pound on 23 December 2026. It read the series `XUDLGBD` and now reads
  `XUDLUSS`. The Czech koruna, Hungarian forint, Israeli shekel and
  Brazilian real came back per US dollar, which is how the Bank
  publishes them. They are now rates per pound. The first three match
  the Bank’s daily rates page to within 0.01 per cent. The page leaves
  out the real.

- Two different requests could share a saved file, so the second
  returned the data of the first.
  `boe_sonia("2010-01-01", "2015-12-31", "monthly")` followed by the
  same call for 2001 to 2024 returned 2010 to 2015 again.

- [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)
  left out 23 votes from 1998, all of them against the decision, because
  the Bank recorded a direction and not a rate. They are now there, with
  `member_vote_pct = NA`. A new column `vote` gives the direction of
  every vote. Five names no longer have a line break in them (“Andrew
  Haldane”).

- `boe_curve("ois")` for 2009 to 2015 returned monthly steps for the
  standard segment and nothing for the short one. Both are now right.
  The standard curve stops at five years in that period.

- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  with a `from` date stopped at the last month-end. It now runs to the
  latest day published.

- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  left out 31 January 2025 from month-end data, for all four curves that
  run to that date.

- `boe_curve(segment = "short")` returned maturities such as 4.9999998.
  They are now whole months, so `maturity_years == 5` works.

- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  rounded its rates, by up to 0.0000005 percentage points. It now gives
  them as they are in the Bank’s file.

- [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
  failed for every report before November 2025. It now reads them from
  the newest workbook, which goes back to February 2004. A new column
  `projection` separates projections from the past data that each path
  starts with. The central projections of the July 2026 report are dated
  July, like its scenarios, not August.

- [`boe_consumer_credit()`](https://charlescoverdale.github.io/boe/reference/boe_consumer_credit.md)
  left out March 1993, the first month of credit cards and other loans.

- `boe_series` had the wrong first date for 16 exchange rates and six
  gilt yields. The euro starts in 1999, not 1975. A new column `option`
  says what to ask the function for.

- `boe_series` gave no seasonal adjustment for the four mortgage rates.
  The Bank says they are not adjusted, so it is now `"NSA"`.

- A request with no data in its range returns an empty table with a
  warning. It used to stop with an error.

### Fixes

- When the Bank’s website is down or sends something else in place of a
  file, functions that download use the saved copy with a warning that
  gives its date. If there is none, they stop with one message that says
  what failed and where. A failed download no longer deletes the saved
  copy, and a web page sent in place of data is not saved.

- When the Bank changes the layout of a workbook, the error names the
  sheet or label that is missing. The names that the code looks for are
  in one table at the top of each file, so a repair is one edit.

- Every wrong argument stops at once with its name and what is allowed.

- Text dates must put the year first. `"01/02/2024"` was read as a date
  in the year 1, and returned data from 1975.

- Dates work in every language. In Italian, eight months out of twelve
  were dropped without a message, or the call failed. In German or
  French it always failed.

- The Bank’s own error message is passed on. “Access denied” used to be
  reported as a wrong series code.

- [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md)
  failed with its own default start date, because the Bank refuses dates
  before 1963.

- [`clear_cache()`](https://charlescoverdale.github.io/boe/reference/clear_cache.md)
  deletes only files that boe saved. If `options(boe.cache_dir = )`
  pointed at a folder with your own work in it, it deleted every file
  there. The usual folder was never affected.

- If the website asks for a wait of over 20 seconds, you get an error
  that says so. R used to sleep for as long as it asked. Requests are
  spaced out, at five in ten seconds.

- The help for
  [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
  says that the path of Bank Rate comes from market interest rates and
  is not a forecast by the Bank, that the August 2013 report assumed
  another path (0.5 per cent throughout), and what unit each series is
  in.

- `citation("boe")` gives the installed version. It said 0.1.0.

- Month-ends of the nominal yield curve start in January 1970. The help
  and the guides said 1979, which is when the daily data start.

- The guide to yield curves worked out inflation five to ten years ahead
  from forward rates with a formula for spot rates (3.30 per cent, where
  2.95 was right on 17 December 2026), and set it against the target for
  CPI. It is rewritten. Two guides that the README now covers are gone.

- boe now needs httr2 1.2.2 or later, and rlang, which its error
  messages always used.

## boe 0.4.1

CRAN release: 2026-12-02

- Download failures caused by an HTTP error status (for example a 404
  after the Bank of England moves a file) are now reported with the
  status code and URL. Previously every download wrapped `req_perform()`
  in a catch-all handler that told the user to check their internet
  connection, which sent anyone hitting a moved or withdrawn file (yield
  curves, MPC votes, MPR archives, IADB series) looking for a network
  fault that did not exist. Genuine transport failures keep the
  connection hint. All five download paths now go through one helper.

## boe 0.4.0

CRAN release: 2026-08-02

### Monetary Policy Report: scenario and hybrid formats

- [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
  now parses all three Projections Databank layouts the Bank has
  published since the Bernanke review of forecasting: the classic format
  (February 2026 and earlier), the scenario-based “Scenario Projections
  Databank” (April 2026), and the hybrid workbook introduced with the
  July 2026 report, which restores the classic central-projection sheets
  (including GDP level and Bank Rate) and adds a “Quarterly scenarios”
  section. The format is detected automatically and all three share one
  output schema.
- New `scenario` column. Scenario paths (e.g. `"Adverse Scenario"`,
  `"Milder Scenario"`) are labelled in `scenario`; central projections
  carry `NA`. For hybrid releases a single call returns both the central
  projections for every publication vintage and the current report’s
  scenario paths.
- The `series` argument gains four series published in the scenario
  sheets from April 2026: `"output_gap"`, `"energy_prices"`,
  `"average_earnings"`, and `"world_export_prices"`. The default series
  set is unchanged.
- Series that a release does not publish are skipped with a warning
  rather than erroring: the scenario-only series are absent from classic
  releases, and the April 2026 release alone drops `"gdp_level"` and
  `"bank_rate"` (Bank Rate was published as a conditioning assumption).
  Hybrid releases publish all nine series.
- Automatic release selection now returns the most recent published
  release of any format, rather than falling back to the most recent
  classic-format release.

### Consumer credit: monthly headline measure

- [`boe_consumer_credit()`](https://charlescoverdale.github.io/boe/reference/boe_consumer_credit.md)
  now defaults to the headline measure excluding the Student Loans
  Company (`LPMBI2O`, `LPMVZRJ`, `LPMB4TS`), the series updated every
  month in the Bank’s Money and Credit release. The previous default
  series including student loans (`LPMVZRI`, `LPMVZRK`) are only updated
  once a year, when the Student Loans Company publishes its data, so
  their recent months trailed the headline measure by up to a year (at
  the time of this release they stopped at March 2026). Levels for
  `"total"` and `"other"` are therefore lower than in previous versions;
  `"credit_card"` is identical under both measures.
- New `include_student_loans` argument restores the previous series
  selection: `boe_consumer_credit(include_student_loans = TRUE)`.
- The `boe_series` catalogue now lists both measures (54 series).

### Caching

- Statistical database responses now expire after 30 days rather than
  being cached indefinitely, so BoE revisions eventually reach queries
  pinned to a fixed date range. Queries whose `to` date is today are
  unaffected (they already produced a fresh URL, and so a fresh
  download, each day). Configurable via `options(boe.cache_ttl_h = )`;
  set it to `Inf` to freeze the cache for a reproducible run.

## boe 0.3.0

CRAN release: 2026-05-30

### Yield curves: historical archive and panel helper

- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  gains `from`, `to`, `frequency`, and `cache_ttl_h` arguments. Setting
  any of `from` / `to`, or `frequency = "monthly"`, routes the request
  through the BoE archive zips, which extend back to ~1979 for nominal
  gilts, ~1985 for real, ~2000 for the commercial bank liability curve,
  and ~2009 for OIS. Default behaviour (`from = NULL`, `to = NULL`,
  `frequency = "daily"`) is unchanged: the function still returns the
  latest published month from the `latest-yield-curve-data.zip`
  endpoint.
- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  gains a fifth curve type, `"blc"` (commercial bank liability curve).
  BLC is only published in the historical archive zip, so requests for
  it always route through the archive path regardless of `from` / `to`.
- New
  `boe_curve_panel(curve, measure, frequency, from, to, maturities)`:
  wide-format wrapper that returns one row per date and one numeric
  column per pillar maturity. The default pillar set is
  `c(0.5, 1, 2, 5, 10, 20)`, which aligns exactly with the BoE half-year
  grid. Pillars outside a curve’s published range trigger a warning and
  are dropped.
- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  and `boe_curve_panel()` gain a `segment` argument. `segment = "short"`
  returns the separately fitted short end of the curve (monthly maturity
  steps from one month out to five years) for every curve type;
  `segment = "standard"` (the default) is unchanged. Short-end history
  extends as far back as the Bank published it (to 1979 for nominal
  gilts, later for OIS); periods with no short-end sheet are skipped
  rather than erroring. The panel’s default pillars become
  `c(0.5, 1, 2, 3, 5)` when `segment = "short"`.
- `boe_curve_panel()` now keeps pillar column labels aligned with the
  maturities they match when an off-grid pillar is dropped; previously a
  dropped pillar could shift the labels so a surviving column carried
  the wrong name.
- Provenance: `boe_tbl` queries from
  [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  now record `source = "latest"` or `"archive"` and the `source_url` so
  the data carries its own audit trail.
- Internal: archive zips cache for 30 days (vs. 24 hours for the
  latest-month zip); per-period workbooks within an archive are
  concatenated transparently, with content-based maturity-row detection
  for older layouts.

### Fixes: Monetary Policy Report release resolution

- [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
  no longer fails with an HTTP 404 when the latest scheduled release
  does not exist at the guessed URL. The Bank’s publication month drifts
  between years (the second 2026 report was published in April, not
  May), and the data archive filename changed from
  `chart-slides-and-data` to `charts-slides-and-data` during 2025.
  Release selection now enumerates recent months, verifies each archive
  exists with a lightweight request, and handles both filename variants,
  instead of assuming a fixed February / May / August / November
  calendar.
- From the April 2026 report the Bank moved to a scenario-based
  “Scenario Projections Databank” with a transposed layout, which this
  function cannot parse yet. Automatic selection now skips such
  releases, falls back to the most recent compatible release, and warns.
  Requesting a scenario-format release explicitly via `month` / `year`
  raises a clear error rather than a parsing failure. Full support for
  the scenario format is planned for a future release.

## boe 0.2.0

CRAN release: 2026-04-27

### New: monetary policy data

- New `boe_mpc_decisions(from, to)`: history of MPC rate-change events
  derived from the daily Bank Rate series. Returns date, new rate,
  previous rate, change in basis points, and direction.
- New
  [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md):
  full MPC voting record from June 1997, parsed from BoE’s published
  `mpcvoting.xlsx`. Long format with one row per (meeting, member)
  including a `dissent` flag.
- New `boe_mpr_forecasts(series, month, year)`: Monetary Policy Report
  forecast paths for CPI inflation, GDP growth, GDP level, unemployment,
  and Bank Rate. Parses the Projections Databank workbook from the
  per-release MPR zip. Defaults to the latest published quarterly
  release; older releases are accessible via `month` / `year` (post-2025
  format only).

### New: search and discovery

- New `boe_series` exported dataset: a 52-row catalogue of every BoE
  series wrapped by the package, with code, title, category, frequency,
  unit, start date, and seasonal-adjustment flag.
- New `boe_search(query, category, frequency)`: keyword + filter search
  over `boe_series`. Case-insensitive substring match against title and
  code.
- New `boe_browse(category, frequency)`: filter-only view of
  `boe_series`. Equivalent to `boe_search()` with no keyword.

### New: yield-curve depth (Anderson-Sleath)

- New `boe_curve(curve, measure)`: full Anderson-Sleath fitted yield
  curves at all maturities (typically 0.5 to 25 or 40 years), covering
  nominal gilt, real gilt, implied inflation, and OIS curves. Both spot
  and forward measures available where published. Latest month of daily
  data; archive coverage planned.
- References Anderson and Sleath (2001, BoE Working Paper 126).
- Adds **readxl** to Suggests (used only by
  [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md);
  lazily required at call time).

### New: cache helpers

- New `boe_cache_info()`: report cache directory, file count, total
  size, and modification timestamp range. Companion to
  [`clear_cache()`](https://charlescoverdale.github.io/boe/reference/clear_cache.md).

### Provenance

- New `boe_tbl` S3 class. All `boe_*()` functions now return data frames
  carrying provenance metadata (series codes, date range, frequency,
  function called, fetch timestamp). Subclasses `data.frame` so
  downstream operations are unaffected.
- New `print.boe_tbl()` method shows a one-line provenance header above
  the data frame body, mirroring the `fred_tbl` pattern in the `fred`
  package.

## boe 0.1.2

CRAN release: 2026-03-17

- Removed non-existent pkgdown URL from DESCRIPTION.

## boe 0.1.1

- Examples now cache to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html) instead of the
  user’s home directory, fixing CRAN policy compliance for `\donttest`
  examples.
- Cache directory is now configurable via
  `options(boe.cache_dir = ...)`.

## boe 0.1.0

CRAN release: 2026-03-12

- Initial release.
- [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md):
  fetch any series by code from the BoE Statistical Database.
- [`boe_bank_rate()`](https://charlescoverdale.github.io/boe/reference/boe_bank_rate.md):
  Bank Rate history (daily or monthly, from 1975).
- [`boe_sonia()`](https://charlescoverdale.github.io/boe/reference/boe_sonia.md):
  SONIA interest rate (daily, monthly, or annual, from 1997).
- `boe_yield_curve()`: nominal and real gilt yields at 5yr, 10yr, 20yr
  maturities (from 1985/1993).
- [`boe_exchange_rate()`](https://charlescoverdale.github.io/boe/reference/boe_exchange_rate.md):
  daily sterling exchange rates for 27 currencies (from 1975).
- `list_exchange_rates()`: catalogue of available currency codes.
- [`boe_mortgage_rates()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_rates.md):
  quoted mortgage rates (2yr/3yr/5yr fixed, SVR, from 1995).
- [`boe_mortgage_approvals()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_approvals.md):
  monthly mortgage approvals for house purchase (from 1993).
- [`boe_consumer_credit()`](https://charlescoverdale.github.io/boe/reference/boe_consumer_credit.md):
  consumer credit outstanding by type (from 1993).
- [`boe_money_supply()`](https://charlescoverdale.github.io/boe/reference/boe_money_supply.md):
  M4 broad money amounts outstanding (from 1982).
- [`clear_cache()`](https://charlescoverdale.github.io/boe/reference/clear_cache.md):
  delete locally cached data files.
