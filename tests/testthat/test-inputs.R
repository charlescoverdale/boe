test_that("wrong input stops at once, with the name of the argument", {
  local_cache()
  seen <- local_bank()
  wrong <- function(call, message) {
    expect_error(call, message, fixed = TRUE)
  }
  for (codes in list(character(), NA_character_, 1, NULL, "IUDBEDR&x=1", rep(paste0("A", 1:301), 1))) {
    wrong(boe_get(codes), "`series_codes` must be 1 to 300 codes")
  }
  for (day in list("01/02/2024", "1 Feb 2024", "2024-02-30", "2024-02", 20240201, NA, NULL, character(), c("2024-02-01", "2024-03-01"))) {
    wrong(boe_bank_rate(from = day), "`from` must be a single date with the year first")
    wrong(boe_sonia(to = day), "`to` must be a single date with the year first")
  }
  wrong(boe_get("IUDBEDR", "2024-02-01", "2024-01-01"), "`from` (2024-02-01) must not be after `to` (2024-01-01)")
  wrong(boe_get("IUDBEDR", "1950-01-01", "1960-01-01"), "has nothing from 1950-01-01")
  wrong(boe_get("IUDBEDR", Sys.Date() + 1, Sys.Date() + 2), "has nothing from")
  wrong(boe_get("IUDBEDR", cache = NA), "`cache` must be `TRUE` or `FALSE`")
  wrong(boe_bank_rate(frequency = "weekly"), "`frequency` must be one of \"daily\" or \"monthly\"")
  wrong(boe_exchange_rate("POUND"), "`currency` must be one or more of")
  wrong(boe_exchange_rate(character()), "`currency` must be one or more of")
  expect_no_match(conditionMessage(expect_error(boe_exchange_rate(character()))), "You gave")
  expect_no_match(conditionMessage(expect_error(boe_get(NULL))), "You gave")
  wrong(boe_mortgage_rates("tracker"), "`type` must be one or more of")
  wrong(boe_mortgage_approvals(seasonally_adjusted = "yes"), "`seasonally_adjusted` must be")
  wrong(boe_money_supply(seasonally_adjusted = NULL), "`seasonally_adjusted` must be")
  wrong(boe_consumer_credit("cars"), "`type` must be one or more of")
  wrong(clear_cache("all"), "`max_age_days` must be a single number")
  skip_if_not_installed("readxl")
  wrong(boe_curve("euro"), "`curve` must be one of")
  wrong(boe_curve(c("nominal", "real")), "`curve` must be one of")
  wrong(boe_curve(segment = "long"), "`segment` must be one of")
  wrong(boe_curve(cache_ttl_h = -1), "`cache_ttl_h` must be a single number")
  wrong(boe_mpc_votes(cache = "no"), "`cache` must be")
  wrong(boe_mpr_forecasts("inflation"), "`series` must be one or more of")
  wrong(boe_mpr_forecasts(year = 2025), "`month` must be the name of a month")
  wrong(boe_mpr_forecasts(month = c("may", "june"), year = 2025), "`month` must be the name of a month")
  wrong(boe_mpr_forecasts(month = "february", year = 2003), "`year` must be a year from 2004")
  wrong(boe_mpr_forecasts(month = "february"), "`year` must be a year from 2004")
  expect_length(seen$urls, 0L)
})

test_that("dates can be written in the usual ways", {
  day <- as.Date("2024-02-01")
  expect_equal(check_date("2024-02-01", "from"), day)
  expect_equal(check_date("2024/2/1", "from"), day)
  expect_equal(check_date(as.POSIXct("2024-02-01 12:00", tz = "UTC"), "from"), day)
})
