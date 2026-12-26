# Anderson-Sleath yield curves: latest and historical

The Bank of England publishes daily fitted yield curves at all
maturities using the Anderson and Sleath (2001) smoothing methodology.
Five curves are produced: nominal gilt, real (index-linked) gilt,
implied inflation, overnight index swap (OIS), and the commercial bank
liability curve (BLC). Each is available in spot and
instantaneous-forward form, and in two segments: the *standard* curve
(half-year maturity steps out to 25 or 40 years) and the separately
fitted *short end* (monthly steps out to five years), selected with
`segment = "short"`.

By default
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
returns the latest published month. With `from`, `to` or
`frequency = "monthly"` it reads the Bank’s archive, which goes back to
1979 for nominal gilts. The results on this page were downloaded on 26
December 2026.

## Latest published month

``` r

library(boe)
library(ggplot2)

latest <- boe_curve(curve = "nominal", measure = "spot")
range(latest$date)
#> [1] "2026-12-01" "2026-12-17"
range(latest$maturity_years)
#> [1]  0.5 40.0
```

[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
returns a long-format `boe_tbl` with one row per (date, maturity) pair.
Provenance is attached as an attribute:

``` r

attr(latest, "boe_query")$source
#> [1] "latest"
attr(latest, "boe_query")$series_codes
#> [1] "AS_NOMINAL_SPOT"
```

## Historical: 10-year nominal spot rate since 2000

For time-series work,
[`boe_curve_panel()`](https://charlescoverdale.github.io/boe/reference/boe_curve_panel.md)
reshapes the long format into a wide panel with one column per pillar
maturity. End-of-month frequency is plenty for multi-decade work and
keeps the download small.

``` r

panel <- boe_curve_panel(
  curve     = "nominal",
  measure   = "spot",
  frequency = "monthly",
  from      = "2000-01-01",
  maturities = c(2, 5, 10, 20)
)
head(panel)
#> # BoE [boe_curve_panel]: 1 series [AS_NOMINAL_SPOT] · 6 obs · 2000-01-31 to 2026-11-30 · freq=monthly
#>         date       m2       m5      m10      m20
#> 1 2000-01-31 6.474909 6.286147 5.613887 4.478985
#> 2 2000-02-29 6.302563 6.010255 5.334982 4.363222
#> 3 2000-03-31 6.273430 5.857503 5.147789 4.349529
#> 4 2000-04-30 6.069206 5.704744 5.097727 4.262276
#> 5 2000-05-31 6.136496 5.695847 5.051332 4.304463
#> 6 2000-06-30 5.942865 5.594983 5.073053 4.379719
```

``` r

ggplot(panel, aes(date, m10)) +
  geom_line(colour = "#1f77b4") +
  labs(
    title    = "UK 10-year nominal spot rate",
    subtitle = "End of month, Anderson-Sleath fitted",
    x = NULL, y = "Per cent"
  ) +
  theme_minimal()
```

![UK 10-year nominal spot rate at each month-end since 2000. It fell
from 5.6 per cent in January 2000 to a low of 0.13 in July 2020, and was
5.2 in November 2026.](figure-yield-curves-hist-10y-plot-1.png)

## 5y5y forward implied inflation

The 5y5y forward inflation rate is the average implied inflation rate
over five years, starting five years from now. It is a common measure of
medium-term inflation expectations. The curves are continuously
compounded, so it follows from the five- and ten-year *spot* rates: ten
years of the ten-year rate, less five years of the five-year rate,
spread over the five years between. (The *forward* curve gives the rate
at a single horizon, not an average, so it does not go into this
formula.)

UK index-linked gilts pay the Retail Prices Index. This is implied RPI
inflation, which has usually run above CPI inflation, so it should not
be read against the Bank’s 2% CPI target.

``` r

implied <- boe_curve_panel(
  curve     = "inflation",
  measure   = "spot",
  frequency = "monthly",
  from      = "2010-01-01",
  maturities = c(5, 10)
)

implied$five_y_five_y <- (10 * implied$m10 - 5 * implied$m5) / 5
tail(implied[, c("date", "m5", "m10", "five_y_five_y")])
#> # BoE: 6 obs
#>           date       m5      m10 five_y_five_y
#> 198 2026-06-30 3.266072 3.105611      2.945150
#> 199 2026-07-31 3.442347 3.222756      3.003165
#> 200 2026-08-28 3.545150 3.303055      3.060960
#> 201 2026-09-30 3.701406 3.406359      3.111312
#> 202 2026-10-30 3.606488 3.323015      3.039542
#> 203 2026-11-30 3.212211 3.041948      2.871685
```

``` r

ggplot(implied, aes(date, five_y_five_y)) +
  geom_line(colour = "#d62728") +
  labs(
    title    = "UK 5y5y forward implied RPI inflation",
    subtitle = "End of month, from the BoE implied-inflation spot curve",
    x = NULL, y = "Per cent per annum"
  ) +
  theme_minimal()
```

![UK 5y5y forward implied RPI inflation at each month-end since 2010,
between 2.5 and 4.0 per cent. It was 2.9 in November
2026.](figure-yield-curves-five-five-plot-1.png)

## OIS curve evolution across the rate cycle

The OIS curve gives a market-implied path for Bank Rate. Setting
month-end OIS spot pillars beside Bank Rate on the same day shows how
expectations moved through the rise that began in December 2021 and the
cuts since August 2024.

``` r

ois <- boe_curve_panel(
  curve     = "ois",
  measure   = "spot",
  frequency = "monthly",
  from      = "2020-01-01",
  maturities = c(0.5, 1, 2, 5)
)

bank_rate <- boe_bank_rate(from = "2019-12-01")

# Bank Rate in force on each month-end: the last daily value up to that day.
merged <- ois
merged$bank_rate <- bank_rate$rate_pct[findInterval(ois$date, bank_rate$date)]
tail(merged)
#> # BoE [boe_curve_panel]: 1 series [AS_OIS_SPOT] · 6 obs · 2020-01-31 to 2026-11-30 · freq=monthly
#>          date     m0.5       m1       m2       m5 bank_rate
#> 78 2026-06-30 3.810490 3.909603 3.983603 4.027876      3.75
#> 79 2026-07-31 3.877098 4.065922 4.231619 4.339930      3.75
#> 80 2026-08-28 3.901343 4.099172 4.271078 4.378089      3.75
#> 81 2026-09-30 4.069870 4.376078 4.648013 4.735639      3.75
#> 82 2026-10-30 4.163216 4.424215 4.638946 4.668383      3.75
#> 83 2026-11-30 4.357510 4.568368 4.684874 4.592997      4.00
```

``` r

long <- data.frame(
  date  = rep(merged$date, 5),
  pillar = rep(c("Bank Rate", "6m OIS", "1y OIS", "2y OIS", "5y OIS"),
               each = nrow(merged)),
  rate  = c(merged$bank_rate, merged$m0.5, merged$m1, merged$m2, merged$m5)
)
long$pillar <- factor(long$pillar,
                      levels = c("Bank Rate", "6m OIS", "1y OIS",
                                 "2y OIS", "5y OIS"))

ggplot(long, aes(date, rate, colour = pillar, linewidth = pillar)) +
  geom_line() +
  scale_colour_manual(values = c("black", "#9ecae1", "#6baed6", "#3182bd", "#08519c")) +
  scale_linewidth_manual(values = c(1.1, 0.6, 0.6, 0.6, 0.6)) +
  labs(
    title    = "UK OIS spot pillars and Bank Rate, 2020 to present",
    subtitle = "End of month",
    x = NULL, y = "Per cent", colour = NULL, linewidth = NULL
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")
```

![Bank Rate and OIS spot rates at six months and one, two and five
years, month-end since 2020. In 2022 the OIS rates rose well ahead of
Bank Rate, and from late 2023 they fell below it before the first
cut.](figure-yield-curves-ois-cycle-plot-1.png)

## The short end of the curve

The standard curves step in half-years from 0.5 years out. For near-term
policy and money-market work the Bank fits a separate *short end* at
monthly maturities out to five years. It starts at one month for OIS, at
one to four months for nominal gilts depending on the year, and usually
at two years and one month for real yields and inflation. Pass
`segment = "short"` to
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
or
[`boe_curve_panel()`](https://charlescoverdale.github.io/boe/reference/boe_curve_panel.md)
to reach it.

``` r

short <- boe_curve(curve = "nominal", measure = "spot", segment = "short")
range(short$maturity_years)
#> [1] 0.25 5.00
```

The short end of the OIS *forward* curve is the cleanest market-implied
path for Bank Rate: the instantaneous forward rate at each horizon, at
monthly resolution. Here it is on the most recent published date.

``` r

ois_short  <- boe_curve(curve = "ois", measure = "forward", segment = "short")
latest_day <- ois_short[ois_short$date == max(ois_short$date), ]
head(latest_day)
#> # BoE [boe_curve]: 1 series [AS_OIS_FORWARD_SHORT] · 6 obs · 2026-12-01 to 2026-12-17 · freq=daily
#>           date maturity_years rate_pct
#> 721 2026-12-17     0.08333333 4.013413
#> 722 2026-12-17     0.16666667 4.131508
#> 723 2026-12-17     0.25000000 4.234419
#> 724 2026-12-17     0.33333333 4.319423
#> 725 2026-12-17     0.41666667 4.388220
#> 726 2026-12-17     0.50000000 4.445133
```

``` r

ggplot(latest_day, aes(maturity_years, rate_pct)) +
  geom_line(colour = "#1f77b4") +
  geom_point(size = 0.8, colour = "#1f77b4") +
  labs(
    title    = "UK OIS instantaneous forward curve, short end",
    subtitle = paste("Market-implied Bank Rate path on",
                     trimws(format(max(ois_short$date), "%e %B %Y"))),
    x = "Horizon (years)", y = "Per cent"
  ) +
  theme_minimal()
```

![Instantaneous forward OIS rates on 17 December 2026, from 4.01 per
cent at the shortest horizon to 4.41 at five
years.](figure-yield-curves-short-ois-plot-1.png)

Short-end history goes back as far as the Bank published it: to 1979 for
nominal gilts and 2009 for OIS. The OIS curve stopped at five years
until the end of 2015, so longer OIS maturities are missing before then.
