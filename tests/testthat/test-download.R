# What happens when the Bank's website is down, has changed or sends something odd

error_page <- c(
  "<!DOCTYPE html>", "<html><head><title>", "    Error", "</title>", "<script>var Error = 'not this';</script></head>",
  "<body><h1>Bank of England | Database</h1><div><h1>Error</h1>", "<p>REASON</p>", "<p>Contact the DSD Editor.</p></div></body></html>"
)

test_that("the Bank's error page is passed on in its own words, and not saved", {
  dir <- local_cache()
  local_bank(list(IUDBEDR = sub("REASON", "Access denied.", error_page)))
  err <- expect_error(quiet(boe_get("IUDBEDR", "2024-01-01", "2024-01-31")), "Access denied")
  expect_no_match(conditionMessage(err), "series codes")
  local_bank(list(IUDBEDR = sub("REASON", "Invalid series code value supplied.", error_page)))
  expect_error(quiet(boe_get(c("IUDBEDR", "NOTASERIES"), "2024-01-01", "2024-01-31")), "One wrong code stops the whole request")
  local_bank(list(IUDBEDR = ""))
  expect_error(quiet(boe_get("IUDBEDR", "2024-01-01", "2024-01-31")), "empty reply")
  expect_length(list.files(dir), 0L)
})

test_that("every function that downloads stops with a plain message if the site is down or has moved", {
  skip_if_not_installed("readxl")
  local_cache()
  calls <- list(
    function() boe_get("IUDBEDR"), boe_bank_rate, boe_sonia, boe_exchange_rate, boe_yield_curve, boe_mortgage_rates,
    boe_mortgage_approvals, boe_money_supply, boe_consumer_credit, boe_curve, boe_mpc_votes, boe_mpr_forecasts
  )
  page <- "<!DOCTYPE html><html><body><h1>This page has moved</h1></body></html>"
  for (f in calls) {
    local_bank_down()
    expect_error(quiet(f()), "Could not get this from the Bank of England.*Could not resolve host.*internet connection")
    local_bank(list("bankofengland.co.uk" = page))
    expect_error(quiet(f()), "Could not get this from the Bank of England.*web page")
    local_bank(list("bankofengland.co.uk" = "x"), status = 403L)
    expect_error(quiet(f()), "HTTP 403")
  }
})

test_that("an error that usually passes is tried again, but not one that asks for a long wait", {
  # The database now and then answers a good request with a 500
  for (status in c(429L, 500L, 502L, 503L, 504L)) expect_true(boe_worth_a_wait(httr2::response(status)))
  expect_false(boe_worth_a_wait(httr2::response(404L)))
  expect_false(boe_worth_a_wait(httr2::response(429L, headers = list(`Retry-After` = "3600"))))
})

test_that("an old copy is used with a warning that gives its date", {
  dir <- local_cache()
  ask <- function(cache = TRUE) quiet(boe_get("IUDBEDR", "2024-01-01", "2024-01-02", cache = cache))
  local_bank(list(IUDBEDR = c("DATE,IUDBEDR", "02 Jan 2024,5.25")))
  ask()
  local_bank_down()
  expect_no_warning(ask())
  expect_error(ask(cache = FALSE), "copy saved on .*cache = TRUE")

  age_files(dir, days = 31)
  day <- format(Sys.time() - 31 * 86400, "%Y-%m-%d")
  expect_warning(x <- ask(), day)
  expect_equal(x$value, 5.25)
  expect_equal(format(attr(x, "boe_query")$fetched_at, "%Y-%m-%d"), day)

  # A bad reply does not replace the good copy either.
  local_bank(list(IUDBEDR = "<html>moved</html>"))
  expect_warning(expect_equal(ask()$value, 5.25), "web page")
  local_bank(list(IUDBEDR = c("DATE,IUDBEDR", "02 Jan 2024,5")))
  expect_equal(ask()$value, 5)
})

test_that("a zip file that was cut short is refused", {
  whole <- readBin(fixture("latest.zip"), "raw", 1e6)
  part  <- withr::local_tempfile()
  writeBin(whole[1:5000], part)
  expect_error(check_zip(part), class = "boe_no_file")
  expect_no_error(check_zip(fixture("latest.zip")))
})

test_that("a server that asks for an hour's wait is not waited for", {
  busy <- function(...) httr2::response(503L, headers = list(...))
  expect_true(boe_worth_a_wait(busy()))
  expect_true(boe_worth_a_wait(busy(`Retry-After` = "5")))
  expect_false(boe_worth_a_wait(busy(`Retry-After` = "3600")))
})

test_that("clearing the cache leaves other files in the folder alone", {
  dir  <- local_cache()
  ours <- c(paste0("iadb-", strrep("a", 32), ".csv"), "0000012345_0100.csv", "yield-curve-latest.zip",
            "yield-archive-nominal-monthly.zip", "mpr-november-2026.zip", "mpcvoting.xlsx")
  own  <- c("thesis.docx", "bank_rate_2024.csv", "yield-curve.zip")
  file.create(file.path(dir, c(ours, own)))
  expect_equal(quiet(clear_cache(max_age_days = 1)), 0L)
  expect_equal(quiet(clear_cache()), length(ours))
  expect_setequal(list.files(dir), own)
})

test_that("a range that can still get new figures is asked for again after a day", {
  dir <- local_cache()
  ask <- function(to) quiet(boe_get("IUDBEDR", "2024-01-01", to))
  recent <- list(Sys.Date() - 30, Sys.Date() - 150, as.Date(paste0(format(Sys.Date(), "%Y"), "-12-31")) + 365)
  for (to in recent) {
    local_bank(list(IUDBEDR = c("DATE,IUDBEDR", "02 Jan 2024,5.25")))
    expect_equal(nrow(ask(to)), 1L)
    age_files(dir, days = 2)
    local_bank(list(IUDBEDR = c("DATE,IUDBEDR", "02 Jan 2024,5.25", "03 Jan 2024,5.25")))
    expect_equal(nrow(ask(to)), 2L)
  }
  local_bank(list(IUDBEDR = c("DATE,IUDBEDR", "02 Jan 2024,5.25")))
  expect_equal(nrow(ask("2024-01-05")), 1L)
  age_files(dir, days = 2)
  local_bank_down()
  expect_no_warning(ask("2024-01-05"))
})
