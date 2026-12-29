# Bank Rate

The Bank of England's official interest rate, for every working day
since January 1975, or the average of each month. The Monetary Policy
Committee has set it since June 1997. The database joins it to the
official rates that came before, under other names.

## Usage

``` r
boe_bank_rate(
  from = "1975-01-02",
  to = Sys.Date(),
  frequency = c("daily", "monthly"),
  cache = TRUE
)
```

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Arguments

- from, to:

  First and last date, as a `Date` or as text with the year first
  (`"2020-01-31"`).

- frequency:

  `"daily"`, or `"monthly"` for the average of the month.

- cache:

  `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
  again.

## Value

A data frame with the columns `date` and `rate_pct` (per cent).

## See also

Other interest rates:
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md),
[`boe_sonia()`](https://charlescoverdale.github.io/boe/reference/boe_sonia.md),
[`boe_yield_curve()`](https://charlescoverdale.github.io/boe/reference/boe_yield_curve.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
try(boe_bank_rate(from = "2024-07-01", to = "2024-12-31", frequency = "monthly"))
#> Downloading from the Bank of England.
#> # BoE [boe_bank_rate]: 1 series [IUMABEDR] · 6 obs · 2024-07-01 to 2024-12-31 · freq=monthly
#>         date rate_pct
#> 1 2024-07-31   5.2500
#> 2 2024-08-31   5.0000
#> 3 2024-09-30   5.0000
#> 4 2024-10-31   5.0000
#> 5 2024-11-30   4.7976
#> 6 2024-12-31   4.7500
options(op)
# }
```
