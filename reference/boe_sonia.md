# SONIA, the overnight interest rate

The Sterling Overnight Index Average: what banks pay to borrow pounds
overnight, and the benchmark for most sterling loans and swaps. It
starts in January 1997. On 23 April 2018 the Bank took over its
calculation and widened the market it covers, so it is not quite the
same rate before and after.

## Usage

``` r
boe_sonia(
  from = "1997-01-02",
  to = Sys.Date(),
  frequency = c("daily", "monthly", "annual"),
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

  `"daily"`, or `"monthly"` or `"annual"` for averages.

- cache:

  `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
  again.

## Value

A data frame with the columns `date` and `rate_pct` (per cent).

## See also

Other interest rates:
[`boe_bank_rate()`](https://charlescoverdale.github.io/boe/reference/boe_bank_rate.md),
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md),
[`boe_yield_curve()`](https://charlescoverdale.github.io/boe/reference/boe_yield_curve.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
try(boe_sonia(from = "2020-01-01", frequency = "annual"))
#> Downloading from the Bank of England.
#> # BoE [boe_sonia]: 1 series [IUAASOIA] · 6 obs · 2020-01-01 to 2026-12-30 · freq=annual
#>         date rate_pct
#> 1 2020-12-31   0.1888
#> 2 2021-12-31   0.0547
#> 3 2022-12-31   1.4048
#> 4 2023-12-31   4.6136
#> 5 2024-12-31   5.0562
#> 6 2025-12-31   4.2150
options(op)
# }
```
