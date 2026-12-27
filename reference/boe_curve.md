# Download BoE Anderson-Sleath fitted yield curves

Downloads the Bank of England's published fitted yield curves at all
maturities (typically 0.5 to 25 or 40 years) using the Anderson and
Sleath (2001) smoothing methodology. Five curves are supported: nominal
gilt, real (index-linked) gilt, implied inflation, overnight index swap
(OIS), and the commercial bank liability curve (BLC).

## Usage

``` r
boe_curve(
  curve = c("nominal", "real", "inflation", "ois", "blc"),
  measure = c("spot", "forward"),
  segment = c("standard", "short"),
  frequency = c("daily", "monthly"),
  from = NULL,
  to = NULL,
  cache = TRUE,
  cache_ttl_h = NULL
)
```

## Source

<https://www.bankofengland.co.uk/statistics/yield-curves>

## Arguments

- curve:

  Character. Which curve to fetch. One of `"nominal"`, `"real"`,
  `"inflation"`, `"ois"`, or `"blc"`. Defaults to `"nominal"`. The
  commercial bank liability curve (`"blc"`) is only published in the
  historical archive zip, so requests for it always route through the
  archive path regardless of `from` / `to`.

- measure:

  Character. `"spot"` (default) or `"forward"`.

- segment:

  Character. `"standard"` (default) for the full maturity spectrum in
  half-year steps, or `"short"` for the separately fitted short end in
  monthly steps out to five years.

- frequency:

  Character. `"daily"` (default) or `"monthly"`. Monthly archives are
  end-of-month observations and are much smaller files.

- from, to:

  Date or character ("YYYY-MM-DD"). Optional inclusive bounds. When
  either is set, the function uses the BoE archive zip (multi-decade
  history) and filters by date.

- cache:

  Logical. Use cached download if available and within the TTL window
  (default `TRUE`).

- cache_ttl_h:

  Numeric. Cache time-to-live in hours. When `NULL` (default) the TTL is
  24 hours for the latest-month zip and 720 hours (30 days) for archive
  zips.

## Value

A `boe_tbl` data frame with columns:

- date:

  Date. Observation date.

- maturity_years:

  Numeric. Maturity in years, as an exact number of months divided by
  12.

- rate_pct:

  Numeric. Yield or implied rate (percent).

## Details

Each curve is published in two segments. The default
`segment = "standard"` returns the full maturity spectrum in half-year
steps (0.5 years out to 25 or 40). `segment = "short"` returns the short
end of the curve in monthly steps, which the Bank fits separately and
which is the segment most relevant to near-term policy-rate and
money-market analysis. It runs to five years, from one month for the OIS
and BLC curves, from one to four months for the nominal curve depending
on the year, and usually from two years and one month for the real and
inflation curves. Periods without a short end are skipped.

For 2009 to 2015 the Bank published the OIS curve in monthly steps out
to five years and nothing longer. `segment = "short"` returns all of it
and `segment = "standard"` its half-year steps, so the OIS standard
curve stops at five years before 2016 and at 25 years after.

By default (`from = NULL`, `to = NULL`, `frequency = "daily"`) returns
the latest published month of daily data. Setting `from`, `to`, or
`frequency` switches to the BoE's full archive, which goes back to 1979
for nominal gilts, 1985 for real and inflation, 1990 for BLC and 2009
for OIS. The archive ends at the last month-end, so daily requests that
run past it also use the latest month's file. The Bank stopped
publishing the BLC curve on 31 December 2021.

Requires the readxl package. Data is published as Excel workbooks inside
zip archives at
<https://www.bankofengland.co.uk/statistics/yield-curves>. Each archive
zip contains multiple per-period workbooks; this function concatenates
them transparently.

Rates are continuously compounded. A spot rate is the average of the
forward rates up to that maturity, so the average forward rate between
years `a` and `b` is `(b * spot_b - a * spot_a) / (b - a)`. The forward
curve is the rate at a single horizon, not an average.

Index-linked gilts pay the Retail Prices Index, so `"real"` is real in
RPI terms and `"inflation"` is implied RPI inflation, not CPI.

## References

Anderson, N. and Sleath, J. (2001). New estimates of the UK real and
nominal yield curves. *Bank of England Working Paper No. 126.*
<https://www.bankofengland.co.uk/working-paper/2001/new-estimates-of-the-uk-real-and-nominal-yield-curves>

## See also

Other interest rates:
[`boe_bank_rate()`](https://charlescoverdale.github.io/boe/reference/boe_bank_rate.md),
[`boe_curve_panel()`](https://charlescoverdale.github.io/boe/reference/boe_curve_panel.md),
[`boe_sonia()`](https://charlescoverdale.github.io/boe/reference/boe_sonia.md),
[`boe_yield_curve()`](https://charlescoverdale.github.io/boe/reference/boe_yield_curve.md)

## Examples

``` r
# \donttest{
if (requireNamespace("readxl", quietly = TRUE)) {
  op <- options(boe.cache_dir = tempdir())
  # Latest nominal spot curve at all maturities (default behaviour)
  try({
    curve <- boe_curve(curve = "nominal", measure = "spot")
    head(curve)
  })

  # Short end of the nominal forward curve (monthly steps to 5 years)
  try({
    se <- boe_curve(curve = "nominal", measure = "forward",
                    segment = "short")
    range(se$maturity_years)
  })
  options(op)
}
#> ℹ Downloading yield curve archive from Bank of England
#> ✔ Downloading yield curve archive from Bank of England [186ms]
#> 
#> ℹ Using cached yield curve archive
#> ✔ Using cached yield curve archive [4ms]
#> 
# }

if (FALSE) { # \dontrun{
# Historical archive: multi-decade downloads, so not run automatically.
# 10-year nominal spot back to 2010:
long <- boe_curve(curve = "nominal", from = "2010-01-01")

# End-of-month real curve since 1990:
real_m <- boe_curve(curve = "real", frequency = "monthly",
                    from = "1990-01-01")
} # }
```
