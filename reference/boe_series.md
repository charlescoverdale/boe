# The series that have their own function

The series that have their own function

## Usage

``` r
boe_series
```

## Format

A data frame with one row for each series:

- code:

  The Bank's series code, for
  [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md).

- title:

  What it is.

- category:

  `"interest_rates"`, `"exchange_rates"`, `"mortgage_market"`,
  `"consumer_credit"` or `"monetary_aggregates"`.

- frequency:

  `"daily"`, `"monthly"` or `"annual"`.

- unit:

  `"percent"`, `"millions_gbp"`, `"currency_per_gbp"`,
  `"currency_per_usd"`, `"index"` or `"count"`.

- start_date:

  First date in the database.

- seasonal_adjustment:

  `"SA"` (adjusted), `"NSA"` (not adjusted), or `NA`.

- helper:

  The function that returns it.

- option:

  What to ask that function for, such as the currency.

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Examples

``` r
table(boe_series$category)
#> 
#>     consumer_credit      exchange_rates      interest_rates monetary_aggregates 
#>                   5                  27                  14                   2 
#>     mortgage_market 
#>                   6 
```
