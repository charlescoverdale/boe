# Find a series in the catalogue

Looks through
[boe_series](https://charlescoverdale.github.io/boe/reference/boe_series.md),
the series that have their own function in this package. The Bank's
database holds thousands more: look for those at the [Interactive
Statistical Database](https://www.bankofengland.co.uk/boeapps/database/)
and fetch them with
[`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md).

## Usage

``` r
boe_search(query = NULL, category = NULL, frequency = NULL)
```

## Arguments

- query:

  Text to look for in the title and the code. Capitals do not matter.

- category:

  One or more of `"interest_rates"`, `"exchange_rates"`,
  `"mortgage_market"`, `"consumer_credit"` and `"monetary_aggregates"`.

- frequency:

  One or more of `"daily"`, `"monthly"` and `"annual"`.

## Value

The rows of
[boe_series](https://charlescoverdale.github.io/boe/reference/boe_series.md)
that match. With no arguments, all of them.

## Examples

``` r
boe_search("mortgage")[c("code", "title", "start_date")]
#>      code                                                   title start_date
#> 1 IUMBV34             Quoted 2-year fixed-rate mortgage (75% LTV) 1995-01-31
#> 2 IUMBV37             Quoted 3-year fixed-rate mortgage (75% LTV) 1995-01-31
#> 3 IUMBV42             Quoted 5-year fixed-rate mortgage (75% LTV) 1995-01-31
#> 4 IUMTLMV Quoted revert-to rate mortgage (standard variable rate) 1995-01-31
#> 5 LPMVTVU             Mortgage approvals for house purchase (NSA) 1993-04-30
#> 6 LPMVTVX              Mortgage approvals for house purchase (SA) 1993-04-30

# The currencies that boe_exchange_rate() takes
boe_search(category = "exchange_rates")$option
#>  [1] "AUD" "BRL" "CZK" "HUF" "PLN" "ILS" "ERI" "MYR" "THB" "CNY" "KRW" "TRY"
#> [13] "INR" "CAD" "DKK" "EUR" "HKD" "JPY" "NZD" "NOK" "CHF" "SGD" "SEK" "SAR"
#> [25] "TWD" "USD" "ZAR"
```
