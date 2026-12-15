# UK interest rates in five charts

The Bank of England publishes the UK’s interest rates in three places:
the Interactive Statistical Database (Bank Rate, quoted mortgage rates,
credit and money), the fitted yield curves for gilts and index-linked
gilts, and the Monetary Policy Report databank. boe reads all three into
tidy data frames.

This article tells five stories with them. Each starts from the boe
calls that fetch its data. The chart styling is left out to keep the
page readable; the [full
source](https://github.com/charlescoverdale/boe/blob/main/vignettes/articles/uk-rates.Rmd.orig)
has every line.

``` r

library(boe)
```

## 1. Forty-seven years of the gilt curve

[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
returns the Bank’s fitted curve for every maturity, and with `from` set
it reads the full archive. Month-end nominal spot yields go back to
January 1979.

``` r

curve <- boe_curve("nominal", frequency = "monthly", from = "1979-01-01")
curve <- curve[curve$maturity_years <= 25, ]

ten <- curve[curve$maturity_years == 10, ]
ten[c(which.max(ten$rate_pct), which.min(ten$rate_pct)), ]
#> # BoE [boe_curve]: 1 series [AS_NOMINAL_SPOT] · 2 obs · 1979-01-31 to 2026-11-30 · freq=monthly
#>             date maturity_years   rate_pct
#> 1253  1981-09-30             10 15.4421070
#> 24673 2020-07-31             10  0.1252194
```

![Heat map of UK nominal gilt spot yields by maturity, from half a year
to 25 years, month by month from January 1979 to November 2026. Yields
are deep red at around 15 per cent in the early 1980s, fade through the
1990s and 2000s, are pale near zero from 2009 to 2021, and turn warm
again from 2022. Ticks along the top mark months when the 10-year yield
was below the 2-year, an inverted curve, most recently from 2022 to
2024. The 10-year yield peaked at 15.4 per cent in September 1981 and
bottomed at 0.13 per cent in July
2020.](figures/uk-rates-hero-chart-1.png)

The curve tells the story of UK monetary policy in one picture: the
double digits of the early 1980s, the slow grind lower after inflation
targeting began in 1992 and Bank independence in 1997, a decade pinned
near zero after the financial crisis, and the return of yields above 4%
since 2022. The ticks along the top mark an inverted curve, where
markets expect Bank Rate to come down. It was common in the 1980s and
1990s and has been rare since: the latest spell ran from August 2022 to
July 2024, inverted in 21 of those 24 month-ends, as Bank Rate climbed
to levels markets did not expect to last.

## 2. The week the mini-budget broke the linker market

On Friday 23 September 2022 the government announced unfunded tax cuts.
Daily curves for that autumn show what followed. Pension funds running
liability-driven investment strategies had borrowed against long gilts,
and as yields rose they were forced to sell, pushing yields higher
still.

``` r

nominal <- boe_curve("nominal", from = "2022-08-01", to = "2022-12-31")
real    <- boe_curve("real",    from = "2022-08-01", to = "2022-12-31")

thirty <- rbind(
  data.frame(curve = "Nominal", nominal[nominal$maturity_years == 30, ]),
  data.frame(curve = "Index-linked (real)", real[real$maturity_years == 30, ])
)
wide <- reshape(thirty[, c("curve", "date", "rate_pct")], idvar = "date",
                timevar = "curve", direction = "wide")
wide[wide$date >= as.Date("2022-09-21") & wide$date <= as.Date("2022-09-30"), ]
#>            date rate_pct.Nominal rate_pct.Index-linked (real)
#> 2860 2022-09-21         3.542581                   0.04370391
#> 2940 2022-09-22         3.722019                   0.23108828
#> 3020 2022-09-23         3.945889                   0.47662138
#> 3100 2022-09-26         4.353627                   1.04897252
#> 3180 2022-09-27         4.850398                   1.76381429
#> 3260 2022-09-28         3.722059                   0.78231579
#> 3340 2022-09-29         3.684528                   0.47945910
#> 3420 2022-09-30         3.541724                  -0.12361752
```

![Daily 30-year nominal and index-linked gilt spot yields, August to
December 2022. After the mini-budget on 23 September the 30-year real
yield rose 1.5 percentage points in three trading days to 1.76 per cent
on 27 September, then fell 1.0 points on 28 September when the Bank of
England announced it would buy long gilts. It spiked again in
mid-October before settling after the new Chancellor reversed most of
the measures on 17 October.](figures/uk-rates-lbi-chart-1.png)

Index-linked gilts took the worst of it: they are held largely by
pension funds, so when those funds had to raise cash there were few
other buyers. The 30-year real yield went from 0.23% on the day before
the mini-budget to 1.76% three trading days later. The nominal 30-year
fell 1.1 points on the day of the Bank’s announcement.

## 3. A decade of negative real yields

The index-linked curve is the market’s real interest rate: what a gilt
pays after inflation. `boe_curve("real")` reads it back to 1985.

``` r

real_m <- boe_curve("real", frequency = "monthly", from = "1985-01-01")
both <- rbind(
  data.frame(curve = "Nominal", curve[curve$maturity_years == 10, ]),
  data.frame(curve = "Real", real_m[real_m$maturity_years == 10, ])
)
neg <- both[both$curve == "Real" & both$rate_pct < 0, ]
range(neg$date)
#> [1] "2011-07-31" "2023-03-31"
```

![UK 10-year nominal and real gilt spot yields, month-end, January 1985
to November 2026. The real yield was negative in 135 of the 141 months
from July 2011 to March 2023, bottoming at -3.3 per cent in November
2021, and was 2.1 per cent in November
2026.](figures/uk-rates-real-chart-1.png)

Negative real yields were the signature of the post-crisis world: weak
growth, quantitative easing and pension funds’ demand for inflation
protection pushed the price of index-linked gilts so high that holders
were paying for the privilege. The low came in November 2021, as
inflation took off but Bank Rate was still 0.1%. Rate rises ended it; by
November 2026 the 10-year real yield was 2.1%.

## 4. Mortgage rates run ahead of Bank Rate

Bank Rate sets the cost of overnight money, but a two-year fixed
mortgage is priced off what markets expect Bank Rate to be over the next
two years.
[`boe_mortgage_rates()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_rates.md)
returns the Bank’s monthly quoted rates.

``` r

mort <- boe_mortgage_rates(c("2yr_fixed", "svr"), from = "2015-01-01")
bank <- boe_bank_rate(from = "2015-01-01")

fixed <- mort[mort$type == "2yr_fixed", ]
fixed[fixed$date >= as.Date("2022-08-01") & fixed$date <= as.Date("2022-11-30"), ]
#> # BoE [boe_mortgage_rates]: 2 series [IUMBV34,IUMTLMV] · 4 obs · 2015-01-01 to 2026-12-15 · freq=monthly
#>          date      type rate_pct
#> 92 2022-08-31 2yr_fixed     3.60
#> 93 2022-09-30 2yr_fixed     4.17
#> 94 2022-10-31 2yr_fixed     5.99
#> 95 2022-11-30 2yr_fixed     5.98
```

![Monthly quoted two-year fixed mortgage rate, standard variable rate
and Bank Rate, 2015 to 2026. In October 2022 the two-year fixed rate
jumped 1.8 percentage points in a month while Bank Rate did not move.
From December 2023 it fell below Bank Rate for 14 months as markets
priced in cuts.](figures/uk-rates-mort-chart-1.png)

The standard variable rate, by contrast, tracks Bank Rate with a lag.
Fixed rates are the forward-looking price, and 2026 showed it again: the
two-year fix rose from 3.93% in January to 5.39% in October, before the
Bank raised Bank Rate in November. In November 2026 the two-year fix was
5.30% against a Bank Rate of 4.00%.

## 5. The inflation forecasts that missed

Each Monetary Policy Report databank carries every past inflation
projection back to 2004, as well as the outturns.
[`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
returns them all, so the Bank’s record can be laid over what happened.

``` r

mpr <- boe_mpr_forecasts("cpi_inflation")

# Past projections: one path per report, from the quarter of publication on
vintages <- mpr[is.na(mpr$scenario), ]
vintages <- vintages[vintages$horizon_date >=
                       as.Date(cut(vintages$date, "quarter")), ]

# Outturns: the latest report's history, before its own quarter
latest  <- mpr[mpr$scenario %in% "Memo: central projection", ]
outturn <- latest[latest$horizon_date < as.Date(cut(latest$date, "quarter")), ]
outturn[which.max(outturn$value), c("horizon", "value")]
#> # BoE: 1 obs
#>      horizon value
#> 5550 2022 Q4  10.7
```

![CPI inflation outturns and the Bank of England's quarterly projections
from 2016 to 2026. Each thin line is one Monetary Policy Report's
projection. Inflation peaked at 10.7 per cent in 2022 Q4; the August
2021 report had projected a peak of 4.0 per cent. No projection made in
2020 or 2021 went above 4.8 per cent.](figures/uk-rates-mpr-chart-1.png)

A chart like this, often called a hedgehog after its spines, is a
standard way to judge a forecaster. Through 2021 each spine bends back
towards the target while the outturn keeps climbing: the August 2021
report saw inflation peaking at 4.0%, before Russia’s invasion of
Ukraine in February 2022 sent energy prices higher still. Then the
misses flipped. The August 2022 report projected a peak of 13.1%, above
the 10.7% that came.

## Where next

- [`boe_curve_panel()`](https://charlescoverdale.github.io/boe/reference/boe_curve_panel.md)
  returns the curve as a wide panel at chosen maturities, ready for
  modelling; the [yield curves
  guide](https://charlescoverdale.github.io/boe/articles/yield-curves.md)
  covers measures, segments and the archive.
- [`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)
  has every MPC member’s vote since 1997, and the [monetary policy
  guide](https://charlescoverdale.github.io/boe/articles/monetary-policy.md)
  puts them to work.
- [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md)
  fetches any series in the Bank’s database by code, and
  [`boe_search()`](https://charlescoverdale.github.io/boe/reference/boe_search.md)
  finds the code.
