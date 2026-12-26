# Getting started with boe

The **boe** package brings data published by the Bank of England into R
as tidy data frames. It needs no API key: the data comes straight from
the Bank’s public CSV and Excel files. The results on this page were
downloaded on 26 December 2026.

## Installation

``` r

install.packages("boe")
```

## Bank Rate

Bank Rate is the UK’s base interest rate, set by the Monetary Policy
Committee (MPC). The daily series holds the rate in force on every
working day:

``` r

library(boe)

rate <- boe_bank_rate(from = "1997-01-01")
tail(rate)
#> # BoE [boe_bank_rate]: 1 series [IUDBEDR] · 6 obs · 1997-01-01 to 2026-12-26 · freq=daily
#>            date rate_pct
#> 7571 2026-12-16        4
#> 7572 2026-12-17        4
#> 7573 2026-12-18        4
#> 7574 2026-12-21        4
#> 7575 2026-12-22        4
#> 7576 2026-12-23        4
```

``` r

library(ggplot2)

# Quarters in which UK GDP fell twice or more in a row
recessions <- data.frame(
  start = as.Date(c("2008-04-01", "2020-01-01", "2023-07-01")),
  end   = as.Date(c("2009-06-30", "2020-06-30", "2023-12-31"))
)

ggplot(rate, aes(x = date, y = rate_pct)) +
  geom_step(colour = "#1A3A5C", linewidth = 0.6) +
  geom_rect(data = recessions, aes(xmin = start, xmax = end, ymin = -Inf, ymax = Inf),
            inherit.aes = FALSE, fill = "grey80", alpha = 0.5) +
  labs(title = "Bank of England Bank Rate",
       subtitle = "Daily, since 1997. Shaded: UK recessions",
       x = NULL, y = "Per cent") +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank())
```

![Bank Rate from 1997 to 2026. It was cut from 5.75 to 0.5 per cent
between December 2007 and March 2009, stayed below 1 per cent until
2022, rose to 5.25 per cent in August 2023 and was 4.00 per cent in
December 2026.](figure-boe-bank-rate-plot-1.png)

## Exchange rates

Sterling spot rates against major currencies:

``` r

fx <- boe_exchange_rate(c("USD", "EUR"), from = "2016-01-01")
head(fx)
#> # BoE [boe_exchange_rate]: 2 series [XUDLUSS,XUDLERS] · 6 obs · 2016-01-01 to 2026-12-26 · freq=daily
#>         date currency   rate
#> 1 2016-01-04      EUR 1.3598
#> 2 2016-01-05      EUR 1.3661
#> 3 2016-01-06      EUR 1.3595
#> 4 2016-01-07      EUR 1.3452
#> 5 2016-01-08      EUR 1.3330
#> 6 2016-01-11      EUR 1.3391
```

``` r

ggplot(fx, aes(x = date, y = rate, colour = currency)) +
  geom_line(linewidth = 0.5, alpha = 0.8) +
  geom_vline(xintercept = as.Date("2016-06-23"), linetype = "dashed",
             colour = "grey50", linewidth = 0.3) +
  annotate("text", x = as.Date("2016-06-23"), y = max(fx$rate, na.rm = TRUE),
           label = "Brexit\nreferendum", size = 2.8, colour = "grey40",
           hjust = -0.1, vjust = 1) +
  scale_colour_manual(values = c("USD" = "#1A3A5C", "EUR" = "#C0392B")) +
  labs(title = "Sterling exchange rates",
       subtitle = "Units of foreign currency per GBP",
       x = NULL, y = "Rate", colour = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom",
        panel.grid.minor = element_blank())
```

![US dollars and euros per pound since 2016. Both fell sharply after the
June 2016 referendum. In December 2026 a pound bought 1.27 dollars and
1.19 euros.](figure-boe-exchange-rates-plot-1.png)

[`list_exchange_rates()`](https://charlescoverdale.github.io/boe/reference/list_exchange_rates.md)
lists the other currencies. The Bank publishes a few of them only
against the US dollar;
[`boe_exchange_rate()`](https://charlescoverdale.github.io/boe/reference/boe_exchange_rate.md)
converts those, so every rate it returns is per pound.

## Mortgage rates

Quoted mortgage rates by product, monthly. `"svr"` is the rate that
borrowers move to when a fix ends, for most lenders the standard
variable rate:

``` r

mortgages <- boe_mortgage_rates(from = "2010-01-01")
head(mortgages)
#> # BoE [boe_mortgage_rates]: 4 series [IUMBV34,IUMBV37,IUMBV42,IUMTLMV] · 6 obs · 2010-01-01 to 2026-12-26 · freq=monthly
#>         date      type rate_pct
#> 1 2010-01-31 2yr_fixed     3.97
#> 2 2010-02-28 2yr_fixed     3.88
#> 3 2010-03-31 2yr_fixed     3.92
#> 4 2010-04-30 2yr_fixed     3.82
#> 5 2010-05-31 2yr_fixed     3.78
#> 6 2010-06-30 2yr_fixed     3.67
```

``` r

type_labels <- c("2yr_fixed" = "2-year fixed",
                 "3yr_fixed" = "3-year fixed",
                 "5yr_fixed" = "5-year fixed",
                 "svr"       = "SVR")
mortgages$label <- type_labels[mortgages$type]
mortgages$label <- factor(mortgages$label,
                          levels = c("SVR", "5-year fixed",
                                     "3-year fixed", "2-year fixed"))

ggplot(mortgages, aes(x = date, y = rate_pct, colour = label)) +
  geom_line(linewidth = 0.6) +
  scale_colour_manual(values = c("SVR" = "#8B5E83",
                                 "5-year fixed" = "#D4833B",
                                 "3-year fixed" = "#5A8A6E",
                                 "2-year fixed" = "#1A3A5C")) +
  labs(title = "UK quoted mortgage rates",
       subtitle = "Monthly. Fixes at 75% loan to value",
       x = NULL, y = "Per cent", colour = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom",
        panel.grid.minor = element_blank())
```

![Quoted mortgage rates since 2010: two, three and five-year fixes at 75
per cent loan to value, and the standard variable rate. The two-year fix
peaked at 6.22 per cent in July
2023.](figure-boe-mortgage-rates-plot-1.png)

## Mortgage approvals

Approvals for house purchase come before the sales they pay for, so they
are a leading indicator of housing market activity:

``` r

approvals <- boe_mortgage_approvals(from = "2005-01-01")
head(approvals)
#> # BoE [boe_mortgage_approvals]: 1 series [LPMVTVX] · 6 obs · 2005-01-01 to 2026-12-26 · freq=monthly
#>         date approvals
#> 1 2005-01-31     81622
#> 2 2005-02-28     86277
#> 3 2005-03-31     91606
#> 4 2005-04-30     98458
#> 5 2005-05-31     94670
#> 6 2005-06-30     94446
```

``` r

ggplot(approvals, aes(x = date, y = approvals / 1000)) +
  geom_rect(data = recessions, aes(xmin = start, xmax = end, ymin = -Inf, ymax = Inf),
            inherit.aes = FALSE, fill = "grey80", alpha = 0.5) +
  geom_line(colour = "#1A3A5C", linewidth = 0.5) +
  labs(title = "UK mortgage approvals for house purchase",
       subtitle = "Thousands per month, seasonally adjusted. Shaded: UK recessions",
       x = NULL, y = "Thousands") +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank())
```

![Mortgage approvals for house purchase since 2005, thousands a month.
They fell from above 100 to 26.4 in November 2008, and to 9.4 in May
2020.](figure-boe-mortgage-approvals-plot-1.png)

## SONIA

The Sterling Overnight Index Average (SONIA) is the risk-free reference
rate behind most sterling derivatives. The Bank reformed how it is
measured on 23 April 2018:

``` r

sonia <- boe_sonia(from = "2018-04-23")
tail(sonia)
#> # BoE [boe_sonia]: 1 series [IUDSOIA] · 6 obs · 2018-04-23 to 2026-12-26 · freq=daily
#>            date rate_pct
#> 2187 2026-12-15   3.9852
#> 2188 2026-12-16   3.9867
#> 2189 2026-12-17   3.9875
#> 2190 2026-12-18   3.9863
#> 2191 2026-12-21   3.9842
#> 2192 2026-12-22   3.9848
```

## Consumer credit and money supply

``` r

credit <- boe_consumer_credit(from = "2010-01-01")
tail(credit)
#> # BoE [boe_consumer_credit]: 3 series [LPMBI2O,LPMVZRJ,LPMB4TS] · 6 obs · 2010-01-01 to 2026-12-26 · freq=monthly
#>           date  type amount_gbp_m
#> 601 2026-05-31 total       255077
#> 602 2026-06-30 total       256504
#> 603 2026-07-31 total       257834
#> 604 2026-08-31 total       259776
#> 605 2026-09-30 total       261086
#> 606 2026-10-31 total       262587

m4 <- boe_money_supply(from = "2010-01-01")
tail(m4, 3)
#> # BoE [boe_money_supply]: 1 series [LPMAUYN] · 3 obs · 2010-01-01 to 2026-12-26 · freq=monthly
#>           date amount_gbp_m
#> 200 2026-08-31      3308286
#> 201 2026-09-30      3309119
#> 202 2026-10-31      3314919
```

Consumer credit leaves out student loans unless you ask for them with
`include_student_loans = TRUE`.

## Searching for series

[`boe_search()`](https://charlescoverdale.github.io/boe/reference/boe_search.md)
looks through the series that the package has functions for:

``` r

boe_search("mortgage")
#>      code                                                   title        category frequency
#> 1 IUMBV34             Quoted 2-year fixed-rate mortgage (75% LTV) mortgage_market   monthly
#> 2 IUMBV37             Quoted 3-year fixed-rate mortgage (75% LTV) mortgage_market   monthly
#> 3 IUMBV42             Quoted 5-year fixed-rate mortgage (75% LTV) mortgage_market   monthly
#> 4 IUMTLMV Quoted revert-to rate mortgage (standard variable rate) mortgage_market   monthly
#> 5 LPMVTVU             Mortgage approvals for house purchase (NSA) mortgage_market   monthly
#> 6 LPMVTVX              Mortgage approvals for house purchase (SA) mortgage_market   monthly
#>      unit start_date seasonal_adjustment                 helper
#> 1 percent 1995-01-31                <NA>     boe_mortgage_rates
#> 2 percent 1995-01-31                <NA>     boe_mortgage_rates
#> 3 percent 1995-01-31                <NA>     boe_mortgage_rates
#> 4 percent 1995-01-31                <NA>     boe_mortgage_rates
#> 5   count 1993-04-30                 NSA boe_mortgage_approvals
#> 6   count 1993-04-30                  SA boe_mortgage_approvals
```

Fetch any other series by its code in the [Bank’s
database](https://www.bankofengland.co.uk/boeapps/database/). Several
codes can go in one call:

``` r

raw <- boe_get(c("IUDBEDR", "IUDSOIA"), from = "2024-01-01", to = "2024-01-03")
raw
#> # BoE [boe_get]: 2 series [IUDBEDR,IUDSOIA] · 4 obs · 2024-01-01 to 2024-01-03
#>         date    code  value
#> 1 2024-01-02 IUDBEDR 5.2500
#> 2 2024-01-03 IUDBEDR 5.2500
#> 3 2024-01-02 IUDSOIA 5.1863
#> 4 2024-01-03 IUDSOIA 5.1863
```

## Caching

Each download is kept on your computer, so running the same call again
does not fetch it again.
[`boe_cache_info()`](https://charlescoverdale.github.io/boe/reference/boe_cache_info.md)
shows what is stored, and
[`clear_cache()`](https://charlescoverdale.github.io/boe/reference/clear_cache.md)
deletes it. A copy is replaced once it is 30 days old, or 24 hours for
the latest curves and forecasts.

## Next steps

- [`vignette("monetary-policy")`](https://charlescoverdale.github.io/boe/articles/monetary-policy.md):
  the MPC’s decisions and votes, and the Monetary Policy Report’s
  projections
- [`vignette("yield-curves")`](https://charlescoverdale.github.io/boe/articles/yield-curves.md):
  fitted yield curves, forward implied inflation and the path for Bank
  Rate that markets expect
