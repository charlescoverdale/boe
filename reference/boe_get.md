# Get any series from the Bank of England's database

Give one or more series codes and get their values.
[boe_series](https://charlescoverdale.github.io/boe/reference/boe_series.md)
has the codes behind the other functions. Find any other in the
[Interactive Statistical
Database](https://www.bankofengland.co.uk/boeapps/database/).

## Usage

``` r
boe_get(series_codes, from = "1963-01-01", to = Sys.Date(), cache = TRUE)
```

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Arguments

- series_codes:

  One or more series codes, such as `"IUDBEDR"`. At most 300.

- from, to:

  First and last date, as a `Date` or as text with the year first
  (`"2020-01-31"`). The database starts on 1 January 1963.

- cache:

  `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
  again.

## Value

A data frame with one row for each series and date:

- date:

  Date.

- code:

  The series code.

- value:

  The value, in the units of the series.

It has no rows, and there is a warning, if the Bank has no data in the
range. Printing shows a line on where the data came from.

## Details

On some days the database repeats the bond yields of an earlier day.
[boe_series](https://charlescoverdale.github.io/boe/reference/boe_series.md)
says which.

Each answer is saved and used again for 30 days, or for the number of
hours in `options(boe.cache_ttl_h = )`. If `to` is in the last 180 days
or later, the copy is used for a day, because new figures may still come
out for that range.

## See also

[boe_series](https://charlescoverdale.github.io/boe/reference/boe_series.md)
for the codes behind the other functions.

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
# Bank Rate and SONIA side by side
try(boe_get(c("IUDBEDR", "IUDSOIA"), from = "2024-01-02", to = "2024-01-05"))
#> Downloading from the Bank of England.
#> # BoE [boe_get]: 2 series [IUDBEDR,IUDSOIA] · 8 obs · 2024-01-02 to 2024-01-05
#>         date    code  value
#> 1 2024-01-02 IUDBEDR 5.2500
#> 2 2024-01-03 IUDBEDR 5.2500
#> 3 2024-01-04 IUDBEDR 5.2500
#> 4 2024-01-05 IUDBEDR 5.2500
#> 5 2024-01-02 IUDSOIA 5.1863
#> 6 2024-01-03 IUDSOIA 5.1863
#> 7 2024-01-04 IUDSOIA 5.1870
#> 8 2024-01-05 IUDSOIA 5.1869
options(op)
# }
```
