# Changelog

## boe (development version)

An audit of every function against the Bank of England’s own files found
the faults below. The first five changed numbers in ordinary use, so
results from earlier versions should be rerun.

### Bug fixes that change results

- `boe_exchange_rate("USD")`, the default, returned pounds per dollar
  instead of dollars per pound: 0.7851 where the Bank gives 1.2737 on 23
  December 2026. It read `XUDLGBD` and now reads `XUDLUSS`. The Czech
  koruna, Hungarian forint, Israeli shekel and Brazilian real came back
  per US dollar, which is how the Bank publishes them. They are now
  converted to rates per pound, and match the Bank’s daily rates page.

- Two different requests could share a cache file, so the second
  returned the first one’s data.
  `boe_sonia("2010-01-01", "2015-12-31", "monthly")` followed by the
  same call for 2001 to 2024 returned 2010 to 2015 again. Cache files
  are now named by the MD5 of the whole address. Files under the old
  names are not read again, and
  [`clear_cache()`](https://charlescoverdale.github.io/boe/reference/clear_cache.md)
  removes them.

- [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)
  left out 23 votes from 1998, all of them dissents, because the Bank
  recorded a direction and not a rate. They are now included, with
  `member_vote_pct = NA`. A new `vote` column gives the direction of
  every vote. Five names no longer carry a line break (“Andrew
  Haldane”).

- [`boe_mpc_decisions()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_decisions.md)
  left out a change on the first day of the range. With its default
  dates it missed the MPC’s first decision, on 6 June 1997.

- `boe_curve(curve = "ois")` for 2009 to 2015 returned monthly steps for
  the standard segment and nothing for the short one. Both segments are
  now right. The standard curve stops at five years in that period, as
  the Bank’s does.

- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  with a `from` date stopped at the last month-end. It now runs to the
  latest day published, and refreshes a cached archive that has fallen a
  month behind.

- `boe_curve(segment = "short")` returned maturities such as 4.9999998.
  They are now whole months, so `maturity_years == 5` works.

- [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
  failed for every report before November 2025. It now reads them from
  the newest databank, which goes back to February 2004. A new
  `projection` column separates projections from the past data that each
  path starts with, following the shading in the Bank’s workbook. The
  July 2026 report’s central projections are dated July, like its
  scenarios, not August.

### Other bug fixes

- The examples no longer stop with an error when the Bank’s website is
  down or has changed. They run in CRAN’s extended checks, so one bad
  day there would have put the package in breach of CRAN’s policy on
  internet resources.

- If the Bank’s website asks for a wait of over 20 seconds, you get an
  error that says so. Before, R slept for as long as it asked, which
  could be an hour.

- Dates work in any locale. In Italian, eight months out of twelve were
  dropped without a message, and in German or French the call failed.

- Text dates must put the year first. `"01/02/2024"` was read as a date
  in the year 1 and returned data from 1975; it is now an error.

- [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md)
  failed with its own default start date, because the Bank refuses dates
  before 1963. The default is now 1963-01-01, and earlier dates are
  moved up to it with a message.

- A failed refresh no longer deletes the cached copy, and an error page
  sent in place of data is no longer cached.

- The Bank’s own error message is passed on. “Access denied” used to be
  reported as an invalid series code.

- [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
  no longer says that a report does not exist, or moves on to an older
  one, when the Bank’s website cannot be reached.

- A code with no data in the range, and values that are not numbers, now
  give a warning.
  [`boe_browse()`](https://charlescoverdale.github.io/boe/reference/boe_browse.md)
  and
  [`boe_search()`](https://charlescoverdale.github.io/boe/reference/boe_search.md)
  stop on an unknown category or frequency.

- `boe_series` had the wrong start date for 16 exchange rates and six
  gilt yields. The dates are now read from the database: the euro starts
  in 1999, not 1975, and the 10-year zero-coupon yield in 1982,
  not 1985. It also shows which exchange rates the Bank publishes per US
  dollar.
  [`list_exchange_rates()`](https://charlescoverdale.github.io/boe/reference/list_exchange_rates.md)
  has a new `quoted_per` column.

- [`boe_consumer_credit()`](https://charlescoverdale.github.io/boe/reference/boe_consumer_credit.md)
  starts in March 1993 by default. It left out the first month of credit
  card and other lending.

- [`boe_yield_curve()`](https://charlescoverdale.github.io/boe/reference/boe_yield_curve.md)
  returns maturities in order (5, 10, 20 years), not alphabetically, and
  its help gives the right start dates.

- Database requests are spaced out from the first one, at five in ten
  seconds. The first 30 used to go at once. An empty reply is reported
  as such. boe now needs httr2 1.2.2 or later.

- `citation("boe")` gives the installed version. It said 0.1.0.

- Help: the commercial bank liability curve runs from 1990 to 2021,
  rates are continuously compounded, and the inflation curve is implied
  RPI inflation.

- The yield curve vignette worked out 5y5y inflation from forward rates
  with a formula for spot rates (3.30% where 2.95% was right on 17
  December 2026), set RPI inflation against the CPI target, and drew no
  line for Bank Rate. The monetary policy vignette drew past data and
  scenarios as the forecast. The introduction shaded American recessions
  on charts of the UK. All three guides and the README are now made by
  running their code, so their output is the package’s own.

- [`clear_cache()`](https://charlescoverdale.github.io/boe/reference/clear_cache.md)
  deletes only files that boe downloaded. If you had pointed
  `options(boe.cache_dir = )` at a folder that held your own work, it
  deleted every file in it. The default cache folder was never affected.
  [`boe_cache_info()`](https://charlescoverdale.github.io/boe/reference/boe_cache_info.md)
  counts the same files.

- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  and
  [`boe_curve_panel()`](https://charlescoverdale.github.io/boe/reference/boe_curve_panel.md)
  no longer drop the first month-end of the Bank of England’s “2025 to
  present” monthly archive workbooks, so 31 January 2025 is back for
  every curve. The parser assumed a spacer row between the maturity grid
  and the first date, which the older workbooks have and the 2025 ones
  do not, and silently skipped the first data row. Daily archives and
  the latest-month download were not affected.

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
  and
  [`boe_curve_panel()`](https://charlescoverdale.github.io/boe/reference/boe_curve_panel.md)
  gain a `segment` argument. `segment = "short"` returns the separately
  fitted short end of the curve (monthly maturity steps from one month
  out to five years) for every curve type; `segment = "standard"` (the
  default) is unchanged. Short-end history extends as far back as the
  Bank published it (to 1979 for nominal gilts, later for OIS); periods
  with no short-end sheet are skipped rather than erroring. The panel’s
  default pillars become `c(0.5, 1, 2, 3, 5)` when `segment = "short"`.
- [`boe_curve_panel()`](https://charlescoverdale.github.io/boe/reference/boe_curve_panel.md)
  now keeps pillar column labels aligned with the maturities they match
  when an off-grid pillar is dropped; previously a dropped pillar could
  shift the labels so a surviving column carried the wrong name.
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
  `boe_series`. Equivalent to
  [`boe_search()`](https://charlescoverdale.github.io/boe/reference/boe_search.md)
  with no keyword.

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

- New
  [`boe_cache_info()`](https://charlescoverdale.github.io/boe/reference/boe_cache_info.md):
  report cache directory, file count, total size, and modification
  timestamp range. Companion to
  [`clear_cache()`](https://charlescoverdale.github.io/boe/reference/clear_cache.md).

### Provenance

- New `boe_tbl` S3 class. All `boe_*()` functions now return data frames
  carrying provenance metadata (series codes, date range, frequency,
  function called, fetch timestamp). Subclasses `data.frame` so
  downstream operations are unaffected.
- New
  [`print.boe_tbl()`](https://charlescoverdale.github.io/boe/reference/print.boe_tbl.md)
  method shows a one-line provenance header above the data frame body,
  mirroring the `fred_tbl` pattern in the `fred` package.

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
- [`boe_yield_curve()`](https://charlescoverdale.github.io/boe/reference/boe_yield_curve.md):
  nominal and real gilt yields at 5yr, 10yr, 20yr maturities (from
  1985/1993).
- [`boe_exchange_rate()`](https://charlescoverdale.github.io/boe/reference/boe_exchange_rate.md):
  daily sterling exchange rates for 27 currencies (from 1975).
- [`list_exchange_rates()`](https://charlescoverdale.github.io/boe/reference/list_exchange_rates.md):
  catalogue of available currency codes.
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
