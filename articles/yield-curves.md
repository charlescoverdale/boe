# UK yield curves, today and since 1970

A yield curve shows what it costs to borrow for one year, for five, for
twenty. Every working day the Bank of England fits curves to the prices
of government bonds and interest rate swaps, with the method of Anderson
and Sleath (2001).
[`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
reads them.

There are five curves: `"nominal"` and `"real"` for the two kinds of
government bond, `"inflation"` for the gap between them, `"ois"` for
overnight index swaps, and `"blc"` for the borrowing of commercial
banks, which ended in 2021. The results on this page were downloaded on
29 December 2026.

## The curve on one day

With no dates you get the current month so far, which is a small
download.

``` r

library(boe)

nominal <- boe_curve("nominal")
real    <- boe_curve("real")

today  <- max(nominal$date)
curves <- merge(nominal[nominal$date == today, ], real[real$date == today, ],
                by = "maturity_years", suffixes = c("_nominal", "_real"))
subset(curves, maturity_years %in% c(5, 10, 20, 30, 40),
       c(maturity_years, rate_pct_nominal, rate_pct_real))
#>    maturity_years rate_pct_nominal rate_pct_real
#> 6               5         4.650610      1.380755
#> 16             10         5.040204      1.928035
#> 36             20         5.608817      2.416379
#> 56             30         5.647980      2.385744
#> 76             40         5.309720      2.074792
```

``` r

par(mar = c(4, 4, 2.5, 5), las = 1, bty = "l")
matplot(curves$maturity_years, curves[c("rate_pct_nominal", "rate_pct_real")],
        type = "l", lty = 1, lwd = 2, col = c("#1f4e79", "#c0504d"),
        xlim = c(0, 40), ylim = c(0, ceiling(max(curves$rate_pct_nominal))),
        xaxs = "i", yaxs = "i", xlab = "Maturity in years", ylab = "Per cent")
mtext(c("Nominal", "Real"), side = 4, line = 0.4, col = c("#1f4e79", "#c0504d"),
      at = unlist(tail(curves[c("rate_pct_nominal", "rate_pct_real")], 1)))
title(paste("Government bond yields on", day(today)), adj = 0, font.main = 1)
```

![Nominal and real gilt yields by maturity on 17 December 2026. At ten
years the nominal yield was 5.0 per cent and the real yield
1.9.](figure-yield-curves-latest-plot-1.png)

These are spot rates: the average yearly return from today to that
maturity. The real curve is the return above inflation as measured by
the Retail Prices Index.

## One maturity over time

Give `from`, `to` or `frequency = "monthly"` and you get the history.
Month-ends are enough for a long chart, and a much smaller download than
every day.

``` r

history <- boe_curve("nominal", frequency = "monthly")
ten     <- history[history$maturity_years == 10, ]
ten[c(1, which.max(ten$rate_pct), which.min(ten$rate_pct), nrow(ten)), ]
#> # BoE [boe_curve]: 1 series [AS_NOMINAL_SPOT] · 4 obs · 1970-01-31 to 2026-11-30 · freq=monthly
#>             date maturity_years   rate_pct
#> 19    1970-01-31             10  8.2796911
#> 2922  1974-12-31             10 15.9307162
#> 29696 2020-07-31             10  0.1252194
#> 35757 2026-11-30             10  5.1686075
```

``` r

par(mar = c(2.5, 4, 2.5, 1), las = 1, bty = "l")
plot(ten$date, ten$rate_pct, type = "l", lwd = 2, col = "#1f4e79",
     ylim = c(0, 16), yaxs = "i", xlab = "", ylab = "Per cent")
title("Ten-year government bond yield, month-end", adj = 0, font.main = 1)
```

![The ten-year nominal spot rate at each month-end from January 1970 to
November 2026. It was highest, at 15.9 per cent, in December 1974 and
lowest, at 0.1 per cent, in July
2020.](figure-yield-curves-history-plot-1.png)

For a table with one column for each maturity, use
[`reshape()`](https://rdrr.io/r/stats/reshape.html):

``` r

some <- history[history$maturity_years %in% c(2, 5, 10) & history$date >= "2026-01-01", ]
wide <- reshape(some, direction = "wide", idvar = "date", timevar = "maturity_years")
tail(as.data.frame(wide), 3)
#>             date rate_pct.2 rate_pct.5 rate_pct.10
#> 35581 2026-09-30   4.662461   4.941457    5.402808
#> 35661 2026-10-30   4.677534   4.896066    5.276725
#> 35741 2026-11-30   4.677299   4.835011    5.168608
```

## What inflation do markets price in?

Markets watch the “5y5y” rate: average inflation over five years,
starting five years from now. It looks past whatever is happening to
prices this year. Rates are continuously compounded, so it is ten years
of the ten-year rate, less five years of the five-year rate, spread over
the five years between.

``` r

infl  <- boe_curve("inflation", frequency = "monthly", from = "2010-01-01")
five  <- infl[infl$maturity_years == 5, ]
ten_i <- infl[infl$maturity_years == 10, ]
stopifnot(five$date == ten_i$date)

ahead <- data.frame(date = five$date,
                    rate = (10 * ten_i$rate_pct - 5 * five$rate_pct) / 5)
tail(ahead, 3)
#>           date     rate
#> 201 2026-09-30 3.111311
#> 202 2026-10-30 3.039542
#> 203 2026-11-30 2.871685
```

``` r

par(mar = c(2.5, 4, 2.5, 1), las = 1, bty = "l")
plot(ahead$date, ahead$rate, type = "l", lwd = 2, col = "#c0504d",
     ylim = c(0, 5), yaxs = "i", xlab = "", ylab = "Per cent a year")
title("RPI inflation that markets price in, five to ten years ahead", adj = 0, font.main = 1)
```

![Implied RPI inflation over five years, starting in five years, at each
month-end since January 2010. It was between 2.5 and 4.0 per cent, and
2.9 in November 2026.](figure-yield-curves-five-five-plot-1.png)

Three cautions. This is RPI inflation, which has usually been higher
than CPI inflation, so don’t hold it against the Bank’s 2 per cent
target. In February 2030 the RPI is due to take on the methods and data
of the CPIH, and the newest figures here are about the years after that,
so the gap of the past no longer applies to them. And it is not a pure
forecast: investors may pay more for protection against inflation.

Use spot rates in this sum. The forward curve gives the rate at one
point in time, not an average over five years.

## Where do markets think Bank Rate is going?

The swap curve is the cleanest guide, and the Bank fits its short end
separately, in steps of one month. Ask for it with `segment = "short"`.

``` r

path <- boe_curve("ois", "forward", "short")
path <- path[path$date == max(path$date), ]
bank_rate <- tail(boe_bank_rate(from = Sys.Date() - 30), 1)$rate_pct
subset(path, maturity_years %in% 1:5)
#>           date maturity_years rate_pct
#> 732 2026-12-17              1 4.635423
#> 744 2026-12-17              2 4.503712
#> 756 2026-12-17              3 4.346096
#> 768 2026-12-17              4 4.339928
#> 780 2026-12-17              5 4.409822
```

``` r

par(mar = c(4, 4, 2.5, 1), las = 1, bty = "l")
plot(path$maturity_years, path$rate_pct, type = "l", lwd = 2, col = "#1f4e79",
     xlim = c(0, 5), xaxs = "i", ylim = range(pretty(c(path$rate_pct, bank_rate))),
     xlab = "Years from now", ylab = "Per cent")
abline(h = bank_rate, lty = 2, col = "grey40")
text(5, bank_rate, "Bank Rate now", adj = c(1, -0.5), col = "grey40")
title(paste("Overnight rate priced in on", day(path$date[1])), adj = 0, font.main = 1)
```

![The overnight rate that markets priced in on 17 December 2026, by
month for five years. It starts at 4.01 per cent and is 4.41 at five
years. Bank Rate was 4.00.](figure-yield-curves-short-plot-1.png)

A forward rate is the rate at that point in time, so this line can be
read as a path. SONIA, the rate behind it, usually sits a little below
Bank Rate.

## Good to know

- Month-ends of the nominal curve start in 1970 and its daily data
  in 1979. Real and inflation start in 1985 and swaps in 2009.
  Commercial banks run from 1990 to 2021. Before 2016 the swap curve
  stops at five years.
- From the curve for 18 December 2026 the Bank uses prices from other
  suppliers. In its own tests the nominal and swap curves moved by 0.5
  to 2 basis points on average.
- The Bank publishes no curves over Christmas and New Year, and adds the
  missing days in January.
- The history is replaced early in each month.
  [`boe_curve()`](https://charlescoverdale.github.io/boe/reference/boe_curve.md)
  joins it to the current month, and warns if there is a gap between
  them.

## Reference

Anderson, N. and Sleath, J. (2001). [New estimates of the UK real and
nominal yield
curves](https://www.bankofengland.co.uk/working-paper/2001/new-estimates-of-the-uk-real-and-nominal-yield-curves).
Bank of England Working Paper 126.
