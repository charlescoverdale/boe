# The Bank's website itself: do the addresses, codes, sheets and labels still work?
# Run with LIVE_CHECKS=true. GitHub does so every week.

live <- function() skip_if(Sys.getenv("LIVE_CHECKS") != "true", "LIVE_CHECKS is not true")
days_old <- function(date) as.numeric(Sys.Date() - max(date))
# The Bank publishes no yield curves over Christmas and New Year, for about 18 days.
RECENT <- 25

test_that("boe_get(): every code in the catalogue still works", {
  live()
  local_cache()
  x <- quiet(boe_get(boe_series$code, from = Sys.Date() - 730))
  expect_setequal(x$code, boe_series$code)
  daily <- x[x$code %in% boe_series$code[boe_series$frequency == "daily"], ]
  expect_lt(max(tapply(daily$date, daily$code, days_old)), RECENT)
})

test_that("boe_series: the first dates are those of the database", {
  live()
  local_cache()
  s <- boe_series[boe_series$start_date < as.Date("2000-02-01"), ]
  x <- quiet(boe_get(s$code, to = "2000-02-01"))
  first <- vapply(s$code, function(code) format(min(x$date[x$code == code])), "", USE.NAMES = FALSE)
  expect_equal(first, format(s$start_date))
})

test_that("the functions for one series give the published figures", {
  live()
  local_cache()
  # What the database gave on 28 December 2026. Rates are not revised.
  expect_equal(quiet(boe_bank_rate("2020-03-18", "2020-03-19"))$rate_pct, c(0.25, 0.1))
  expect_equal(quiet(boe_sonia("2020-03-20", "2020-03-20"))$rate_pct, 0.0706)
  expect_equal(quiet(boe_exchange_rate("USD", "2024-01-02", "2024-01-02"))$rate, 1.2625)
  expect_equal(quiet(boe_get(c("IUDSNPY", "IUDMNPY", "IUDLNPY"), "2024-01-02", "2024-01-02"))$value, c(3.443, 3.719, 4.012))
  expect_equal(quiet(boe_mortgage_rates("2yr_fixed", "2022-10-31", "2022-10-31"))$rate_pct, 5.99)
  # These three are revised a little from time to time.
  expect_equal(quiet(boe_mortgage_approvals("2020-05-31", "2020-05-31"))$approvals, 9363, tolerance = 0.1)
  expect_equal(quiet(boe_money_supply("2020-12-31", "2020-12-31"))$amount_gbp_m, 2810024, tolerance = 0.05)
  expect_equal(quiet(boe_consumer_credit("credit_card", "2020-12-31", "2020-12-31"))$amount_gbp_m, 58180, tolerance = 0.05)
})

test_that("boe_curve(): every curve has all four sheets, and agrees with the database", {
  live()
  skip_if_not_installed("readxl")
  local_cache()
  start <- c(nominal = "1970-01-31", real = "1985-01-31", inflation = "1985-01-31", ois = "2009-01-31", blc = "1990-01-31")
  for (curve in rownames(YIELD_FILES)) for (measure in c("spot", "forward")) for (segment in c("standard", "short")) {
    x <- expect_no_warning(quiet(boe_curve(curve, measure, segment, "monthly")))
    expect_gt(nrow(x), 5000)
    if (segment == "standard") expect_equal(format(min(x$date)), start[[curve]])
    if (curve != "blc") expect_lt(days_old(x$date), 70)
  }
  x <- quiet(boe_curve("nominal"))
  expect_lt(days_old(x$date), RECENT)
  x <- x[x$maturity_years == 10, ]
  y <- quiet(boe_get("IUDMNZC", from = min(x$date), to = max(x$date)))
  both <- merge(x, y, by = "date")
  expect_gt(nrow(both), 0L)
  expect_equal(both$rate_pct, both$value, tolerance = 0.005)
})

test_that("boe_mpc_votes(): the votes add up to the Bank's own count for each member", {
  live()
  skip_if_not_installed("readxl")
  dir <- local_cache()
  v <- quiet(boe_mpc_votes())
  expect_lt(days_old(v$date), 75)
  expect_equal(sum(is.na(v$member_vote_pct)), 23L)
  # The dates that the help says are the day of the meeting, not of the announcement
  expect_in(as.Date(c("2013-10-09", "2014-04-09", "2014-10-08", "2015-05-08", "2015-06-03", "2015-07-08")), v$date)
  x <- read_sheet(file.path(dir, "mpcvoting.xlsx"), MPC_SHEET)
  names <- x[which(x == MPC_LABELS[["members"]], arr.ind = TRUE)[1L], ]
  for (vote in c("increase", "maintain", "decrease")) {
    label <- paste("Voted to", if (vote == "decrease") "reduce" else vote)
    count <- as.numeric(x[which(x == label, arr.ind = TRUE)[1L], match(unique(v$member), names)])
    expect_equal(as.vector(table(factor(v$member, unique(v$member)), v$vote)[, vote]), count)
  }
})

test_that("boe_mpr_forecasts(): the latest report has every series", {
  live()
  skip_if_not_installed("readxl")
  local_cache()
  x <- expect_no_warning(quiet(boe_mpr_forecasts(rownames(MPR_SERIES))))
  expect_lt(days_old(x$date), 150)
  expect_setequal(x$series[!is.na(x$scenario)], rownames(MPR_SERIES)[nzchar(MPR_SERIES$scenario)])
  expect_true(all(x$projection[x$horizon_date > Sys.Date()]))
  # From "Parameters for MPC CPI inflation projections", published with the August
  # 2024 report.
  old <- quiet(boe_mpr_forecasts("cpi_inflation", "august", 2024))
  old <- old[old$date == "2024-08-01" & old$projection, ]
  expect_equal(old$value[match(c("2024 Q3", "2025 Q3", "2026 Q3", "2027 Q3"), old$horizon)], c(2.3, 2.4, 1.7, 1.5))
})
