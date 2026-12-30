# The series behind the functions, and nine bond yields

The codes of the series behind the functions of this package, and of
nine yields on government bonds that
[`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md)
fetches by code. The Bank's database has thousands more.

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

  What to ask that function for, such as the currency or, for
  [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md),
  the code.

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Details

A par yield is the yield on a bond priced at its face value, here one
that pays interest twice a year. A zero-coupon yield is that on a single
payment at the end, and is continuously compounded. The Bank has no par
yields for index-linked bonds.

## Days that are wrong in the database

On some days the database repeats all the bond yields of an earlier day,
to the fourth decimal place. For par yields that is 29 days since 2006,
up to December 2026: on 19 June 2026 they had in fact risen by 0.10
percentage points. For zero-coupon yields it is ten days from April to
June 2019 and, for real ones, 28 November 2022, when they are more than
one percentage point too high. Single yields are out on other days, most
of them in 2006 to 2009, 2012 and 2013, and usually by less than 0.05
points. The five-year zero-coupon yield for 12 September 2003 is 0.42
points too high. The files that
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
reads have none of this. Use them for anything that depends on changes
from day to day.

## Examples

``` r
table(boe_series$category)
#> 
#>     consumer_credit      exchange_rates      interest_rates monetary_aggregates 
#>                   5                  27                  14                   2 
#>     mortgage_market 
#>                   6 
boe_series[grepl("mortgage", boe_series$title, ignore.case = TRUE), c("code", "title")]
#>       code                                                   title
#> 49 IUMBV34             Quoted 2-year fixed-rate mortgage (75% LTV)
#> 50 IUMBV37             Quoted 3-year fixed-rate mortgage (75% LTV)
#> 51 IUMBV42             Quoted 5-year fixed-rate mortgage (75% LTV)
#> 52 IUMTLMV Quoted revert-to rate mortgage (standard variable rate)
#> 53 LPMVTVU             Mortgage approvals for house purchase (NSA)
#> 54 LPMVTVX              Mortgage approvals for house purchase (SA)
```
