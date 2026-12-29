# boe_get(), the functions built on it, and the catalogue

test_that("every exchange rate is foreign currency for one pound", {
  local_cache()
  # The series for 23 December 2026. The expected values are from the Bank's page
  # of daily rates for that day.
  published <- c(XUDLUSS = "1.2737", XUDLERS = "1.1938", XUDLBK27 = "22.9445",
                 XUDLBK35 = "343.32", XUDLBK65 = "3.3084")
  seen <- local_bank(list(
    "XUDLUSS,XUDLERS,XUDLBK27" = c("DATE,XUDLUSS,XUDLERS,XUDLBK27,XUDLBK35,XUDLBK65",
                                   paste(c("23 Dec 2026", published), collapse = ",")),
    "XUDLBK27,XUDLUSS" = c("DATE,XUDLBK27,XUDLUSS", "22 Dec 2026,22.9,", "23 Dec 2026,22.9445,1.2737")
  ))
  x <- quiet(boe_exchange_rate(c("USD", "EUR", "CZK", "HUF", "ILS"), "2026-12-22", "2026-12-23"))
  rate <- stats::setNames(x$rate, x$currency)
  expect_equal(rate[c("USD", "EUR")], c(USD = 1.2737, EUR = 1.1938))
  expect_equal(rate[c("CZK", "HUF", "ILS")], c(CZK = 29.2244, HUF = 437.2867, ILS = 4.2138), tolerance = 5e-5)

  # The dollar rate used for the sum is not returned, and a day without one is left out.
  x <- quiet(boe_exchange_rate("czk", "2026-12-22", "2026-12-23"))
  expect_equal(x$currency, "CZK")
  expect_equal(x$date, as.Date("2026-12-23"))
})

test_that("gaps between series are left out and nothing else is", {
  local_cache()
  local_bank(list(SeriesCodes = c("DATE,AAA,BBB", "31 Jan 2024,1.5,", "29 Feb 2024,n/a,7")))
  expect_warning(x <- quiet(boe_get(c("aaa ", "BBB", "BBB"), "2024-01-01", "2024-03-01")),
                 "1 value from the Bank of England is not a number")
  expect_equal(as.data.frame(unclass(x)[1:3]),
               data.frame(date = as.Date(c("2024-01-31", "2024-02-29")), code = c("AAA", "BBB"), value = c(1.5, 7)))
})

test_that("no data in the range gives an empty table of the same kind, and a warning", {
  local_cache()
  local_bank(list(IUDBEDR = "DATE,IUDBEDR", LPMVTVX = c("DATE,LPMVTVX", "31 Jan 2024,55000")))
  expect_warning(x <- quiet(boe_bank_rate("2024-01-06", "2024-01-07")), "no data from 2024-01-06 to 2024-01-07")
  expect_equal(dim(x), c(0L, 2L))
  y <- quiet(boe_mortgage_approvals("2024-01-01", "2024-01-31"))
  expect_s3_class(x$date, "Date")
  expect_type(x$rate_pct, "double")
  expect_equal(names(y), c("date", "approvals"))
})

test_that("two ranges never share a saved file", {
  local_cache()
  # These two did, up to version 0.4.1.
  local_bank(list("Datefrom=01/Jan/2010" = c("DATE,IUMASOIA", "31 Jan 2010,1.5"),
                  "Datefrom=01/Jan/2001" = c("DATE,IUMASOIA", "31 Jan 2001,5.8")))
  a <- quiet(boe_sonia("2010-01-01", "2015-12-31", "monthly"))
  b <- quiet(boe_sonia("2001-01-01", "2024-12-31", "monthly"))
  expect_equal(c(a$rate_pct, b$rate_pct), c(1.5, 5.8))
})

test_that("requests are in English whatever the computer's language, and start in 1963", {
  local_cache()
  seen <- local_bank(list(IUDBEDR = c("DATE,IUDBEDR", "02 Mar 1975,11.5", "02 Dec 1975,12")))
  for (language in c("C", "de_DE.UTF-8", "fr_FR.UTF-8")) {
    set <- suppressWarnings(try(withr::local_locale(LC_TIME = language), silent = TRUE))
    expect_message(x <- boe_get("IUDBEDR", "1950-01-01", "1975-12-31", cache = FALSE), "moved up")
    expect_equal(x$date, as.Date(c("1975-03-02", "1975-12-02")))
  }
  expect_match(seen$urls, "Datefrom=01/Jan/1963&Dateto=31/Dec/1975", fixed = TRUE)
})

test_that("gilt yields come in order of date, then maturity", {
  local_cache()
  local_bank(list(IUDSNPY = c("DATE,IUDSNPY,IUDMNPY,IUDLNPY", "02 Jan 2024,3.55,3.72,4.19", "03 Jan 2024,3.56,3.76,4.23")))
  x <- quiet(boe_yield_curve("2024-01-01", "2024-01-05"))
  expect_equal(x$maturity, rep(c("5yr", "10yr", "20yr"), 2))
  expect_equal(x$yield_pct, c(3.55, 3.72, 4.19, 3.56, 3.76, 4.23))
})

test_that("days on which the database repeats an earlier day are reported", {
  local_cache()
  head <- "DATE,IUDSNPY,IUDMNPY,IUDLNPY"
  rows <- c("02 Jan 2024,3.5512,3.7212,4.1912", "03 Jan 2024,3.5512,3.7234,4.1912",
            "04 Jan 2024,3.5600,3.7600,4.2300", "05 Jan 2024,3.5512,3.7234,4.1912", "08 Jan 2024,3.5,3.7,4.2")
  local_bank(list("Datefrom=01/Jan/2024" = c(head, rows), "Datefrom=03/Oct/2023" = head,
                  "Datefrom=05/Jan/2024" = c(head, rows[4:5]), "Datefrom=07/Oct/2023" = c(head, rows[1:3]),
                  "Datefrom=08/Jan/2024" = c(head, rows[5]), "Datefrom=10/Oct/2023" = c(head, rows[1:4])))
  # 3 January has two of the figures of the 2nd, by chance. The 5th has all of the 3rd's
  expect_message(x <- boe_yield_curve("2024-01-01", "2024-01-08"), "On 1 of these days, the last 2024-01-05")
  expect_equal(repeated_days(x), as.Date("2024-01-05"))
  expect_equal(nrow(x), 15L)

  # The day that is repeated can be before the range
  expect_message(x <- boe_yield_curve("2024-01-05", "2024-01-08"), "On 1 of these days, the last 2024-01-05")
  expect_equal(unique(x$date), as.Date(c("2024-01-05", "2024-01-08")))
  expect_equal(attr(x, "boe_query")$from, as.Date("2024-01-05"))

  # A wrong day before the range is not one of the days asked for
  said <- testthat::capture_messages(boe_yield_curve("2024-01-08", "2024-01-08"))
  expect_no_match(said, "repeat")
})

test_that("yields still come if the days before them cannot be fetched", {
  local_cache()
  local_bank(list("Datefrom=02/Jan/2024" = c("DATE,IUDSNPY,IUDMNPY,IUDLNPY", "02 Jan 2024,3.55,3.72,4.19")))
  expect_message(x <- boe_yield_curve("2024-01-02", "2024-01-02"), "before 2024-01-02 could not be fetched")
  expect_equal(x$yield_pct, c(3.55, 3.72, 4.19))
})

test_that("student loans are in the series only when asked for", {
  local_cache()
  seen <- local_bank(list(LPMBI2O = c("DATE,LPMBI2O", "30 Apr 1993,1"), LPMVZRI = c("DATE,LPMVZRI", "30 Apr 1993,2")))
  expect_equal(quiet(boe_consumer_credit("total", to = "1993-12-31"))$amount_gbp_m, 1)
  x <- quiet(boe_consumer_credit("total", to = "1993-12-31", include_student_loans = TRUE))
  expect_equal(x$amount_gbp_m, 2)
  expect_equal(x$type, "total")
})

test_that("the catalogue finds series by title, code, category and frequency", {
  expect_equal(boe_search("iudbedr")$title, "Bank Rate (daily)")
  expect_setequal(boe_search("SONIA", frequency = c("monthly", "annual"))$code, c("IUMASOIA", "IUAASOIA"))
  expect_equal(nrow(boe_search(category = "exchange_rates")), 27L)
  expect_message(x <- boe_search("nothing like this"), "whole database")
  expect_equal(names(x), names(boe_series))
})

test_that("the catalogue says which series the Bank adjusts for the season", {
  # From the Bank's own description of each series in its database, 28 December 2026.
  mortgages <- boe_series[boe_series$helper == "boe_mortgage_rates", ]
  expect_setequal(mortgages$code, c("IUMBV34", "IUMBV37", "IUMBV42", "IUMTLMV"))
  expect_equal(unique(mortgages$seasonal_adjustment), "NSA")
})

test_that("printing says where the data came from", {
  local_cache()
  local_bank(list(IUDBEDR = c("DATE,IUDBEDR", "02 Jan 2024,5.25")))
  expect_output(print(quiet(boe_bank_rate("2024-01-02", "2024-01-02"))), "BoE [boe_bank_rate]: 1 series [IUDBEDR]", fixed = TRUE)
})
