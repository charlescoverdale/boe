# Consumer credit

What people owe on credit cards and other loans that are not mortgages,
at the end of each month, seasonally adjusted. Cards and other loans
start in March 1993 and the total in April 1993.

## Usage

``` r
boe_consumer_credit(
  type = c("total", "credit_card", "other"),
  from = "1993-03-01",
  to = Sys.Date(),
  cache = TRUE,
  include_student_loans = FALSE
)
```

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Arguments

- type:

  One or more of `"total"`, `"credit_card"` and `"other"`.

- from, to:

  First and last date, as a `Date` or as text with the year first
  (`"2020-01-31"`).

- cache:

  `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
  again.

- include_student_loans:

  `FALSE` leaves out the Student Loans Company, as in the Bank's monthly
  Money and Credit release. `TRUE` puts it in the total and in other
  loans, but the Bank updates those series only once a year, so the most
  recent months are missing. Credit cards are the same either way.

## Value

A data frame with the columns `date` (end of the month), `type` and
`amount_gbp_m` (millions of pounds).

## See also

Other credit and money:
[`boe_money_supply()`](https://charlescoverdale.github.io/boe/reference/boe_money_supply.md),
[`boe_mortgage_approvals()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_approvals.md),
[`boe_mortgage_rates()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_rates.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
try(boe_consumer_credit("credit_card", from = "2024-01-01", to = "2024-06-30"))
#> Downloading from the Bank of England.
#> # BoE [boe_consumer_credit]: 1 series [LPMVZRJ] · 6 obs · 2024-01-31 to 2024-06-30 · freq=monthly
#>         date        type amount_gbp_m
#> 1 2024-01-31 credit_card        69416
#> 2 2024-02-29 credit_card        69696
#> 3 2024-03-31 credit_card        70227
#> 4 2024-04-30 credit_card        70148
#> 5 2024-05-31 credit_card        70641
#> 6 2024-06-30 credit_card        70821
options(op)
# }
```
