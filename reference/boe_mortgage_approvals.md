# Mortgage approvals

The number of mortgages approved each month for buying a home, from
April 1993. Approvals come before sales, so they show early where the
housing market is going.

## Usage

``` r
boe_mortgage_approvals(
  from = "1993-04-01",
  to = Sys.Date(),
  seasonally_adjusted = TRUE,
  cache = TRUE
)
```

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Arguments

- from, to:

  First and last date, as a `Date` or as text with the year first
  (`"2020-01-31"`).

- seasonally_adjusted:

  `TRUE` takes out the usual pattern of the year. `FALSE` gives the raw
  figures.

- cache:

  `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
  again.

## Value

A data frame with the columns `date` (end of the month) and `approvals`.

## See also

Other credit and money:
[`boe_consumer_credit()`](https://charlescoverdale.github.io/boe/reference/boe_consumer_credit.md),
[`boe_money_supply()`](https://charlescoverdale.github.io/boe/reference/boe_money_supply.md),
[`boe_mortgage_rates()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_rates.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
try(boe_mortgage_approvals(from = "2024-01-01", to = "2024-06-30"))
#> Downloading from the Bank of England.
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■ 
#> # BoE [boe_mortgage_approvals]: 1 series [LPMVTVX] · 6 obs · 2024-01-01 to 2024-06-30 · freq=monthly
#>         date approvals
#> 1 2024-01-31     56073
#> 2 2024-02-29     59708
#> 3 2024-03-31     61189
#> 4 2024-04-30     61215
#> 5 2024-05-31     60773
#> 6 2024-06-30     61212
options(op)
# }
```
