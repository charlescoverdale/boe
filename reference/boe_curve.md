# The Bank of England's yield curves

Interest rates at every maturity, from the curves the Bank fits each
working day to the prices of government bonds and interest rate swaps,
with the method of Anderson and Sleath (2001).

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

  One of the names in the table.

- measure:

  `"spot"` or `"forward"`.

- segment:

  `"standard"` or `"short"`.

- frequency:

  `"daily"`, or `"monthly"` for the end of each month. The Bank dates
  these by the last day of the month until May 2024, even at a weekend,
  and by the last working day since. So use the month, not the date, to
  match them with daily figures.

- from, to:

  First and last date, as a `Date` or as text with the year first
  (`"2020-01-31"`), or `NULL`.

- cache:

  `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
  again.

- cache_ttl_h:

  How many hours a saved copy counts as recent. `NULL` means 24 for the
  current month and 720 (30 days) for the history.

## Value

A data frame with one row for each date and maturity: `date`,
`maturity_years` (a whole number of months divided by 12) and `rate_pct`
(per cent). It has no rows, and there is a warning, if there is no curve
in the range.

## Details

With no dates you get the current month so far, which is a small
download. With `from`, `to` or `frequency = "monthly"` you get the whole
history, which for daily data is up to 40 MB to download the first time.

|  |  |  |
|----|----|----|
| `curve` | What it is | From |
| `"nominal"` | Government bonds (gilts) | 1979, or 1970 for month-ends |
| `"real"` | Index-linked gilts: the return above inflation | 1985 |
| `"inflation"` | The gap between the two: the inflation that markets price in | 1985 |
| `"ois"` | Overnight index swaps: the path of SONIA that markets price in | 2009 |
| `"blc"` | Borrowing by commercial banks | 1990 to 2021 |

The Bank fits the short end of each curve separately.
`segment = "short"` gives it in steps of one month up to five years. For
`"ois"` it starts at one month, and for `"blc"` nearly always at one or
two. For bonds the start changes from day to day, with the shortest bond
that has a price: from one month to 14 for `"nominal"`, and from two
years to a little over four for `"real"` and `"inflation"`.
`segment = "standard"` has steps of half a year, up to 25 or 40 years.
For `"ois"` it stops at five years before 2016.

Rates are continuously compounded. A spot rate is the average from today
to that maturity, and a forward rate is the rate at that point. So the
average rate between years `a` and `b` is
`(b * spot_b - a * spot_a) / (b - a)`, from spot rates.

Be careful with long maturities in the 1970s. At the end of December
1974 the Bank's nominal forward rate climbs from 21 per cent at ten
years to 37 at 24.

From the curve for 18 December 2026 the Bank uses prices from other
suppliers. The method is the same, and in its tests the nominal and OIS
curves moved by 0.5 to 2 basis points on average. It publishes no curves
over Christmas and New Year, and adds the missing days in January.

Index-linked gilts pay the Retail Prices Index, so `"real"` and
`"inflation"` are about RPI inflation, not CPI. In February 2030 the RPI
is due to take on the methods and data of the CPIH, so maturities on
either side of that date are about different measures. The Bank says
that this is likely to affect the curve around that point.

## References

Anderson, N. and Sleath, J. (2001). New estimates of the UK real and
nominal yield curves. Bank of England Working Paper 126.
<https://www.bankofengland.co.uk/working-paper/2001/new-estimates-of-the-uk-real-and-nominal-yield-curves>

## See also

Other interest rates:
[`boe_bank_rate()`](https://charlescoverdale.github.io/boe/reference/boe_bank_rate.md),
[`boe_sonia()`](https://charlescoverdale.github.io/boe/reference/boe_sonia.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
# The path of the overnight rate that markets price in, month by month
try(head(boe_curve("ois", "forward", "short")))
#> Downloading from the Bank of England.
#> # BoE [boe_curve]: 1 series [AS_OIS_FORWARD_SHORT] · 6 obs · 2026-12-01 · freq=daily
#>         date maturity_years rate_pct
#> 1 2026-12-01     0.08333333 4.160965
#> 2 2026-12-01     0.16666667 4.264148
#> 3 2026-12-01     0.25000000 4.377493
#> 4 2026-12-01     0.33333333 4.489955
#> 5 2026-12-01     0.41666667 4.592519
#> 6 2026-12-01     0.50000000 4.679054
options(op)
# }
```
