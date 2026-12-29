# boe

Download interest rates, exchange rates, yield curves, votes and
forecasts from the Bank of England into R.

## Nine people set the price of money. Their data is free, if you can find it.

Eight times a year, the nine members of the Bank of England’s Monetary
Policy Committee vote on one number. Bank Rate then works its way into
mortgages, savings accounts and government borrowing across the UK.

The Bank, founded in 1694, publishes the evidence: what each member
voted for, what it expects for inflation, what markets expect of it, and
thousands of series on money and credit. But they are spread over its
website, each with its own quirks:

- **The database** knows series by code. Bank Rate is `IUDBEDR`, and a
  two-year fixed mortgage is `IUMBV34`. Get one code wrong and it sends
  a web page in place of the data
- **Exchange rates** are not all the same way round. Most are per pound,
  but the Czech koruna, Hungarian forint, Israeli shekel and Brazilian
  real are per US dollar
- **The yield curves** are Excel workbooks inside zip files, one for
  each run of years
- **The forecasts** are in a workbook that the Bank redesigned twice in
  2026

`boe` puts all of this behind a few functions. It finds the current
file, checks that it is what it should be, saves it, and returns a data
frame.

## How is this different from what already exists?

You can ask the database yourself. For one series that looks like this:

``` r

# Without boe
url <- paste0(
  "https://www.bankofengland.co.uk/boeapps/database/_iadb-fromshowcolumns.asp",
  "?csv.x=yes&UsingCodes=Y&CSVF=TN&SeriesCodes=IUMBV34",
  "&Datefrom=01/Jan/2015&Dateto=31/Dec/2026"
)
raw <- read.csv(url)                                  # columns DATE and IUMBV34
raw$DATE <- as.Date(raw$DATE, format = "%d %b %Y")    # fails if R is not in English
# ... check that it was data and not an error page ...

# With boe
fixed <- boe_mortgage_rates("2yr_fixed", from = "2015-01-01")
```

[bbk](https://CRAN.R-project.org/package=bbk) by Maximilian Mücke reads
the databases of more than twenty central banks, and
[pdfetch](https://CRAN.R-project.org/package=pdfetch) by Abiel Reinhart
covers eleven sources, from the US Federal Reserve to Eurostat. Both can
fetch a Bank of England series if you know its code. Use them to compare
countries. `boe` covers one central bank in more depth: common series by
name, and the full yield curves, votes and forecasts, which are not in
the database.

## Installation

``` r

install.packages("boe")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/boe")
```

This page describes the development version. The [change
log](https://charlescoverdale.github.io/boe/news/) lists what differs
from the version on CRAN, where `boe_exchange_rate("USD")` is upside
down.

## Examples

Where are mortgage rates going? Each example adds a piece to the answer.

### 1. How closely do mortgages follow Bank Rate?

``` r

library(boe)

fixed <- boe_mortgage_rates("2yr_fixed", from = "2015-01-01")
bank  <- boe_bank_rate(from = "2015-01-01")

par(mar = c(2.5, 4, 2.5, 1), las = 1, bty = "l")
plot(bank$date, bank$rate_pct, type = "s", lwd = 2, col = "#1f4e79",
     ylim = c(0, 8), yaxs = "i", xlab = "", ylab = "Per cent")
lines(fixed$date, fixed$rate_pct, lwd = 2, col = "#c0504d")
legend("topleft", c("Two-year fixed mortgage", "Bank Rate"), lwd = 2,
       col = c("#c0504d", "#1f4e79"), bty = "n")
title("Average advertised mortgage rate and Bank Rate", adj = 0, font.main = 1)
```

![Line chart of Bank Rate and the average advertised rate on a two-year
fixed mortgage since 2015](reference/figures/README-mortgages-1.png)

Not closely. Between August and October 2022 the mortgage rate rose from
3.60 to 5.99 per cent, while Bank Rate went from 1.75 to 2.25. Lenders
price a fixed rate on where they think Bank Rate is going.

### 2. So where do markets think it is going?

Banks trade on that question every day, in overnight index swaps. The
Bank turns their prices into a curve, and its short end shows the path
month by month:

``` r

path <- boe_curve("ois", "forward", segment = "short")
path <- path[path$date == max(path$date), ]
path[path$maturity_years %in% c(0.5, 1, 2, 3, 5), ]
#> # BoE [boe_curve]: 1 series [AS_OIS_FORWARD_SHORT] · 5 obs · 2026-12-01 to 2026-12-17 · freq=daily
#>           date maturity_years rate_pct
#> 726 2026-12-17            0.5 4.445133
#> 732 2026-12-17            1.0 4.635423
#> 744 2026-12-17            2.0 4.503712
#> 756 2026-12-17            3.0 4.346096
#> 780 2026-12-17            5.0 4.409822
```

Bank Rate is 4.00 per cent. On 17 December 2026 markets had the
overnight rate reaching 4.65 per cent, in about 14 months. For the curve
of government bonds, or of the inflation that markets price in, change
the first argument.

### 3. What does the Bank itself expect?

Each Monetary Policy Report has a projection for inflation, and Bank
Rate is set with an eye on it:

``` r

cpi <- boe_mpr_forecasts("cpi_inflation")

latest <- subset(cpi, date == max(date) & projection & is.na(scenario))
latest[c(1, 5, 9), c("date", "horizon", "value")]
#>            date horizon value
#> 5616 2026-11-01 2026 Q4   3.8
#> 5632 2026-11-01 2027 Q4   4.0
#> 5648 2026-11-01 2028 Q4   2.0
```

In November 2026 the Bank expected inflation of 3.8 per cent that
quarter, and 2.0 per cent two years later, in line with its 2 per cent
target. The table holds every central projection since 2004, so you can
check how past projections turned out. `scenario` is `NA` for the Bank’s
central projection.

### 4. Does everybody on the Committee agree?

``` r

votes <- boe_mpc_votes()
last_vote <- votes[votes$date == max(votes$date), ]
last_vote[c("date", "member", "member_vote_pct", "vote", "dissent")]
#>            date            member member_vote_pct     vote dissent
#> 2807 2026-12-17       Alan Taylor            4.00 maintain   FALSE
#> 2808 2026-12-17     Andrew Bailey            4.00 maintain   FALSE
#> 2809 2026-12-17  Catherine L Mann            4.25 increase    TRUE
#> 2810 2026-12-17 Clare Lombardelli            4.25 increase    TRUE
#> 2811 2026-12-17      Dave Ramsden            4.00 maintain   FALSE
#> 2812 2026-12-17          Huw Pill            4.25 increase    TRUE
#> 2813 2026-12-17      Megan Greene            4.25 increase    TRUE
#> 2814 2026-12-17     Sarah Breeden            4.00 maintain   FALSE
#> 2815 2026-12-17     Swati Dhingra            4.00 maintain   FALSE
```

No. At the last meeting four of the nine voted against the decision to
set Bank Rate at 4.00 per cent. The record goes back to the first
meeting in June 1997.

### 5. What about everything else?

Any series in the database works by its code. Look in the catalogue, or
on the [Bank’s
website](https://www.bankofengland.co.uk/boeapps/database/):

``` r

boe_search("mortgage")[c("code", "title", "start_date")]
#>      code                                                   title start_date
#> 1 IUMBV34             Quoted 2-year fixed-rate mortgage (75% LTV) 1995-01-31
#> 2 IUMBV37             Quoted 3-year fixed-rate mortgage (75% LTV) 1995-01-31
#> 3 IUMBV42             Quoted 5-year fixed-rate mortgage (75% LTV) 1995-01-31
#> 4 IUMTLMV Quoted revert-to rate mortgage (standard variable rate) 1995-01-31
#> 5 LPMVTVU             Mortgage approvals for house purchase (NSA) 1993-04-30
#> 6 LPMVTVX              Mortgage approvals for house purchase (SA) 1993-04-30

boe_get(c("IUDBEDR", "IUDSOIA"), from = "2024-01-02", to = "2024-01-03")
#> # BoE [boe_get]: 2 series [IUDBEDR,IUDSOIA] · 4 obs · 2024-01-02 to 2024-01-03
#>         date    code  value
#> 1 2024-01-02 IUDBEDR 5.2500
#> 2 2024-01-03 IUDBEDR 5.2500
#> 3 2024-01-02 IUDSOIA 5.1863
#> 4 2024-01-03 IUDSOIA 5.1863
```

There are two longer guides: [UK yield
curves](https://charlescoverdale.github.io/boe/articles/yield-curves.html)
and [UK interest rates in five
charts](https://charlescoverdale.github.io/boe/articles/uk-rates.html).

## Functions

### Interest rates and exchange rates

| Function | What you get | From |
|----|----|----|
| [`boe_bank_rate()`](https://charlescoverdale.github.io/boe/reference/boe_bank_rate.md) | Bank Rate, daily or as a monthly average | 1975 |
| [`boe_sonia()`](https://charlescoverdale.github.io/boe/reference/boe_sonia.md) | SONIA, the rate banks pay to borrow overnight: daily, monthly or annual | 1997 |
| [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md) | Yield curves at every maturity: government bonds, real, inflation, swaps and commercial banks | 1970 |
| [`boe_yield_curve()`](https://charlescoverdale.github.io/boe/reference/boe_yield_curve.md) | Government bond yields at 5, 10 and 20 years, from the database | 1982 |
| [`boe_exchange_rate()`](https://charlescoverdale.github.io/boe/reference/boe_exchange_rate.md) | 26 currencies per pound, and the sterling index | 1975 |

### Mortgages, credit and money

| Function | What you get | From |
|----|----|----|
| [`boe_mortgage_rates()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_rates.md) | Average advertised rates: two, three and five-year fixed, and standard variable | 1995 |
| [`boe_mortgage_approvals()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_approvals.md) | Mortgages approved for buying a home | 1993 |
| [`boe_consumer_credit()`](https://charlescoverdale.github.io/boe/reference/boe_consumer_credit.md) | What people owe on credit cards and other loans | 1993 |
| [`boe_money_supply()`](https://charlescoverdale.github.io/boe/reference/boe_money_supply.md) | M4, the money held by households and businesses | 1982 |

### Monetary policy

| Function | What you get | From |
|----|----|----|
| [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md) | How each member of the Committee voted at each meeting | 1997 |
| [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md) | The projections in every Monetary Policy Report, and its scenarios | 2004 |

### Any series, and saved files

| Function | What you get |
|----|----|
| [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md) | Any series in the database, by its code |
| [`boe_search()`](https://charlescoverdale.github.io/boe/reference/boe_search.md) | The codes of the series that have their own function, also in the table `boe_series` |
| [`clear_cache()`](https://charlescoverdale.github.io/boe/reference/clear_cache.md) | Deletes the files the package has saved |

### Good to know

- **Excel files.**
  [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md),
  [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)
  and
  [`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
  need the readxl package
- **Saved files.** Downloads are kept in
  `tools::R_user_dir("boe", "cache")`: a day for the latest curves,
  votes and forecasts, and 30 days for the rest. `cache = FALSE`
  downloads again, and `options(boe.cache_dir = "path")` saves elsewhere
- **When the site is down,** you get the saved copy and a warning with
  its date, or an error if there is none. A database request that runs
  to today is new each day, so give a fixed `to` if you want to fall
  back on a copy
- **When the Bank changes a file,** you get an error that names the
  sheet or label that has gone. Please [report
  it](https://github.com/charlescoverdale/boe/issues)
- **Yield curves** are continuously compounded, and “inflation” there
  means the Retail Prices Index. From the curve for 18 December 2026 the
  Bank uses prices from other suppliers. It publishes no curves over
  Christmas and New Year, and fills them in during January
- **Student loans** are left out of consumer credit unless you ask for
  them, because the Bank updates that version only once a year

## Academic references

- Anderson, N. and Sleath, J. (2001). New estimates of the UK real and
  nominal yield curves. *Bank of England Working Paper* 126. [Bank of
  England](https://www.bankofengland.co.uk/working-paper/2001/new-estimates-of-the-uk-real-and-nominal-yield-curves).
  How the curves in
  [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  are fitted.
- Cloyne, J. and Hürtgen, P. (2016). The macroeconomic effects of
  monetary policy: a new measure for the United Kingdom. *American
  Economic Journal: Macroeconomics*, 8(4), 75-102.
  [doi:10.1257/mac.20150093](https://doi.org/10.1257/mac.20150093).
  Finds that a rise of one percentage point in the policy rate lowers
  output by 0.6 per cent and inflation by up to one percentage point
  after two to three years.
- Hansen, S., McMahon, M. and Velasco Rivera, C. (2014). Preferences or
  private assessments on a monetary policy committee? *Journal of
  Monetary Economics*, 67, 16-32.
  [doi:10.1016/j.jmoneco.2014.06.004](https://doi.org/10.1016/j.jmoneco.2014.06.004).
  Asks whether members vote differently because of what they want or how
  they read the economy. A starting point for work with
  [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md).

## Related packages

| Package | What it adds |
|----|----|
| [ons](https://github.com/charlescoverdale/ons) | Inflation, wages and growth from the Office for National Statistics |
| [obr](https://github.com/charlescoverdale/obr) | Official forecasts for the economy and public finances |
| [hmrc](https://github.com/charlescoverdale/hmrc) | Tax receipts from HM Revenue and Customs |
| [ukhousing](https://github.com/charlescoverdale/ukhousing) | House prices, sales and rents |
| [readecb](https://github.com/charlescoverdale/readecb) | Data from the European Central Bank |
| [fred](https://github.com/charlescoverdale/fred) | US data from the Federal Reserve Bank of St. Louis |
| [yieldcurves](https://github.com/charlescoverdale/yieldcurves) | Fit your own yield curves |
| [mpshock](https://github.com/charlescoverdale/mpshock) | Published measures of monetary policy surprises |

## Licence

The package is under the MIT licence. The data belong to the Bank of
England, and its [terms](https://www.bankofengland.co.uk/legal) differ
by source:

- The database is under the [Open Government Licence
  v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/),
  except some exchange rates that the Bank reproduces from others. Ask
  the Bank before you republish those
- The yield curves, votes and forecasts are under the general terms of
  its website. These allow personal use, and non-commercial use inside
  an organisation. For anything else, ask the Bank

SONIA data licensed under the Open Government Licence v3.0 and copyright
the Governor and Company of the Bank of England. The trade marks “Bank
of England” and “SONIA” are registered trade marks of the Bank of
England. This package is not made or endorsed by the Bank.

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/boe/issues).

## Keywords

Bank of England, Bank Rate, SONIA, monetary policy, MPC votes, Monetary
Policy Report, inflation forecasts, yield curve, gilts, overnight index
swaps, exchange rates, mortgage rates, consumer credit, money supply
