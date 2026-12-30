# Gilt yields at 5, 10 and 20 years

Daily yields on UK government bonds at three maturities, from the
database. For every maturity use
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md).

## Usage

``` r
boe_yield_curve(
  from = "2000-01-01",
  to = Sys.Date(),
  maturity = c("5yr", "10yr", "20yr"),
  type = c("nominal", "real"),
  measure = c("par_yield", "zero_coupon"),
  cache = TRUE
)
```

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Arguments

- from, to:

  First and last date, as a `Date` or as text with the year first
  (`"2020-01-31"`).

- maturity:

  One or more of `"5yr"`, `"10yr"` and `"20yr"`.

- type:

  `"nominal"`, or `"real"` for index-linked gilts.

- measure:

  `"par_yield"`, the yield on a bond priced at its face value, or
  `"zero_coupon"`, the yield on a single payment at that date. Real
  yields are published as zero-coupon only.

- cache:

  `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
  again.

## Value

A data frame with the columns `date`, `maturity` and `yield_pct` (per
cent).

## Details

Nominal par yields start in 1993 (5 and 10 years) and 2000 (20 years),
nominal zero-coupon yields in 1982 and 1992, and real ones in 1985 and
1996. Zero-coupon yields are continuously compounded. Par yields are for
bonds that pay interest twice a year.

## Days that are wrong in the database

On some days the database repeats all the yields of an earlier day, to
the fourth decimal place. For par yields that is 29 days since 2006, up
to December 2026: on 19 June 2026 they had in fact risen by 0.10
percentage points. For zero-coupon yields it is ten days from April to
June 2019 and, for real ones, 28 November 2022, when they are more than
one percentage point too high. If you ask for all three maturities, a
message says how many such days there are. For that, the 90 days before
`from` are fetched too.

Single yields are out on other days, most of them in 2006 to 2009, 2012
and 2013, and usually by less than 0.05 points. The five-year
zero-coupon yield for 12 September 2003 is 0.42 points too high. The
Bank's curve files, which
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
reads, have none of this. Use them for anything that depends on changes
from day to day.

## See also

Other interest rates:
[`boe_bank_rate()`](https://charlescoverdale.github.io/boe/reference/boe_bank_rate.md),
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md),
[`boe_sonia()`](https://charlescoverdale.github.io/boe/reference/boe_sonia.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
try(boe_yield_curve(from = "2024-01-02", to = "2024-01-05"))
#> Downloading from the Bank of England.
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> # BoE [boe_yield_curve]: 3 series [IUDSNPY,IUDMNPY,IUDLNPY] · 12 obs · 2024-01-02 to 2024-01-05 · freq=daily
#>          date maturity yield_pct
#> 1  2024-01-02      5yr    3.4430
#> 2  2024-01-02     10yr    3.7190
#> 3  2024-01-02     20yr    4.0120
#> 4  2024-01-03      5yr    3.5003
#> 5  2024-01-03     10yr    3.7638
#> 6  2024-01-03     20yr    4.0613
#> 7  2024-01-04      5yr    3.5496
#> 8  2024-01-04     10yr    3.8006
#> 9  2024-01-04     20yr    4.0865
#> 10 2024-01-05      5yr    3.6067
#> 11 2024-01-05     10yr    3.8398
#> 12 2024-01-05     20yr    4.1090
options(op)
# }
```
