# boe

[![CRAN
status](https://www.r-pkg.org/badges/version/boe)](https://CRAN.R-project.org/package=boe)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/boe)](https://cran.r-project.org/package=boe)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/boe)](https://CRAN.R-project.org/package=boe)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

**boe** brings Bank of England data into R as tidy data frames: Bank
Rate, SONIA, exchange rates, mortgage rates, credit and money, the full
fitted yield curves, every MPC vote, and the Monetary Policy Report
projections.

## What is the Bank of England?

The Bank of England is the United Kingdom’s central bank. Founded in
1694, it is responsible for setting monetary policy (including Bank
Rate), issuing banknotes, supervising the banking system, and
maintaining financial stability. Its Monetary Policy Committee meets
eight times a year to set the interest rate that ripples through every
mortgage, savings account, and bond in the UK economy.

The Bank publishes thousands of time series in its [Interactive
Statistical
Database](https://www.bankofengland.co.uk/boeapps/database/), covering
interest rates, exchange rates, money and credit, gilt yields and
mortgages. The fitted yield curves, the MPC’s voting record and the
Monetary Policy Report projections are separate Excel files. boe reads
them all.

## How is this different from existing packages?

The [`bbk`](https://cran.r-project.org/package=bbk) package reads the
databases of more than twenty central banks. For the Bank of England it
fetches series by code. Use it if you need many central banks and know
the codes.

boe covers one central bank in depth. It has named, documented functions
for the series people use most, so you don’t need to know that Bank Rate
is `IUDBEDR` or that a two-year fixed mortgage rate is `IUMBV34`. It
also reads the files that are not in the database:

- [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md):
  the fitted yield curves at every maturity, for nominal gilts (from
  1979), index-linked gilts and implied inflation (from 1985), overnight
  index swaps (from 2009) and commercial bank liabilities (1990 to
  2021). `segment = "short"` gives monthly steps out to five years.
  [`boe_curve_panel()`](https://charlescoverdale.github.io/boe/reference/boe_curve_panel.md)
  returns one column per maturity.
- [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)
  and
  [`boe_mpc_decisions()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_decisions.md):
  how each member voted, and every change in Bank Rate, since 1997.
- [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md):
  the projections in every report since 2004.

## Why does this package exist?

The data is free, but reading it from a script means knowing the series
codes, building URLs with dates like `01/Jan/2020`, and spotting error
pages that arrive with a normal status code. boe does that for you.

``` r

# Without this package
url <- paste0(
  "https://www.bankofengland.co.uk/boeapps/database/",
  "_iadb-fromshowcolumns.asp?csv.x=yes",
  "&SeriesCodes=IUDBEDR&UsingCodes=Y&CSVF=TN",
  "&Datefrom=01/Jan/2020&Dateto=01/Jan/2025"
)
raw <- read.csv(url)
# ... parse dates, rename columns, handle errors ...

# With this package
library(boe)
boe_bank_rate(from = "2020-01-01")
```

------------------------------------------------------------------------

## Installation

``` r

install.packages("boe")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/boe")
```

------------------------------------------------------------------------

## Functions

**Data access:**

| Function | Description | From | To |
|----|----|----|----|
| [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md) | Any series in the database, by code | 1963 | Present |
| [`boe_bank_rate()`](https://charlescoverdale.github.io/boe/reference/boe_bank_rate.md) | Official Bank Rate (daily or monthly) | 1975 | Present |
| [`boe_sonia()`](https://charlescoverdale.github.io/boe/reference/boe_sonia.md) | SONIA risk-free reference rate (daily, monthly, or annual) | 1997 | Present |
| [`boe_yield_curve()`](https://charlescoverdale.github.io/boe/reference/boe_yield_curve.md) | Nominal and real gilt yields at 5, 10 and 20 years | 1982 | Present |
| [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md) | Fitted curves at every maturity (nominal, real, inflation, OIS, commercial bank liability; spot or forward; standard or short end) | 1979 | Present |
| [`boe_curve_panel()`](https://charlescoverdale.github.io/boe/reference/boe_curve_panel.md) | The same curves, one column per chosen maturity | 1979 | Present |
| [`boe_exchange_rate()`](https://charlescoverdale.github.io/boe/reference/boe_exchange_rate.md) | Daily spot rates per pound for 26 currencies, and the sterling index | 1975 | Present |
| [`boe_mortgage_rates()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_rates.md) | Quoted mortgage rates (2yr/3yr/5yr fixed, SVR) | 1995 | Present |
| [`boe_mortgage_approvals()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_approvals.md) | Monthly mortgage approvals for house purchase | 1993 | Present |
| [`boe_consumer_credit()`](https://charlescoverdale.github.io/boe/reference/boe_consumer_credit.md) | Consumer credit outstanding (total, cards, other; excluding student loans by default) | 1993 | Present |
| [`boe_money_supply()`](https://charlescoverdale.github.io/boe/reference/boe_money_supply.md) | M4 broad money amounts outstanding | 1982 | Present |

**Monetary policy:**

| Function | Description | From | To |
|----|----|----|----|
| [`boe_mpc_decisions()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_decisions.md) | MPC rate-change events: date, new rate, change in bps, direction | 1997 | Present |
| [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md) | Full MPC voting record, one row per (meeting, member): rate, direction and dissent flag | 1997 | Present |
| [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md) | Monetary Policy Report forecast paths (CPI inflation, GDP growth, GDP level, unemployment, Bank Rate), plus scenario paths from April 2026 | 2004 | Present |

**Discovery:**

| Function | Description |
|----|----|
| `boe_series` | Exported catalogue of every wrapped series (code, title, category, frequency, unit, start date) |
| [`boe_search()`](https://charlescoverdale.github.io/boe/reference/boe_search.md) | Keyword search over `boe_series` |
| [`boe_browse()`](https://charlescoverdale.github.io/boe/reference/boe_browse.md) | Filter `boe_series` by category or frequency |
| [`list_exchange_rates()`](https://charlescoverdale.github.io/boe/reference/list_exchange_rates.md) | Currency codes available to [`boe_exchange_rate()`](https://charlescoverdale.github.io/boe/reference/boe_exchange_rate.md) |

**Cache:**

| Function | Description |
|----|----|
| [`boe_cache_info()`](https://charlescoverdale.github.io/boe/reference/boe_cache_info.md) | Report cache directory, file count, total size |
| [`clear_cache()`](https://charlescoverdale.github.io/boe/reference/clear_cache.md) | Delete locally cached data files |

------------------------------------------------------------------------

## Examples

### What is Bank Rate today?

``` r

library(boe)

# Bank Rate since 2000
br <- boe_bank_rate(from = "2000-01-01")
tail(br, 6)
#> # BoE [boe_bank_rate]: 1 series [IUDBEDR] · 6 obs · 2000-01-01 to 2026-12-26 · freq=daily
#>            date rate_pct
#> 6813 2026-12-16        4
#> 6814 2026-12-17        4
#> 6815 2026-12-18        4
#> 6816 2026-12-21        4
#> 6817 2026-12-22        4
#> 6818 2026-12-23        4
```

### How has sterling moved against other currencies?

``` r

# GBP/USD and GBP/EUR
fx <- boe_exchange_rate(c("USD", "EUR"), from = "2024-01-01", to = "2024-01-31")
head(fx, 6)
#> # BoE [boe_exchange_rate]: 2 series [XUDLUSS,XUDLERS] · 6 obs · 2024-01-01 to 2024-01-31 · freq=daily
#>         date currency   rate
#> 1 2024-01-02      EUR 1.1536
#> 2 2024-01-03      EUR 1.1580
#> 3 2024-01-04      EUR 1.1591
#> 4 2024-01-05      EUR 1.1615
#> 5 2024-01-08      EUR 1.1623
#> 6 2024-01-09      EUR 1.1636

# Every currency available
list_exchange_rates()
#>    currency                            description boe_code quoted_per
#> 1       USD                              US Dollar  XUDLUSS        GBP
#> 2       EUR                                   Euro  XUDLERS        GBP
#> 3       JPY                           Japanese Yen  XUDLJYS        GBP
#> 4       CHF                            Swiss Franc  XUDLSFS        GBP
#> 5       AUD                      Australian Dollar  XUDLADS        GBP
#> 6       CAD                        Canadian Dollar  XUDLCDS        GBP
#> 7       NZD                     New Zealand Dollar  XUDLNDS        GBP
#> 8       SEK                          Swedish Krona  XUDLSKS        GBP
#> 9       NOK                        Norwegian Krone  XUDLNKS        GBP
#> 10      DKK                           Danish Krone  XUDLDKS        GBP
#> 11      CNY                           Chinese Yuan XUDLBK89        GBP
#> 12      INR                           Indian Rupee XUDLBK97        GBP
#> 13      HKD                       Hong Kong Dollar  XUDLHDS        GBP
#> 14      SGD                       Singapore Dollar  XUDLSGS        GBP
#> 15      KRW                       South Korean Won XUDLBK93        GBP
#> 16      ZAR                     South African Rand  XUDLZRS        GBP
#> 17      TRY                           Turkish Lira XUDLBK95        GBP
#> 18      PLN                           Polish Zloty XUDLBK47        GBP
#> 19      CZK                           Czech Koruna XUDLBK27        USD
#> 20      HUF                       Hungarian Forint XUDLBK35        USD
#> 21      ILS                         Israeli Shekel XUDLBK65        USD
#> 22      SAR                            Saudi Riyal  XUDLSRS        GBP
#> 23      THB                              Thai Baht XUDLBK87        GBP
#> 24      TWD                          Taiwan Dollar  XUDLTWS        GBP
#> 25      BRL                         Brazilian Real XUDLB8KL        USD
#> 26      MYR                      Malaysian Ringgit XUDLBK83        GBP
#> 27      ERI Sterling Effective Exchange Rate Index XUDLBK67       <NA>
```

### What are gilt yields doing?

``` r

# 10-year nominal gilt yield
yc <- boe_yield_curve(from = "2024-01-01", to = "2024-01-31", maturity = "10yr")
head(yc, 5)
#> # BoE [boe_yield_curve]: 1 series [IUDMNPY] · 5 obs · 2024-01-01 to 2024-01-31 · freq=daily
#>         date maturity yield_pct
#> 1 2024-01-02     10yr    3.7190
#> 2 2024-01-03     10yr    3.7638
#> 3 2024-01-04     10yr    3.8006
#> 4 2024-01-05     10yr    3.8398
#> 5 2024-01-08     10yr    3.8619

# All three maturities, for real yields
real <- boe_yield_curve(from = "2024-01-01", type = "real", measure = "zero_coupon")
tail(real, 3)
#> # BoE [boe_yield_curve]: 3 series [IUDSRZC,IUDMRZC,IUDLRZC] · 3 obs · 2024-01-01 to 2026-12-26 · freq=daily
#>            date maturity yield_pct
#> 2254 2026-12-17      5yr    1.3808
#> 2255 2026-12-17     10yr    1.9280
#> 2256 2026-12-17     20yr    2.4164
```

### The full Anderson-Sleath fitted curve

For the complete yield curve at every published maturity (typically 0.5
years to 25 or 40 years, in 0.5-year steps), use
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md).
This parses the BoE’s published Excel archive and covers five curves:
nominal gilt, real (index-linked) gilt, implied inflation (breakeven),
overnight index swap (OIS), and the commercial bank liability curve
(BLC). Each curve is published in two segments: the standard curve and a
separately fitted short end (monthly steps out to five years), reached
with `segment = "short"`. Rates are continuously compounded, and the
inflation curve is implied RPI inflation. The Bank stopped publishing
the BLC curve at the end of 2021.

``` r

# Latest nominal spot curve at all maturities
nc <- boe_curve(curve = "nominal", measure = "spot")
head(nc, 6)
#> # BoE [boe_curve]: 1 series [AS_NOMINAL_SPOT] · 6 obs · 2026-12-01 to 2026-12-17 · freq=daily
#>         date maturity_years rate_pct
#> 1 2026-12-01            0.5 4.338673
#> 2 2026-12-01            1.0 4.484743
#> 3 2026-12-01            1.5 4.630023
#> 4 2026-12-01            2.0 4.721882
#> 5 2026-12-01            2.5 4.777382
#> 6 2026-12-01            3.0 4.813085

# Short end of the OIS forward curve: the path for Bank Rate that markets
# expect, in monthly steps out to five years
path <- boe_curve(curve = "ois", measure = "forward", segment = "short")
tail(path[path$maturity_years %in% 1:5, ], 5)
#> # BoE [boe_curve]: 1 series [AS_OIS_FORWARD_SHORT] · 5 obs · 2026-12-01 to 2026-12-17 · freq=daily
#>           date maturity_years rate_pct
#> 732 2026-12-17              1 4.635423
#> 744 2026-12-17              2 4.503712
#> 756 2026-12-17              3 4.346096
#> 768 2026-12-17              4 4.339928
#> 780 2026-12-17              5 4.409822
```

Requires the `readxl` package (loaded lazily). Reference: Anderson and
Sleath (2001), *New estimates of the UK real and nominal yield curves*,
Bank of England Working Paper No. 126.

### What are mortgage rates right now?

``` r

# All mortgage rate types
mr <- boe_mortgage_rates(from = "2023-01-01")

# Latest month's rates
mr[mr$date == max(mr$date), ]
#> # BoE [boe_mortgage_rates]: 4 series [IUMBV34,IUMBV37,IUMBV42,IUMTLMV] · 4 obs · 2023-01-01 to 2026-12-26 · freq=monthly
#>           date      type rate_pct
#> 47  2026-11-30 2yr_fixed     5.30
#> 94  2026-11-30 3yr_fixed     5.16
#> 141 2026-11-30 5yr_fixed     5.17
#> 188 2026-11-30       svr     6.73
```

### How active is the housing market?

``` r

# Monthly mortgage approvals - a leading indicator of housing activity
ma <- boe_mortgage_approvals(from = "2019-01-01")
tail(ma, 6)
#> # BoE [boe_mortgage_approvals]: 1 series [LPMVTVX] · 6 obs · 2019-01-01 to 2026-12-26 · freq=monthly
#>          date approvals
#> 89 2026-05-31     56353
#> 90 2026-06-30     58114
#> 91 2026-07-31     55998
#> 92 2026-08-31     54972
#> 93 2026-09-30     53668
#> 94 2026-10-31     54419
```

### How much are households borrowing?

``` r

# Total consumer credit outstanding (the monthly headline measure,
# excluding student loans)
cc <- boe_consumer_credit(type = "total", from = "2026-01-01")
tail(cc, 6)
#> # BoE [boe_consumer_credit]: 1 series [LPMBI2O] · 6 obs · 2026-01-01 to 2026-12-26 · freq=monthly
#>          date  type amount_gbp_m
#> 5  2026-05-31 total       255077
#> 6  2026-06-30 total       256504
#> 7  2026-07-31 total       257834
#> 8  2026-08-31 total       259776
#> 9  2026-09-30 total       261086
#> 10 2026-10-31 total       262587

# The measure that includes student loans is updated only once a year, when
# the Student Loans Company publishes its data
tail(boe_consumer_credit(type = "total", include_student_loans = TRUE), 1)
#> # BoE [boe_consumer_credit]: 1 series [LPMVZRI] · 1 obs · 1993-03-01 to 2026-12-26 · freq=monthly
#>           date  type amount_gbp_m
#> 396 2026-03-31 total       576654
```

### How much money is in the economy?

``` r

# M4 amounts outstanding
m4 <- boe_money_supply(from = "2024-01-01")
tail(m4, 6)
#> # BoE [boe_money_supply]: 1 series [LPMAUYN] · 6 obs · 2024-01-01 to 2026-12-26 · freq=monthly
#>          date amount_gbp_m
#> 29 2026-05-31      3279816
#> 30 2026-06-30      3306568
#> 31 2026-07-31      3299050
#> 32 2026-08-31      3308286
#> 33 2026-09-30      3309119
#> 34 2026-10-31      3314919
```

### What is the risk-free rate?

``` r

# SONIA replaced LIBOR as the UK's benchmark interest rate
sonia <- boe_sonia(from = "2024-01-01", to = "2024-01-31")
head(sonia, 6)
#> # BoE [boe_sonia]: 1 series [IUDSOIA] · 6 obs · 2024-01-01 to 2024-01-31 · freq=daily
#>         date rate_pct
#> 1 2024-01-02   5.1863
#> 2 2024-01-03   5.1863
#> 3 2024-01-04   5.1870
#> 4 2024-01-05   5.1869
#> 5 2024-01-08   5.1869
#> 6 2024-01-09   5.1867

# Monthly or annual average
boe_sonia(from = "2020-01-01", frequency = "annual")
#> # BoE [boe_sonia]: 1 series [IUAASOIA] · 6 obs · 2020-01-01 to 2026-12-26 · freq=annual
#>         date rate_pct
#> 1 2020-12-31   0.1888
#> 2 2021-12-31   0.0547
#> 3 2022-12-31   1.4048
#> 4 2023-12-31   4.6136
#> 5 2024-12-31   5.0562
#> 6 2025-12-31   4.2150
```

### Fetching any series by code

``` r

# Codes are listed at https://www.bankofengland.co.uk/boeapps/database/
# Several can go in one call: Bank Rate and SONIA
boe_get(c("IUDBEDR", "IUDSOIA"), from = "2024-01-01", to = "2024-01-03")
#> # BoE [boe_get]: 2 series [IUDBEDR,IUDSOIA] · 4 obs · 2024-01-01 to 2024-01-03
#>         date    code  value
#> 1 2024-01-02 IUDBEDR 5.2500
#> 2 2024-01-03 IUDBEDR 5.2500
#> 3 2024-01-02 IUDSOIA 5.1863
#> 4 2024-01-03 IUDSOIA 5.1863
```

### Tracking MPC decisions and votes

``` r

# Every Bank Rate change since 1997
decisions <- boe_mpc_decisions()
tail(decisions, 5)
#> # BoE [boe_mpc_decisions]: 1 series [IUDBEDR] · 5 obs · 1997-06-06 to 2026-12-26 · freq=decision
#>          date new_rate_pct prev_rate_pct change_bps direction
#> 67 2025-02-06         4.50          4.75        -25       cut
#> 68 2025-05-08         4.25          4.50        -25       cut
#> 69 2025-08-07         4.00          4.25        -25       cut
#> 70 2025-12-18         3.75          4.00        -25       cut
#> 71 2026-11-05         4.00          3.75         25      hike

# Full voting record: who dissented, and how
votes <- boe_mpc_votes()
tail(subset(votes, dissent), 6)
#> # BoE: 6 obs
#>            date            member member_vote_pct     vote decision_pct dissent
#> 2795 2026-09-17      Megan Greene            4.00 increase         3.75    TRUE
#> 2800 2026-11-05  Catherine L Mann            4.25 increase         4.00    TRUE
#> 2809 2026-12-17  Catherine L Mann            4.25 increase         4.00    TRUE
#> 2810 2026-12-17 Clare Lombardelli            4.25 increase         4.00    TRUE
#> 2812 2026-12-17          Huw Pill            4.25 increase         4.00    TRUE
#> 2813 2026-12-17      Megan Greene            4.25 increase         4.00    TRUE

# How often has Catherine L Mann dissented?
mann <- subset(votes, member == "Catherine L Mann")
table(mann$dissent)
#> 
#> FALSE  TRUE 
#>    23    20
```

### Forecasts from the Monetary Policy Report

From April 2026 the Bank publishes scenarios as well as, or instead of,
a central projection.
[`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
puts all of its databank formats into one table. The `scenario` column
names the scenario, and is `NA` for central projections. Each path
starts with past data: `projection` is `TRUE` for the quarters that were
still a projection when the report came out.

``` r

# CPI inflation: every report's central projection, and the latest scenarios
cpi <- boe_mpr_forecasts(series = "cpi_inflation")

subset(cpi, !is.na(scenario) & horizon == "2027 Q1")
#> # BoE: 3 obs
#>            date horizon horizon_date        series                   scenario value projection
#> 5617 2026-11-01 2027 Q1   2027-01-01 cpi_inflation Adverse Inflation Scenario   5.0       TRUE
#> 5618 2026-11-01 2027 Q1   2027-01-01 cpi_inflation   Memo: central projection   4.4       TRUE
#> 5619 2026-11-01 2027 Q1   2027-01-01 cpi_inflation     Weaker Demand Scenario   4.4       TRUE

# Without an argument: the five main series
unique(boe_mpr_forecasts()$series)
#> [1] "cpi_inflation" "bank_rate"     "gdp_growth"    "gdp_level"     "unemployment"
```

Requires the `readxl` package. CPI inflation projections go back to
February 2004, Bank Rate to November 2004, GDP to August 2007 and
unemployment to August 2013. Ask for a past report with `month` and
`year`.

### Searching for a series

``` r

# Search the catalogue by keyword
boe_search("mortgage")[c("code", "title", "start_date", "helper")]
#>      code                                                   title start_date                 helper
#> 1 IUMBV34             Quoted 2-year fixed-rate mortgage (75% LTV) 1995-01-31     boe_mortgage_rates
#> 2 IUMBV37             Quoted 3-year fixed-rate mortgage (75% LTV) 1995-01-31     boe_mortgage_rates
#> 3 IUMBV42             Quoted 5-year fixed-rate mortgage (75% LTV) 1995-01-31     boe_mortgage_rates
#> 4 IUMTLMV Quoted revert-to rate mortgage (standard variable rate) 1995-01-31     boe_mortgage_rates
#> 5 LPMVTVU             Mortgage approvals for house purchase (NSA) 1993-04-30 boe_mortgage_approvals
#> 6 LPMVTVX              Mortgage approvals for house purchase (SA) 1993-04-30 boe_mortgage_approvals

# The catalogue is a data frame
table(boe_series$category)
#> 
#>     consumer_credit      exchange_rates      interest_rates monetary_aggregates     mortgage_market 
#>                   5                  27                  14                   2                   6
```

### Provenance

Every result from a `boe_*()` function is a `boe_tbl` (a data frame with
attached metadata). Printing shows one line on where the data came from.
In every other way it is a normal data frame.

``` r

boe_bank_rate(from = "2026-01-01", frequency = "monthly")
#> # BoE [boe_bank_rate]: 1 series [IUMABEDR] · 11 obs · 2026-01-01 to 2026-12-26 · freq=monthly
#>          date rate_pct
#> 1  2026-01-31   3.7500
#> 2  2026-02-28   3.7500
#> 3  2026-03-31   3.7500
#> 4  2026-04-30   3.7500
#> 5  2026-05-31   3.7500
#> 6  2026-06-30   3.7500
#> 7  2026-07-31   3.7500
#> 8  2026-08-31   3.7500
#> 9  2026-09-30   3.7500
#> 10 2026-10-31   3.7500
#> 11 2026-11-30   3.9643
```

## Caching

Each download is kept in your user cache directory, so running the same
call again does not fetch it again. Copies are replaced after 24 hours
for the latest yield curves and the Monetary Policy Report databank, and
after 30 days for database queries and the yield curve archives. Set
`options(boe.cache_ttl_h = Inf)` to keep the database queries unchanged
for a reproducible run.

``` r

# Where the cache is, how many files it holds, and their size and dates
boe_cache_info()

# Force a fresh download
boe_bank_rate(from = "2020-01-01", cache = FALSE)

# Remove files older than 7 days
clear_cache(max_age_days = 7)

# Remove all cached files
clear_cache()
```

------------------------------------------------------------------------

## Related packages

| Package | Description |
|----|----|
| [`ons`](https://github.com/charlescoverdale/ons) | UK Office for National Statistics data |
| [`hmrc`](https://github.com/charlescoverdale/hmrc) | HM Revenue & Customs tax data |
| [`obr`](https://github.com/charlescoverdale/obr) | Office for Budget Responsibility fiscal forecasts |
| [`fred`](https://github.com/charlescoverdale/fred) | US Federal Reserve (FRED) data |
| [`readecb`](https://github.com/charlescoverdale/readecb) | European Central Bank data |
| [`yieldcurves`](https://github.com/charlescoverdale/yieldcurves) | Yield curve fitting (Nelson-Siegel, Svensson) |
| [`mpshock`](https://github.com/charlescoverdale/mpshock) | Monetary policy shock series (US/UK/AU) |
| [`inflationkit`](https://github.com/charlescoverdale/inflationkit) | Inflation analysis (decomposition, persistence, Phillips curve) |
| [`nowcast`](https://github.com/charlescoverdale/nowcast) | Economic nowcasting (bridge equations) |

------------------------------------------------------------------------

## Issues

Please report bugs or requests at
<https://github.com/charlescoverdale/boe/issues>.

## Keywords

Bank of England, BoE, interest rates, bank rate, SONIA, yield curve,
exchange rates, mortgage rates, consumer credit, money supply, monetary
policy, UK economic data, R package
