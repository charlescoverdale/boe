# M4, the money supply

How much money households and businesses hold, in notes and coins and in
bank and building society accounts. Businesses include financial ones,
other than banks and building societies. The Bank's monthly Money and
Credit release quotes a narrower measure, M4ex, which leaves out some
financial firms, so the two do not match. The amount outstanding at the
end of each month, from June 1982.

## Usage

``` r
boe_money_supply(
  from = "1982-06-01",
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

A data frame with the columns `date` (end of the month) and
`amount_gbp_m` (millions of pounds).

## See also

Other credit and money:
[`boe_consumer_credit()`](https://charlescoverdale.github.io/boe/reference/boe_consumer_credit.md),
[`boe_mortgage_approvals()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_approvals.md),
[`boe_mortgage_rates()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_rates.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
try(boe_money_supply(from = "2024-01-01", to = "2024-06-30"))
#> Downloading from the Bank of England.
#> # BoE [boe_money_supply]: 1 series [LPMAUYN] · 6 obs · 2024-01-31 to 2024-06-30 · freq=monthly
#>         date amount_gbp_m
#> 1 2024-01-31      3001625
#> 2 2024-02-29      3012179
#> 3 2024-03-31      3033980
#> 4 2024-04-30      3042196
#> 5 2024-05-31      3039413
#> 6 2024-06-30      3054379
options(op)
# }
```
