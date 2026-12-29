# Mortgage rates

The average rates that banks and building societies advertise each
month, from January 1995: fixed for two, three or five years on a loan
of 75 per cent of the value of the home, and the rate that borrowers
move to when a fix ends, which used to be called the standard variable
rate.

## Usage

``` r
boe_mortgage_rates(
  type = c("2yr_fixed", "3yr_fixed", "5yr_fixed", "svr"),
  from = "1995-01-01",
  to = Sys.Date(),
  cache = TRUE
)
```

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Arguments

- type:

  One or more of `"2yr_fixed"`, `"3yr_fixed"`, `"5yr_fixed"` and
  `"svr"`.

- from, to:

  First and last date, as a `Date` or as text with the year first
  (`"2020-01-31"`).

- cache:

  `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
  again.

## Value

A data frame with the columns `date` (end of the month), `type` and
`rate_pct` (per cent).

## Details

They are weighted by how much each lender lends, and not seasonally
adjusted. From February 2019 they are averages over the month, and
before that the rates at the end of it.

## See also

Other credit and money:
[`boe_consumer_credit()`](https://charlescoverdale.github.io/boe/reference/boe_consumer_credit.md),
[`boe_money_supply()`](https://charlescoverdale.github.io/boe/reference/boe_money_supply.md),
[`boe_mortgage_approvals()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_approvals.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
try(boe_mortgage_rates("2yr_fixed", from = "2022-06-01", to = "2022-12-31"))
#> Downloading from the Bank of England.
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> # BoE [boe_mortgage_rates]: 1 series [IUMBV34] · 7 obs · 2022-06-01 to 2022-12-31 · freq=monthly
#>         date      type rate_pct
#> 1 2022-06-30 2yr_fixed     2.87
#> 2 2022-07-31 2yr_fixed     3.48
#> 3 2022-08-31 2yr_fixed     3.60
#> 4 2022-09-30 2yr_fixed     4.17
#> 5 2022-10-31 2yr_fixed     5.99
#> 6 2022-11-30 2yr_fixed     5.98
#> 7 2022-12-31 2yr_fixed     5.43
options(op)
# }
```
