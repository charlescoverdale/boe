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

test_that("the line on top names the series behind the rows, also after a filter", {
  local_cache()
  local_bank(list(
    "XUDLUSS,XUDLERS,XUDLBK27" = c("DATE,XUDLUSS,XUDLERS,XUDLBK27,XUDLBK35", "23 Dec 2026,1.2,1.1,22,343"),
    "XUDLBK27,XUDLUSS" = c("DATE,XUDLBK27,XUDLUSS", "23 Dec 2026,22,1.2"),
    "LPMVZRI,LPMVZRK" = c("DATE,LPMVZRI,LPMVZRK", "30 Apr 1993,3,2")
  ))
  series <- function(x) sub("^.*series \\[(.*)\\].*$", "\\1", capture.output(print(x))[1L])
  day <- "2026-12-23"
  x <- quiet(boe_exchange_rate(c("USD", "EUR", "CZK", "HUF"), day, day))
  expect_identical(series(x), "XUDLUSS,XUDLERS,XUDLBK27,XUDLBK35")
  expect_identical(series(x[x$currency == "EUR", ]), "XUDLERS")
  expect_identical(series(x[x$currency == "USD", ]), "XUDLUSS")
  # The koruna's rate for a pound is made from two series
  expect_identical(series(x[x$currency == "CZK", ]), "XUDLBK27,XUDLUSS")
  expect_identical(series(rbind(x[x$currency == "EUR", ], x[x$currency == "CZK", ])), "XUDLERS,XUDLBK27,XUDLUSS")
  expect_identical(series(quiet(boe_exchange_rate("CZK", day, day))), "XUDLBK27,XUDLUSS")

  x <- quiet(boe_consumer_credit(c("total", "other"), to = "1993-12-31", include_student_loans = TRUE))
  codes <- attr(x, "boe_query")$series_codes
  expect_identical(names(codes), c("total", "other"))
  expect_identical(series(x), paste(codes, collapse = ","))
  expect_identical(series(x[x$type == "other", ]), codes[["other"]])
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

test_that("student loans are in the series only when asked for", {
  local_cache()
  seen <- local_bank(list(LPMBI2O = c("DATE,LPMBI2O", "30 Apr 1993,1"), LPMVZRI = c("DATE,LPMVZRI", "30 Apr 1993,2")))
  expect_equal(quiet(boe_consumer_credit("total", to = "1993-12-31"))$amount_gbp_m, 1)
  x <- quiet(boe_consumer_credit("total", to = "1993-12-31", include_student_loans = TRUE))
  expect_equal(x$amount_gbp_m, 2)
  expect_equal(x$type, "total")
})

test_that("each series is in the catalogue once, under a function that exists", {
  expect_equal(anyDuplicated(boe_series$code), 0L)
  expect_equal(boe_series$title[boe_series$code == "IUDBEDR"], "Bank Rate (daily)")
  expect_equal(sum(boe_series$category == "exchange_rates"), 27L)
  expect_true(all(boe_series$helper %in% getNamespaceExports("boe")))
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
