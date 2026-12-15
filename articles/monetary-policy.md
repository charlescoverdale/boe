# UK monetary policy analysis

The Bank of England publishes detailed data on every Monetary Policy
Committee meeting: the decision, every member’s vote, and the quarterly
Monetary Policy Report forecasts. The **boe** package makes all of this
accessible in R.

## MPC decisions

[`boe_mpc_decisions()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_decisions.md)
returns every rate change since MPC independence in 1997:

``` r

library(boe)
library(ggplot2)

decisions <- boe_mpc_decisions()
#> ℹ Downloading from Bank of England
#> ✔ Downloading from Bank of England [836ms]
#> 
tail(decisions, 10)
#> # BoE [boe_mpc_decisions]: 1 series [IUDBEDR] · 10 obs · 1997-06-06 to 2026-12-15 · freq=decision
#>          date new_rate_pct prev_rate_pct change_bps direction
#> 61 2023-05-11         4.50          4.25         25      hike
#> 62 2023-06-22         5.00          4.50         50      hike
#> 63 2023-08-03         5.25          5.00         25      hike
#> 64 2024-08-01         5.00          5.25        -25       cut
#> 65 2024-11-07         4.75          5.00        -25       cut
#> 66 2025-02-06         4.50          4.75        -25       cut
#> 67 2025-05-08         4.25          4.50        -25       cut
#> 68 2025-08-07         4.00          4.25        -25       cut
#> 69 2025-12-18         3.75          4.00        -25       cut
#> 70 2026-11-05         4.00          3.75         25      hike
```

``` r

decisions$colour <- ifelse(decisions$direction == "hike", "#C0392B", "#2C5F8A")

ggplot(decisions, aes(x = date, y = change_bps, fill = direction)) +
  geom_col(width = 60, alpha = 0.85) +
  scale_fill_manual(values = c("hike" = "#C0392B", "cut" = "#2C5F8A")) +
  labs(title = "MPC rate changes since 1997",
       subtitle = "Basis points per decision — red: hikes, blue: cuts",
       x = NULL, y = "Change (bps)", fill = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "none",
        panel.grid.minor = element_blank())
```

![](monetary-policy_files/figure-html/decisions-plot-1.png)

## MPC voting record

[`boe_mpc_votes()`](https://charlescoverdale.github.io/boe/reference/boe_mpc_votes.md)
gives the individual vote of every MPC member at every meeting — the
richest view of the committee’s deliberations:

``` r

votes <- boe_mpc_votes()
#> ℹ Downloading MPC voting record from Bank of England
#> ✔ Downloading MPC voting record from Bank of England [677ms]
#> 
head(votes)
#> # BoE [boe_mpc_votes]: 1 series [MPCVOTING_BANKRATE] · 6 obs · 1997-06-06 to 2026-11-05 · freq=meeting
#>         date           member member_vote_pct decision_pct dissent
#> 1 1997-06-06 Charles Goodhart             6.5          6.5   FALSE
#> 2 1997-06-06     Eddie George             6.5          6.5   FALSE
#> 3 1997-06-06    Howard Davies             6.5          6.5   FALSE
#> 4 1997-06-06 Ian Plenderleith             6.5          6.5   FALSE
#> 5 1997-06-06      Mervyn King             6.5          6.5   FALSE
#> 6 1997-06-06    Willem Buiter             6.5          6.5   FALSE
```

### Dissent over time

Dissent — when a member votes for a different rate than the committee
decision — signals tension about the policy direction:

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

![](monetary-policy_files/figure-html/dissent-rate-1.png)

### Hawkish vs dovish dissent

Not all dissent is the same. Members can vote for a higher rate (hawkish
dissent) or a lower rate (dovish dissent):

``` r

dissenters <- votes[votes$dissent, ]
dissenters$direction <- ifelse(
  dissenters$member_vote_pct > dissenters$decision_pct,
  "Hawkish", "Dovish"
)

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
       subtitle = "Number of dissenters at each meeting (above: wanted higher rate, below: wanted lower)",
       x = NULL, y = "Dissenters", fill = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom",
        panel.grid.minor = element_blank())
#> Warning: `position_stack()` requires non-overlapping x
#> intervals.
```

![](monetary-policy_files/figure-html/hawk-dove-1.png)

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
  labs(title = "Most frequent MPC dissenters",
       subtitle = "Dissent rate among members with 10+ meetings",
       x = "Dissent rate (%)", y = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank(),
        panel.grid.major.y = element_blank())
```

![](monetary-policy_files/figure-html/top-dissenters-plot-1.png)

## MPR forecasts

The Monetary Policy Report (published quarterly) contains the BoE’s
economic projections.
[`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)
extracts the headline series:

``` r

mpr <- boe_mpr_forecasts()
#> ℹ Downloading November 2026 MPR archive
#> ✔ Downloading November 2026 MPR archive [453ms]
#> 
head(mpr)
#> # BoE [boe_mpr_forecasts]: 5 series [MPR_CPI_INFLATION,MPR_GDP_GROWTH,MPR_GDP_LEVEL,MPR_UNEMPLOYMENT,MPR_BANK_RATE] · 6 obs · 2004-02-01 to 2026-11-01 · freq=quarterly · as_of=november 2026
#>         date horizon horizon_date        series scenario value
#> 1 2004-02-01 2004 Q1   2004-01-01 cpi_inflation     <NA>   1.3
#> 2 2004-02-01 2004 Q2   2004-04-01 cpi_inflation     <NA>   1.6
#> 3 2004-02-01 2004 Q3   2004-07-01 cpi_inflation     <NA>   1.6
#> 4 2004-02-01 2004 Q4   2004-10-01 cpi_inflation     <NA>   1.7
#> 5 2004-02-01 2005 Q1   2005-01-01 cpi_inflation     <NA>   1.8
#> 6 2004-02-01 2005 Q2   2005-04-01 cpi_inflation     <NA>   1.7
```

### CPI inflation projection

``` r

cpi <- mpr[mpr$series == "cpi_inflation", ]
latest_pub <- max(cpi$date)
cpi_latest <- cpi[cpi$date == latest_pub, ]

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

![](monetary-policy_files/figure-html/cpi-forecast-1.png)

### GDP growth projection

``` r

gdp <- mpr[mpr$series == "gdp_growth", ]
gdp_latest <- gdp[gdp$date == max(gdp$date), ]

ggplot(gdp_latest, aes(x = horizon_date, y = value)) +
  geom_hline(yintercept = 0, linewidth = 0.3) +
  geom_col(fill = "#1A3A5C", alpha = 0.7, width = 60) +
  labs(title = "BoE GDP growth projection",
       subtitle = paste("From the", format(max(gdp$date), "%B %Y"),
                        "Monetary Policy Report"),
       x = NULL, y = "Per cent") +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank())
```

![](monetary-policy_files/figure-html/gdp-forecast-1.png)

## Bank Rate and mortgage rates together

Combining data sources shows how policy rate changes pass through to the
rates households actually pay:

``` r

rate <- boe_bank_rate(from = "2010-01-01", frequency = "monthly")
#> ℹ Downloading from Bank of England
#> ✔ Downloading from Bank of England [301ms]
#> 
mort <- boe_mortgage_rates(type = "2yr_fixed", from = "2010-01-01")
#> ℹ Downloading from Bank of England
#> ✔ Downloading from Bank of England [382ms]
#> 

combined <- data.frame(
  date = c(rate$date, mort$date),
  rate = c(rate$rate_pct, mort$rate_pct),
  series = c(rep("Bank Rate", nrow(rate)),
             rep("2-year fixed mortgage", nrow(mort)))
)

ggplot(combined, aes(x = date, y = rate, colour = series)) +
  geom_line(linewidth = 0.6) +
  scale_colour_manual(values = c("Bank Rate" = "#1A3A5C",
                                 "2-year fixed mortgage" = "#C0392B")) +
  labs(title = "Bank Rate vs 2-year fixed mortgage rate",
       subtitle = "Monthly series — the gap shows the lending spread",
       x = NULL, y = "Per cent", colour = NULL) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom",
        panel.grid.minor = element_blank())
```

![](monetary-policy_files/figure-html/rate-passthrough-1.png)

The spread between Bank Rate and mortgage rates widened sharply during
the 2022–23 hiking cycle as lenders priced in higher funding costs and
term premia.

## Next steps

- [`vignette("yield-curves")`](https://charlescoverdale.github.io/boe/articles/yield-curves.md)
  — Anderson-Sleath yield curves, 5y5y implied inflation, and OIS curve
  evolution
