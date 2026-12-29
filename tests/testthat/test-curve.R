# The rates in the fixtures are made up: 2 + years / 10 + a hundredth for each day of
# the date's number since the last multiple of 50, + 1 for inflation. The expected rates
# are worked out from that. Forward rates are 0.5 higher, so a wrong sheet shows.
skip_if_not_installed("readxl")

test_that("each segment comes from the right sheet of every workbook", {
  local_cache()
  local_bank(list(oismonthedata = fixture("ois-monthly.zip")))
  x <- quiet(boe_curve("ois", frequency = "monthly"))
  expect_equal(unique(x$date), as.Date(c("2015-11-30", "2015-12-31", "2016-01-31", "2024-12-31", "2026-10-30", "2026-11-30")))
  at <- function(day, years) x$rate_pct[x$date == day & x$maturity_years == years]
  expect_equal(at("2024-12-31", 10), 3.07)
  expect_equal(at("2026-11-30", 2), 2.26)
  # The workbook for 2009 to 2015 has monthly steps on its only sheets.
  expect_equal(x$maturity_years[x$date == "2015-12-31"], c(0.5, 1, 2, 2.5, 5))
  expect_equal(at("2015-12-31", 5), 2.69)

  x <- quiet(boe_curve("ois", segment = "short", frequency = "monthly"))
  expect_equal(x$maturity_years[x$date == "2015-12-31"], c(1, 6, 12, 24, 25, 30, 60) / 12)
  expect_equal(at("2015-12-31", 1 / 12), 2.198333)
  expect_equal(at("2026-11-30", 25 / 12), 2.268333)
})

test_that("daily history runs on into the current month", {
  local_cache()
  seen <- local_bank(list(oisddata = fixture("ois-monthly.zip"), "latest-yield" = fixture("latest.zip")))
  x <- quiet(boe_curve("ois", from = "2026-11-01"))
  expect_equal(unique(x$date), as.Date(c("2026-11-30", "2026-12-01", "2026-12-17")))
  expect_equal(anyDuplicated(x[c("date", "maturity_years")]), 0L)
  expect_length(attr(x, "boe_query")$source_url, 2L)

  # A range inside the history, and month-end data, need no second file.
  local_cache()
  seen <- local_bank(list(oisddata = fixture("ois-monthly.zip"), oismonthedata = fixture("ois-monthly.zip")))
  quiet(boe_curve("ois", from = "2026-11-01", to = "2026-11-30"))
  quiet(boe_curve("ois", frequency = "monthly", from = "2026-11-01"))
  expect_no_match(seen$urls, "latest")
})

test_that("history saved before the last month ended is fetched again", {
  local_cache()
  curve <- function(last) {
    days <- seq(as.Date("2026-10-01"), as.Date(last), by = "day")
    data.frame(date = days, maturity_years = 5, rate_pct = 4)
  }
  fetched <- character()
  history <- "2026-10-31"
  local_mocked_bindings(
    boe_download = function(url, file, max_age_h, ...) {
      if (max_age_h == 0) history <<- newest
      fetched <<- c(fetched, file)
      fixture("latest.zip")
    },
    read_curve = function(...) {
      if (grepl("latest", utils::tail(fetched, 1L))) {
        x <- curve("2026-12-17")
        x[x$date >= "2026-12-01", ]
      } else {
        curve(history)
      }
    }
  )
  newest <- "2026-11-30"
  x <- expect_no_warning(boe_curve("nominal", from = "2026-10-01"))
  expect_equal(x$date, seq(as.Date("2026-10-01"), as.Date("2026-12-17"), by = "day"))
  # If the Bank has not put the month in the history yet, the gap is named.
  history <- newest <- "2026-10-31"
  expect_warning(boe_curve("nominal", from = "2026-10-01"), "between 2026-10-31 and 2026-12-01")
})

test_that("a row without a date is left out, and a start later than six months is kept", {
  local_cache()
  local_bank(list("latest-yield" = fixture("latest.zip")))
  x <- quiet(boe_curve("inflation", segment = "short"))
  expect_equal(unique(x$date), as.Date(c("2026-12-01", "2026-12-17")))
  expect_equal(x$rate_pct[1:3], c(3.278333, 3.32, 3.57))
})

test_that("dates without a curve give an empty table and say what there is", {
  local_cache()
  local_bank(list(oismonthedata = fixture("ois-monthly.zip")))
  expect_warning(x <- quiet(boe_curve("ois", frequency = "monthly", to = "2008-12-31")), "from 2015-11-30 to 2026-11-30")
  expect_equal(dim(x), c(0L, 3L))
  expect_s3_class(x$date, "Date")
})

test_that("a workbook, sheet or label that has gone is named", {
  local_cache()
  local_bank(list("latest-yield" = fixture("latest.zip")))
  expect_error(quiet(boe_curve("nominal")), "no workbook named \"GLC Nominal\"", class = "boe_layout_error")
  local_mocked_bindings(YIELD_SHEETS = c("spot standard" = "zero curve"))
  expect_error(quiet(boe_curve("ois")), "no sheet named \"zero curve\"", class = "boe_layout_error")
  expect_error(read_curve_sheet(cbind(c("Maturity", "1"), "2"), "a.xlsx"), "starts with \"years:\"", class = "boe_layout_error")
  expect_error(as_number(c("1", "n.a.", "see note"), "a.xlsx"), "see note", class = "boe_layout_error")
})
