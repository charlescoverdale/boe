# How each member of the Monetary Policy Committee voted

Every vote on Bank Rate since the Committee's first meeting in June
1997.

## Usage

``` r
boe_mpc_votes(cache = TRUE)
```

## Source

<https://www.bankofengland.co.uk/monetary-policy>

## Arguments

- cache:

  `TRUE` uses a saved copy if it is less than a day old. `FALSE`
  downloads again.

## Value

A data frame with one row for each meeting and member:

- date:

  Since August 2015, the day of the announcement. Before that, the last
  day of the meeting.

- member:

  Name.

- member_vote_pct:

  The Bank Rate the member voted for (per cent).

- vote:

  `"increase"`, `"maintain"` or `"decrease"`, compared with Bank Rate
  before the meeting.

- decision_pct:

  The Bank Rate the Committee set (per cent).

- dissent:

  `TRUE` if the member voted for something else.

## Details

For 23 votes in 1998 the Bank recorded only that the member wanted an
increase or a decrease, not the rate. For these `member_vote_pct` is
`NA`. All of them were against the decision. On 8 October 1998 the
Committee cut the rate, and two members recorded as `"decrease"` wanted
a larger cut.

## Dates

The dates are those in the Bank's file. From August 2015 that is the day
of the announcement, and the meeting usually ended the day before. Until
July 2015 it is the last day of the meeting (for September 2013, the day
after), when the decision was as a rule announced. Six since 2000 were
announced later: those of 9 October 2013, 9 April 2014, 8 October 2014,
3 June 2015 and 8 July 2015 on the next day, and that of 8 May 2015 on
11 May.

## See also

Other monetary policy:
[`boe_mpr_forecasts()`](https://charlescoverdale.github.io/boe/reference/boe_mpr_forecasts.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
# The latest votes against the decision
try(tail(subset(boe_mpc_votes(), dissent)))
#> Downloading from the Bank of England.
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#>            date            member member_vote_pct     vote decision_pct dissent
#> 2795 2026-09-17      Megan Greene            4.00 increase         3.75    TRUE
#> 2800 2026-11-05  Catherine L Mann            4.25 increase         4.00    TRUE
#> 2809 2026-12-17  Catherine L Mann            4.25 increase         4.00    TRUE
#> 2810 2026-12-17 Clare Lombardelli            4.25 increase         4.00    TRUE
#> 2812 2026-12-17          Huw Pill            4.25 increase         4.00    TRUE
#> 2813 2026-12-17      Megan Greene            4.25 increase         4.00    TRUE
options(op)
# }
```
