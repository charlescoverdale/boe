# Exchange rates of the pound

Daily rates for 26 currencies, as units of foreign currency for one
pound, and the sterling index. Eleven currencies start in January 1975
and the others later: the table
[boe_series](https://charlescoverdale.github.io/boe/reference/boe_series.md)
lists them all with their first date.

## Usage

``` r
boe_exchange_rate(
  currency = "USD",
  from = "1975-01-02",
  to = Sys.Date(),
  cache = TRUE
)
```

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Arguments

- currency:

  One or more three-letter codes, such as `"USD"` or `c("EUR", "JPY")`.
  `"ERI"` is the sterling effective exchange rate index.

- from, to:

  First and last date, as a `Date` or as text with the year first
  (`"2020-01-31"`).

- cache:

  `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
  again.

## Value

A data frame with the columns `date`, `currency` and `rate`. A higher
rate means a stronger pound. For `"ERI"` it is an index, January 2005 =
100.

## Details

The Bank publishes the Czech koruna, Hungarian forint, Israeli shekel
and Brazilian real against the US dollar only. For these, the rate is
multiplied by that day's dollars per pound. This agrees with the Bank's
own daily rates page to within 0.01 per cent (the page leaves out the
real). Days without a dollar rate are left out.

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
try(boe_exchange_rate(c("USD", "EUR"), from = "2024-01-02", to = "2024-01-05"))
#> Downloading from the Bank of England.
#> # BoE [boe_exchange_rate]: 2 series [XUDLUSS,XUDLERS] · 8 obs · 2024-01-02 to 2024-01-05 · freq=daily
#>         date currency   rate
#> 1 2024-01-02      EUR 1.1536
#> 2 2024-01-03      EUR 1.1580
#> 3 2024-01-04      EUR 1.1591
#> 4 2024-01-05      EUR 1.1615
#> 5 2024-01-02      USD 1.2625
#> 6 2024-01-03      USD 1.2628
#> 7 2024-01-04      USD 1.2699
#> 8 2024-01-05      USD 1.2752
options(op)
# }
```
