# UK monetary policy analysis

The Bank of England publishes every Monetary Policy Committee (MPC)
decision, how each member voted, and the projections in its quarterly
Monetary Policy Report. **boe** reads all three. The results on this
page were downloaded on 26 December 2026.

## MPC decisions

[`boe_mpc_decisions()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_decisions.md)
returns every change in Bank Rate since the MPC took over in June 1997:

``` r

library(boe)
library(ggplot2)

decisions <- boe_mpc_decisions()
tail(decisions, 10)
#> # BoE [boe_mpc_decisions]: 1 series [IUDBEDR] · 10 obs · 1997-06-06 to 2026-12-26 · freq=decision
#>          date new_rate_pct prev_rate_pct change_bps direction
#> 62 2023-05-11         4.50          4.25         25      hike
#> 63 2023-06-22         5.00          4.50         50      hike
#> 64 2023-08-03         5.25          5.00         25      hike
#> 65 2024-08-01         5.00          5.25        -25       cut
#> 66 2024-11-07         4.75          5.00        -25       cut
#> 67 2025-02-06         4.50          4.75        -25       cut
#> 68 2025-05-08         4.25          4.50        -25       cut
#> 69 2025-08-07         4.00          4.25        -25       cut
#> 70 2025-12-18         3.75          4.00        -25       cut
#> 71 2026-11-05         4.00          3.75         25      hike
```

``` r

ggplot(decisions, aes(x = date, y = change_bps, fill = direction)) +
  geom_col(width = 60, alpha = 0.85) +
  scale_fill_manual(values = c("hike" = "#C0392B", "cut" = "#2C5F8A")) +
  labs(title = "MPC rate changes since 1997",
       subtitle = "Basis points per decision. Red: rises, blue: cuts",
       x = NULL, y = "Change (bps)", fill = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "none",
        panel.grid.minor = element_blank())
```

![Changes in Bank Rate since 1997 in basis points: 36 rises and 35 cuts.
The largest was a cut of 150 basis points in November
2008.](figure-monetary-policy-decisions-plot-1.png)

## MPC voting record

[`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)
gives every member’s vote on Bank Rate at every meeting:

``` r

votes <- boe_mpc_votes()
head(votes)
#> # BoE [boe_mpc_votes]: 1 series [MPCVOTING_BANKRATE] · 6 obs · 1997-06-06 to 2026-12-17 · freq=meeting
#>         date           member member_vote_pct     vote decision_pct dissent
#> 1 1997-06-06 Charles Goodhart             6.5 increase          6.5   FALSE
#> 2 1997-06-06     Eddie George             6.5 increase          6.5   FALSE
#> 3 1997-06-06    Howard Davies             6.5 increase          6.5   FALSE
#> 4 1997-06-06 Ian Plenderleith             6.5 increase          6.5   FALSE
#> 5 1997-06-06      Mervyn King             6.5 increase          6.5   FALSE
#> 6 1997-06-06    Willem Buiter             6.5 increase          6.5   FALSE
```

### Dissent over time

A member dissents by voting for a different rate from the one the
committee sets:

``` r

meetings <- unique(votes$date)
dissent_pct <- sapply(meetings, function(d) {
  v <- votes[votes$date == d, ]
  100 * sum(v$dissent) / nrow(v)
})
dissent_df <- data.frame(date = meetings, pct = dissent_pct)

ggplot(dissent_df, aes(x = date, y = pct)) +
  geom_col(fill = "#D4833B", alpha = 0.7, width = 25) +
  labs(title = "MPC dissent rate",
       subtitle = "Percentage of members voting against the decision at each meeting",
       x = NULL, y = "Dissent (%)") +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank())
```

![Share of members voting against the decision at each meeting since
1997. Dissent was common in most years, reached half the committee in
early 1998, and stopped in 2012 and
2013.](figure-monetary-policy-dissent-rate-1.png)

### Hawkish vs dovish dissent

Not all dissent is the same. Members can vote for a higher rate (hawkish
dissent) or a lower rate (dovish dissent). For 23 votes in 1998 the Bank
recorded only the direction, so those use the `vote` column:

``` r

dissenters <- votes[votes$dissent, ]
wanted_higher <- ifelse(is.na(dissenters$member_vote_pct),
                        dissenters$vote == "increase",
                        dissenters$member_vote_pct > dissenters$decision_pct)
dissenters$direction <- ifelse(wanted_higher, "Hawkish", "Dovish")

hawk_dove <- aggregate(
  member ~ date + direction,
  data = dissenters,
  FUN = length
)
names(hawk_dove)[3] <- "n_dissenters"
hawk_dove$n_dissenters <- ifelse(
  hawk_dove$direction == "Dovish",
  -hawk_dove$n_dissenters,
  hawk_dove$n_dissenters
)

ggplot(hawk_dove, aes(x = date, y = n_dissenters, fill = direction)) +
  geom_col(width = 25, alpha = 0.85) +
  geom_hline(yintercept = 0, linewidth = 0.3) +
  scale_fill_manual(values = c("Hawkish" = "#C0392B", "Dovish" = "#2C5F8A")) +
  labs(title = "Hawkish vs dovish MPC dissent",
       subtitle = "Dissenters at each meeting. Above: wanted a higher rate. Below: a lower one",
       x = NULL, y = "Dissenters", fill = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom",
        panel.grid.minor = element_blank())
```

![Number of dissenting votes at each MPC meeting since 1997, above the
line for a higher rate and below it for a lower
one.](figure-monetary-policy-hawk-dove-1.png)

### Who dissents most?

``` r

member_stats <- aggregate(dissent ~ member, data = votes, FUN = sum)
member_meetings <- aggregate(date ~ member, data = votes, FUN = length)
names(member_meetings)[2] <- "meetings"
member_stats <- merge(member_stats, member_meetings)
member_stats$dissent_rate <- round(100 * member_stats$dissent / member_stats$meetings, 1)
member_stats <- member_stats[member_stats$meetings >= 10, ]
top <- head(member_stats[order(-member_stats$dissent_rate), ], 15)
```

``` r

top$member <- factor(top$member, levels = rev(top$member))

ggplot(top, aes(x = dissent_rate, y = member)) +
  geom_col(fill = "#1A3A5C", alpha = 0.8, width = 0.7) +
  geom_text(aes(label = paste0(dissent_rate, "%")),
            hjust = -0.1, size = 3.2, colour = "grey30") +
  scale_x_continuous(expand = expansion(mult = c(0, 0.1))) +
  labs(title = "Most frequent MPC dissenters",
       subtitle = "Dissent rate among members with 10+ meetings",
       x = "Dissent rate (%)", y = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank(),
        panel.grid.major.y = element_blank())
```

![The 15 members with the highest dissent rates among those with ten or
more meetings. Swati Dhingra is first, at 60.0 per cent of 35
meetings.](figure-monetary-policy-top-dissenters-plot-1.png)

## MPR forecasts

The Monetary Policy Report, published every quarter, holds the Bank’s
economic projections.
[`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
reads the main ones:

``` r

mpr <- boe_mpr_forecasts()
latest_pub <- max(mpr$date)

# The latest report's central projections, without the past data that comes
# before them or the scenarios published beside them.
latest <- mpr[mpr$date == latest_pub & mpr$projection & is.na(mpr$scenario), ]
head(latest)
#> # BoE [boe_mpr_forecasts]: 5 series [MPR_CPI_INFLATION,MPR_GDP_GROWTH,MPR_GDP_LEVEL,MPR_UNEMPLOYMENT,MPR_BANK_RATE] · 6 obs · 2004-02-01 to 2026-11-01 · freq=quarterly · as_of=november 2026
#>             date horizon horizon_date        series scenario value projection
#> 17400 2026-11-01 2026 Q3   2026-07-01    gdp_growth     <NA>   1.9       TRUE
#> 17401 2026-11-01 2026 Q3   2026-07-01     gdp_level     <NA> 126.3       TRUE
#> 17405 2026-11-01 2026 Q3   2026-07-01  unemployment     <NA>   4.7       TRUE
#> 17406 2026-11-01 2026 Q4   2026-10-01     bank_rate     <NA>   3.9       TRUE
#> 17410 2026-11-01 2026 Q4   2026-10-01 cpi_inflation     <NA>   3.8       TRUE
#> 17414 2026-11-01 2026 Q4   2026-10-01    gdp_growth     <NA>   2.2       TRUE
```

The databank holds every report’s projections since 2004, and each path
starts with past data. `projection` marks the quarters that were still a
projection when the report came out.

### CPI inflation projection

``` r

cpi_latest <- latest[latest$series == "cpi_inflation", ]
```

``` r

ggplot() +
  geom_hline(yintercept = 2.0, linetype = "dashed",
             colour = "grey50", linewidth = 0.3) +
  annotate("text", x = max(cpi_latest$horizon_date),
           y = 2.0, label = "2% target", hjust = 1, vjust = -0.5,
           colour = "grey40", size = 3) +
  geom_line(data = cpi_latest,
            aes(x = horizon_date, y = value),
            colour = "#C0392B", linewidth = 1) +
  geom_point(data = cpi_latest,
             aes(x = horizon_date, y = value),
             colour = "#C0392B", size = 2) +
  labs(title = "BoE CPI inflation projection",
       subtitle = paste("From the", format(latest_pub, "%B %Y"),
                        "Monetary Policy Report"),
       x = NULL, y = "Per cent") +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank())
```

![CPI inflation projection from the November 2026 report: 3.8 per cent
in 2026 Q4, 1.8 per cent in 2029
Q4.](figure-monetary-policy-cpi-forecast-1.png)

### GDP growth projection

``` r

gdp_latest <- latest[latest$series == "gdp_growth", ]
```

``` r

ggplot(gdp_latest, aes(x = horizon_date, y = value)) +
  geom_hline(yintercept = 0, linewidth = 0.3) +
  geom_col(fill = "#1A3A5C", alpha = 0.7, width = 60) +
  scale_x_date(date_labels = "%Y", expand = expansion(mult = 0.06)) +
  labs(title = "BoE GDP growth projection",
       subtitle = paste("Four-quarter growth, from the",
                        format(latest_pub, "%B %Y"),
                        "Monetary Policy Report"),
       x = NULL, y = "Per cent") +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank())
```

![GDP growth projection from the November 2026 report: 1.9 per cent in
2026 Q3, 1.6 per cent in 2029
Q4.](figure-monetary-policy-gdp-forecast-1.png)

## Bank Rate and mortgage rates together

Putting two of the Bank’s sources side by side shows how changes in Bank
Rate reach the rates that households are quoted:

``` r

rate <- boe_bank_rate(from = "2010-01-01", frequency = "monthly")
mort <- boe_mortgage_rates(type = "2yr_fixed", from = "2010-01-01")

combined <- data.frame(
  date = c(rate$date, mort$date),
  rate = c(rate$rate_pct, mort$rate_pct),
  series = c(rep("Bank Rate", nrow(rate)),
             rep("2-year fixed mortgage", nrow(mort)))
)
```

``` r

ggplot(combined, aes(x = date, y = rate, colour = series)) +
  geom_line(linewidth = 0.6) +
  scale_colour_manual(values = c("Bank Rate" = "#1A3A5C",
                                 "2-year fixed mortgage" = "#C0392B")) +
  labs(title = "Bank Rate vs 2-year fixed mortgage rate",
       subtitle = "Monthly. Bank Rate is the month's average",
       x = NULL, y = "Per cent", colour = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom",
        panel.grid.minor = element_blank())
```

![Bank Rate and the quoted two-year fixed mortgage rate since 2010. The
gap was widest in October 2022, at 3.7 percentage points, and the fixed
rate was below Bank Rate in 17 months between December 2023 and July
2025.](figure-monetary-policy-rate-passthrough-1.png)

The gap is not a lender’s margin. A two-year fix is priced off where
markets expect Bank Rate to be over the next two years. In October 2022,
after the mini-budget, the fix was 3.7 points above Bank Rate, against
1.4 in December 2021. As markets came to expect cuts it fell below Bank
Rate, in 17 of the months between December 2023 and July 2025. In
November 2026 it was 5.30% against 3.96%.

## Next steps

- [`vignette("yield-curves")`](https://charlescoverdale.github.io/boe/articles/yield-curves.md):
  fitted yield curves, forward implied inflation and the path for Bank
  Rate that markets expect
