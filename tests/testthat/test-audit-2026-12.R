# Regression tests for the faults found by the December 2026 audit.

test_that("clearing the cache leaves the user's own files alone", {
  dir <- tempfile("project_")
  dir.create(file.path(dir, "results"), recursive = TRUE)
  op <- options(boe.cache_dir = dir)
  on.exit({
    options(op)
    unlink(dir, recursive = TRUE)
  }, add = TRUE)
  cached <- c(
    "0000012345_0100.csv",
    "yield-curve-latest.zip",
    "yield-archive-nominal-monthly.zip",
    "mpr-november-2026.zip",
    "mpcvoting.xlsx"
  )
  own <- c(
    "thesis.docx",
    "my_data.rds",
    "bank_rate_2024.csv",
    "yield-curve.zip",
    "results/model.csv"
  )
  for (f in cached) writeLines("x", file.path(dir, f))
  for (f in own) writeLines("a,b", file.path(dir, f))
  expect_equal(suppressMessages(boe_cache_info())$n_files, length(cached))
  suppressMessages(clear_cache())
  expect_setequal(list.files(dir, recursive = TRUE), own)
})

test_that("the package's own cache folder is emptied whatever the file names", {
  home <- tempfile("cache_home_")
  old_env <- Sys.getenv("R_USER_CACHE_DIR", unset = NA)
  Sys.setenv(R_USER_CACHE_DIR = home)
  op <- options(boe.cache_dir = NULL)
  on.exit({
    options(op)
    if (is.na(old_env)) Sys.unsetenv("R_USER_CACHE_DIR") else Sys.setenv(R_USER_CACHE_DIR = old_env)
    unlink(home, recursive = TRUE)
  }, add = TRUE)
  dir <- tools::R_user_dir("boe", "cache")
  dir.create(dir, recursive = TRUE)
  writeLines("x", file.path(dir, "file_from_an_old_version.rds"))
  suppressMessages(clear_cache())
  expect_length(list.files(dir, recursive = TRUE), 0L)
})

# ---- helpers ----------------------------------------------------------------

# Answer every request with `body`, and count the requests.
local_bank_reply <- function(body, status = 200L, env = parent.frame()) {
  seen <- new.env()
  seen$urls <- character(0)
  httr2::local_mocked_responses(function(req) {
    seen$urls <- c(seen$urls, req$url)
    text <- if (is.function(body)) body(req$url) else body
    httr2::response(status_code = status, url = req$url,
                    body = charToRaw(paste(text, collapse = "\r\n")))
  }, env = env)
  seen
}

local_boe_cache <- function(env = parent.frame()) {
  dir <- tempfile("boe_cache_")
  op  <- options(boe.cache_dir = dir)
  withr::defer({
    options(op)
    unlink(dir, recursive = TRUE)
  }, envir = env)
  dir
}

bank_error_page <- c(
  "<!DOCTYPE html>", "<html>", "<head>", "<title>", "    Error", "</title>",
  "<script>var Error = 'not this';</script>", "</head>", "<body>",
  "<h1>Bank of England | Database</h1>", "<div><h1>Error</h1>",
  "<p>Access denied.</p>",
  "<p>If you have a problem or question relating to the database, please contact the DSD Editor.</p>",
  "</div></body></html>"
)

# ---- exchange rates ---------------------------------------------------------

test_that("every exchange rate is foreign currency per pound", {
  skip_if_not_installed("withr")
  local_boe_cache()
  # The Bank's series for 23 December 2026. The expected values are from its
  # daily rates page, "into GBP", for the same day.
  published <- c(XUDLUSS = "1.2737", XUDLERS = "1.1938", XUDLBK27 = "22.9445",
                 XUDLBK35 = "343.32", XUDLBK65 = "3.3084", XUDLB8KL = "5.658")
  local_bank_reply(function(url) {
    codes <- strsplit(sub(".*SeriesCodes=([^&]+).*", "\\1", url), ",")[[1]]
    c(paste(c("DATE", codes), collapse = ","),
      paste(c("23 Dec 2026", published[codes]), collapse = ","))
  })
  x <- suppressMessages(boe_exchange_rate(
    c("USD", "EUR", "CZK", "HUF", "ILS", "BRL"),
    from = "2026-12-23", to = "2026-12-23"
  ))
  rate <- stats::setNames(x$rate, x$currency)
  expect_equal(rate[["USD"]], 1.2737)
  expect_equal(rate[["EUR"]], 1.1938)
  expect_equal(rate[["CZK"]], 29.2244, tolerance = 5e-5)
  expect_equal(rate[["HUF"]], 437.2867, tolerance = 5e-5)
  expect_equal(rate[["ILS"]], 4.2138, tolerance = 5e-5)
  expect_equal(rate[["BRL"]], 5.658 * 1.2737)

  # The dollar rate fetched for the conversion is not returned unasked.
  czk <- suppressMessages(boe_exchange_rate("czk", from = "2026-12-23",
                                            to = "2026-12-23"))
  expect_equal(czk$currency, "CZK")
  expect_equal(czk$rate, 29.2244, tolerance = 5e-5)
})

test_that("a day without a dollar rate gives no cross rate", {
  skip_if_not_installed("withr")
  local_boe_cache()
  local_bank_reply(c("DATE,XUDLBK27,XUDLUSS", "22 Dec 2026,22.9,",
                     "23 Dec 2026,22.9445,1.2737"))
  x <- suppressMessages(boe_exchange_rate("CZK", from = "2026-12-22",
                                          to = "2026-12-23"))
  expect_equal(x$date, as.Date("2026-12-23"))
})

test_that("the currency list and the catalogue say what each series is priced in", {
  l <- list_exchange_rates()
  expect_equal(l$boe_code[l$currency == "USD"], "XUDLUSS")
  expect_setequal(l$currency[l$quoted_per %in% "USD"],
                  c("CZK", "HUF", "ILS", "BRL"))
  fx <- boe_series[boe_series$category == "exchange_rates", ]
  expect_setequal(fx$code, l$boe_code)
  expect_setequal(fx$code[fx$unit == "currency_per_usd"],
                  l$boe_code[l$quoted_per %in% "USD"])
  expect_false("XUDLGBD" %in% boe_series$code)
})

test_that("bad currency input is refused", {
  expect_error(boe_exchange_rate(character(0)), "currency codes")
  expect_error(boe_exchange_rate(NA_character_), "currency codes")
  expect_error(boe_exchange_rate(1), "currency codes")
})

# ---- cache file names -------------------------------------------------------

test_that("different requests never share a cache file", {
  years <- expand.grid(from = 1990:2026, to = 1990:2026)
  years <- years[years$from <= years$to, ]
  urls  <- sprintf("%s?Datefrom=01/Jan/%d&Dateto=31/Dec/%d&SeriesCodes=IUMASOIA",
                   BOE_API, years$from, years$to)
  names <- vapply(urls, digest_url_boe, character(1))
  expect_equal(anyDuplicated(names), 0L)
  expect_match(names, "^[0-9a-f]{32}$")
  # The MD5 of "a", from RFC 1321.
  expect_equal(digest_url_boe("a"), "0cc175b9c0f1b6a831c399e269772661")
})

test_that("two ranges that once shared a cache file return their own data", {
  skip_if_not_installed("withr")
  local_boe_cache()
  local_bank_reply(function(url) {
    year <- sub(".*Datefrom=\\d+/[A-Za-z]+/(\\d{4}).*", "\\1", url)
    c("DATE,IUMASOIA", paste0("31 Jan ", year, ",1.5"))
  })
  a <- suppressMessages(boe_sonia("2010-01-01", "2015-12-31", "monthly"))
  b <- suppressMessages(boe_sonia("2001-01-01", "2024-12-31", "monthly"))
  expect_equal(a$date, as.Date("2010-01-31"))
  expect_equal(b$date, as.Date("2001-01-31"))
})

# ---- replies that are not data ----------------------------------------------

test_that("the Bank's error page is reported in its own words and not cached", {
  skip_if_not_installed("withr")
  dir <- local_boe_cache()
  local_bank_reply(bank_error_page)
  err <- expect_error(suppressMessages(boe_get("IUDBEDR", from = "2024-01-01")),
                      class = "boe_reply_error")
  expect_match(conditionMessage(err), "Access denied")
  expect_match(conditionMessage(err), "Try again later")
  expect_no_match(conditionMessage(err), "Check that the series code")
  expect_length(list.files(dir), 0L)
})

test_that("any other error page points to the series codes", {
  skip_if_not_installed("withr")
  local_boe_cache()
  local_bank_reply(sub("Access denied.", "No such series.", bank_error_page))
  expect_error(suppressMessages(boe_get(c("IUDBEDR", "NOTASERIES"),
                                        from = "2024-01-01")),
               "NOTASERIES")
})

test_that("a failed refresh leaves the cached copy where it was", {
  skip_if_not_installed("withr")
  dir <- local_boe_cache()
  local_bank_reply(c("DATE,IUDBEDR", "02 Jan 2024,5.25"))
  ask <- function(cache) {
    suppressMessages(boe_get("IUDBEDR", from = "2024-01-01",
                             to = "2024-01-02", cache = cache))
  }
  good <- ask(TRUE)
  file <- list.files(dir, full.names = TRUE)
  before <- readLines(file, warn = FALSE)

  httr2::local_mocked_responses(function(req) stop("Could not resolve host"))
  err <- expect_error(ask(FALSE), class = "boe_offline_error")
  expect_match(conditionMessage(err), "still in the cache")
  expect_equal(readLines(file, warn = FALSE), before)

  local_bank_reply("oops", status = 500L)
  expect_error(ask(FALSE), class = "boe_http_error")
  local_bank_reply(bank_error_page)
  expect_error(ask(FALSE), class = "boe_reply_error")
  expect_equal(list.files(dir, full.names = TRUE), file)
  expect_equal(as.data.frame(ask(TRUE))$value, 5.25)
})

test_that("a web page in place of a zip archive is refused", {
  html <- tempfile()
  writeLines("<html>moved</html>", html)
  expect_error(check_boe_zip(html), class = "boe_reply_error")
})

test_that("gaps, odd values and unreadable dates are not passed over in silence", {
  f <- tempfile()
  writeLines(c("DATE,AAA,BBB", "31 Jan 2024,1.5,", "29 Feb 2024,,7"), f)
  x <- parse_boe_csv(f, c("AAA", "BBB"))
  expect_equal(x$code, c("AAA", "BBB"))
  expect_equal(x$value, c(1.5, 7))
  expect_warning(parse_boe_csv(f, c("AAA", "BBB", "CCC")), "CCC")

  writeLines(c("DATE,AAA", "31 Jan 2024,1.5", "29 Feb 2024,n/a"), f)
  expect_warning(x <- parse_boe_csv(f, "AAA"), "not a number")
  expect_equal(nrow(x), 1L)

  writeLines(c("DATE,AAA", "2024-01-31,1.5"), f)
  expect_error(parse_boe_csv(f, "AAA"), "dates this package cannot read")
  writeLines("DATE,AAA", f)
  expect_error(parse_boe_csv(f, "AAA"), "No data returned")
  writeLines(character(0), f)
  expect_error(parse_boe_csv(f, "AAA"), "empty reply")
})

# ---- dates ------------------------------------------------------------------

test_that("dates are written and read in English whatever the locale", {
  skip_if_not_installed("withr")
  days <- as.Date(sprintf("2024-%02d-03", 1:12))
  text <- paste0("03/", month.abb, "/2024")
  for (loc in c("C", "de_DE.UTF-8", "it_IT.UTF-8", "fr_FR.UTF-8")) {
    ok <- suppressWarnings(withr::with_locale(
      c(LC_TIME = loc), Sys.getlocale("LC_TIME")
    ))
    if (!nzchar(ok)) next
    withr::with_locale(c(LC_TIME = loc), {
      expect_equal(format_boe_date(days), text)
      expect_equal(parse_boe_date(gsub("/", " ", text)), days)
    })
  }
})

test_that("only one date with the year first is accepted", {
  expect_equal(parse_date_arg("2024-02-01"), as.Date("2024-02-01"))
  expect_equal(parse_date_arg("2024/2/1"), as.Date("2024-02-01"))
  expect_equal(parse_date_arg(as.POSIXct("2024-02-01 12:00", tz = "UTC")),
               as.Date("2024-02-01"))
  for (bad in list("01/02/2024", "1 Feb 2024", "2024-02-30", "2024-02", 20240201,
                   NA, as.Date(NA), character(0), NULL,
                   c("2024-02-01", "2024-03-01"))) {
    expect_error(parse_date_arg(bad), "year first")
  }
  expect_null(parse_date_arg(NULL, null_ok = TRUE))
  expect_error(boe_bank_rate(from = "01/02/2024"), "from")
  expect_error(boe_bank_rate(from = "2024-02-01", to = "01/03/2024"), "to")
})

test_that("requests never start before the first date the Bank accepts", {
  skip_if_not_installed("withr")
  local_boe_cache()
  seen <- local_bank_reply(c("DATE,IUDBEDR", "02 Jan 1975,11.5"))
  expect_message(boe_get("IUDBEDR", from = "1950-01-01", to = "1975-01-02"),
                 "moved up")
  expect_no_message(boe_get("IUDBEDR", to = "1975-01-03"), message = "moved up")
  expect_match(seen$urls, "Datefrom=01/Jan/1963", fixed = TRUE)
  expect_error(boe_get("IUDBEDR", from = "1950-01-01", to = "1960-01-01"),
               "nothing before")
})

test_that("series codes are tidied, and impossible ones are refused", {
  skip_if_not_installed("withr")
  local_boe_cache()
  seen <- local_bank_reply(c("DATE,IUDBEDR", "02 Jan 2024,5.25"))
  x <- suppressMessages(boe_get(c(" iudbedr", "IUDBEDR"), from = "2024-01-02",
                                to = "2024-01-02"))
  expect_equal(nrow(x), 1L)
  expect_match(seen$urls, "SeriesCodes=IUDBEDR&", fixed = TRUE)
  expect_error(boe_get("IUDBEDR&x=1"), "letters and digits")
  expect_error(boe_get(NA_character_), "letters and digits")
})

# ---- Monetary Policy Committee ----------------------------------------------

test_that("votes recorded as a direction are kept, as dissents", {
  # The Bank's record of 6 June 1997, and of 5 February and 8 October 1998,
  # when it wrote "Increase" or "Decrease" for some members.
  blank <- rep(NA_character_, 8)
  raw <- as.data.frame(rbind(
    blank, blank,
    c(NA, NA, "Current members", "Eddie George", "Mervyn King",
      "Willem Buiter", "Past members", "Ian\r\nMcCafferty"),
    blank, blank, blank, blank, blank, blank,
    c(NA, NA, "0.0625", rep(NA, 5)),
    c(NA, "35587", "0.065", "0.065", "0.065", NA, NA, NA),
    c(NA, "35831", "0.0725", "0.0725", "Increase", "Increase", NA, NA),
    c(NA, "36076", "0.0725", "0.0725", "0.0725", "Decrease", NA, "0.075"),
    c("A note about one meeting", rep(NA, 7))
  ), stringsAsFactors = FALSE)
  v <- tidy_mpcvoting(raw)

  expect_equal(sort(unique(v$date)),
               as.Date(c("1997-06-06", "1998-02-05", "1998-10-08")))
  expect_true("Ian McCafferty" %in% v$member)
  feb <- v[v$date == as.Date("1998-02-05"), ]
  expect_equal(feb$member, c("Eddie George", "Mervyn King", "Willem Buiter"))
  expect_equal(feb$member_vote_pct, c(7.25, NA, NA))
  expect_equal(feb$dissent, c(FALSE, TRUE, TRUE))
  expect_equal(v$vote[v$date == as.Date("1997-06-06")], rep("increase", 2))

  raw[12, 5] <- "abstained"
  expect_error(tidy_mpcvoting(raw), "abstained")
})

test_that("the voting record matches the Bank's own tally for every member", {
  skip_on_cran()
  skip_if_offline()
  skip_if_not_installed("readxl")
  skip_if_not_installed("withr")
  dir <- local_boe_cache()
  v <- suppressMessages(boe_mpc_votes())

  expect_equal(sum(is.na(v$member_vote_pct)), 23L)
  feb <- v[v$date == as.Date("1998-02-05"), ]
  expect_equal(nrow(feb), 8L)
  expect_setequal(feb$member[feb$dissent],
                  c("Alan Budd", "Willem Buiter", "Charles Goodhart", "Mervyn King"))
  expect_equal(sum(v$member == "Andrew Haldane"), 68L)

  # Rows 5 to 8 of the sheet count each member's votes to raise, hold and cut.
  raw <- as.data.frame(suppressMessages(readxl::read_excel(
    file.path(dir, "mpcvoting.xlsx"), sheet = "Bank Rate Decisions",
    col_names = FALSE
  )))
  who  <- gsub("\\s+", " ", trimws(as.character(unlist(raw[3, ]))))
  cols <- which(who %in% v$member)
  tally <- table(factor(v$member, who[cols]),
                 factor(v$vote, c("increase", "maintain", "decrease")))
  for (i in 1:3) {
    expect_equal(as.vector(tally[, i]),
                 as.numeric(unlist(raw[4 + i, cols])))
  }
})

test_that("a rate change on the first day of the range is found", {
  skip_if_not_installed("withr")
  local_boe_cache()
  local_bank_reply(c("DATE,IUDBEDR", "30 Jul 2024,5.25", "31 Jul 2024,5.25",
                     "01 Aug 2024,5", "02 Aug 2024,5", "06 Nov 2024,5",
                     "07 Nov 2024,4.75", "08 Nov 2024,4.75"))
  x <- suppressMessages(boe_mpc_decisions("2024-08-01", "2024-12-31"))
  expect_equal(x$date, as.Date(c("2024-08-01", "2024-11-07")))
  expect_equal(x$prev_rate_pct, c(5.25, 5))
  expect_equal(x$change_bps, c(-25L, -25L))
  # From the next day on, that change is outside the range.
  x <- suppressMessages(boe_mpc_decisions("2024-08-02", "2024-12-31"))
  expect_equal(x$date, as.Date("2024-11-07"))
  expect_error(boe_mpc_decisions("2024-12-31", "2024-08-01"), "before")
})

# ---- yield curves -----------------------------------------------------------

curve_sheet <- function(maturities, serials = c(42000, 42030)) {
  grid <- sapply(maturities, function(m) serials / 1e4 + m)
  out <- rbind(
    rep(NA, length(maturities) + 1L), rep(NA, length(maturities) + 1L),
    c("Maturity", rep(NA, length(maturities))),
    c("years:", format(maturities, digits = 9)),
    cbind(serials, grid)
  )
  as.data.frame(out, stringsAsFactors = FALSE)
}

test_that("the 2009 to 2015 OIS sheets give both segments", {
  skip_if_not_installed("readxl")
  monthly <- curve_sheet((1:60) / 12)
  local_mocked_bindings(
    excel_sheets = function(path) c("info", "1. fwd curve", "2. spot curve"),
    read_excel = function(path, sheet, col_names) monthly,
    .package = "readxl"
  )
  short <- parse_yield_excel_one("ois.xlsx", "spot", "ois", "short")
  expect_equal(sort(unique(short$maturity_years)), (1:60) / 12)
  std <- parse_yield_excel_one("ois.xlsx", "spot", "ois", "standard")
  expect_equal(sort(unique(std$maturity_years)), seq(0.5, 5, 0.5))
})

test_that("a half-yearly sheet is not passed off as a short end", {
  skip_if_not_installed("readxl")
  half <- curve_sheet(seq(0.5, 25, 0.5))
  local_mocked_bindings(
    excel_sheets = function(path) c("info", "2. spot curve"),
    read_excel = function(path, sheet, col_names) half,
    .package = "readxl"
  )
  expect_null(parse_yield_excel_one("x.xlsx", "spot", "nominal", "short"))
  std <- parse_yield_excel_one("x.xlsx", "spot", "nominal", "standard")
  expect_equal(sort(unique(std$maturity_years)), seq(0.5, 25, 0.5))
})

test_that("maturities are whole months, so five years is 5", {
  # As printed in the Bank's short-end sheets.
  expect_identical(snap_to_months(c(0.08333333, 0.16666666, 0.24999999, 4.9999998)),
                   c(1, 2, 3, 60) / 12)
  expect_identical(snap_to_months(c(0.5, 0.52, 40)), c(0.5, 0.52, 40))
})

fake_curve <- function(from, to) {
  days <- seq(as.Date(from), as.Date(to), by = "day")
  data.frame(date = days, maturity_years = 5, rate_pct = as.numeric(days) / 1e4)
}

test_that("daily curves run on past the archive into the latest month", {
  skip_if_not_installed("readxl")
  asked <- character(0)
  local_mocked_bindings(
    download_yield_archive = function(...) list(path = "archive", url = "a"),
    extract_archive_excels = function(...) "archive",
    download_yield_zip = function(...) "latest",
    extract_yield_excel = function(...) "latest",
    parse_yield_workbooks = function(paths, ...) {
      asked <<- c(asked, paths)
      if (paths == "archive") fake_curve("2026-10-01", "2026-11-30")
      else fake_curve("2026-12-01", "2026-12-17")
    }
  )
  x <- boe_curve("nominal", from = "2026-11-20")
  expect_equal(range(x$date), as.Date(c("2026-11-20", "2026-12-17")))
  expect_equal(anyDuplicated(x$date), 0L)
  expect_equal(nrow(boe_curve("nominal", from = "2026-12-01")), 17L)

  # A range the archive covers needs no second file.
  asked <- character(0)
  x <- boe_curve("nominal", from = "2026-11-01", to = "2026-11-30")
  expect_equal(asked, "archive")
  # Nor does monthly data, or a curve the latest file does not have.
  boe_curve("nominal", frequency = "monthly")
  suppressWarnings(boe_curve("blc", from = "2026-11-20"))
  expect_equal(asked, rep("archive", 3))
})

test_that("a month missing between an old archive and the latest file is fetched", {
  skip_if_not_installed("readxl")
  fresh <- FALSE
  local_mocked_bindings(
    download_yield_archive = function(curve, frequency, cache, cache_ttl_h) {
      if (!cache) fresh <<- TRUE
      list(path = "archive", url = "a")
    },
    extract_archive_excels = function(...) "archive",
    download_yield_zip = function(...) "latest",
    extract_yield_excel = function(...) "latest",
    parse_yield_workbooks = function(paths, ...) {
      if (paths == "latest") return(fake_curve("2026-12-01", "2026-12-17"))
      fake_curve("2026-09-01", if (fresh) "2026-11-30" else "2026-10-31")
    }
  )
  x <- expect_no_warning(boe_curve("nominal", from = "2026-10-01"))
  expect_true(fresh)
  expect_equal(max(diff(as.integer(x$date))), 1)

  local_mocked_bindings(parse_yield_workbooks = function(paths, ...) {
    if (paths == "latest") fake_curve("2026-12-01", "2026-12-17")
    else fake_curve("2026-09-01", "2026-10-31")
  })
  expect_warning(boe_curve("nominal", from = "2026-10-01"), "2026-10-31")
})

test_that("an empty range says what the data cover", {
  skip_if_not_installed("readxl")
  local_mocked_bindings(
    download_yield_archive = function(...) list(path = "archive", url = "a"),
    extract_archive_excels = function(...) "archive",
    parse_yield_workbooks = function(...) fake_curve("1990-01-31", "2021-12-31")
  )
  expect_warning(x <- boe_curve("blc", from = "2023-01-01"), "2021-12-31")
  expect_equal(nrow(x), 0L)
})

# ---- Monetary Policy Report -------------------------------------------------

test_that("projections are told from past data as the Bank's shading does", {
  # November 2026 workbook: the grey cells start in 2026 Q4 for CPI and in
  # 2026 Q3 for GDP growth and unemployment.
  q <- as.Date(c("2026-04-01", "2026-07-01", "2026-10-01", "2029-10-01"))
  pub <- as.Date("2026-11-01")
  expect_equal(is_projection("cpi_inflation", q, pub), c(FALSE, FALSE, TRUE, TRUE))
  expect_equal(is_projection("bank_rate", q, pub), c(FALSE, FALSE, TRUE, TRUE))
  for (s in c("gdp_growth", "gdp_level", "unemployment")) {
    expect_equal(is_projection(s, q, pub), c(FALSE, TRUE, TRUE, TRUE))
  }
  # Over a year end: the February 2026 report and 2025 Q4.
  expect_true(is_projection("gdp_growth", as.Date("2025-10-01"),
                            as.Date("2026-02-01")))
})

test_that("a report's own row carries the month it came out", {
  d <- as.Date(c("2026-02-01", "2026-04-01", "2026-08-01"))
  expect_equal(align_release_date(d, as.Date("2026-07-01")),
               as.Date(c("2026-02-01", "2026-04-01", "2026-07-01")))
  # An earlier report's row is left alone.
  d <- as.Date(c("2025-11-01", "2026-02-01"))
  expect_equal(align_release_date(d, as.Date("2026-04-01")), d)
})

test_that("quarter labels are read with or without a space", {
  expect_equal(quarter_label_to_date(c("2024 Q1", "2024Q4", " 2025 Q2 ")),
               as.Date(c("2024-01-01", "2024-10-01", "2025-04-01")))
  expect_true(all(is.na(quarter_label_to_date(c("2024 Q5", "2024", NA)))))
})

test_that("only a missing file counts as a report that does not exist", {
  skip_if_not_installed("withr")
  skip_if_not_installed("readxl")
  local_boe_cache()
  local_bank_reply("x", status = 404L)
  expect_false(url_exists_boe("https://www.bankofengland.co.uk/x.zip"))
  expect_error(boe_mpr_forecasts(month = "november", year = 2026),
               "no MPR data archive")
  local_bank_reply("x", status = 500L)
  expect_error(boe_mpr_forecasts(month = "november", year = 2026),
               class = "boe_http_error")
  expect_error(boe_mpr_forecasts(), class = "boe_http_error")
  httr2::local_mocked_responses(function(req) stop("Could not resolve host"))
  err <- expect_error(boe_mpr_forecasts(month = "november", year = 2026),
                      class = "boe_offline_error")
  expect_match(conditionMessage(err), "internet connection")
  expect_error(boe_mpr_forecasts(), class = "boe_offline_error")
})

test_that("reports from before the databank are read from the newest one", {
  skip_on_cran()
  skip_if_offline()
  skip_if_not_installed("readxl")
  skip_if_not_installed("withr")
  local_boe_cache()
  x <- suppressMessages(boe_mpr_forecasts("cpi_inflation", month = "august",
                                          year = 2024))
  expect_equal(max(x$date), as.Date("2024-08-01"))
  expect_true(all(is.na(x$scenario)))
  own <- x[x$date == as.Date("2024-08-01") & x$projection, ]
  # Modal CPI projections in "Parameters for MPC CPI inflation projections",
  # published with the August 2024 report, to one decimal place.
  expect_equal(own$horizon[c(1, 13)], c("2024 Q3", "2027 Q3"))
  expect_equal(own$value[c(1, 5, 9, 13)], c(2.3, 2.4, 1.7, 1.5))

  expect_error(suppressMessages(
    boe_mpr_forecasts("cpi_inflation", month = "july", year = 2024)
  ), "August")
  expect_warning(
    x <- suppressMessages(boe_mpr_forecasts(c("cpi_inflation", "gdp_growth"),
                                            month = "february", year = 2005)),
    "gdp_growth"
  )
  expect_equal(unique(x$series), "cpi_inflation")
})

test_that("impossible report dates are refused", {
  skip_if_not_installed("readxl")
  expect_error(boe_mpr_forecasts(month = "february", year = 2003), "2004")
  expect_error(boe_mpr_forecasts(month = "february", year = "soon"), "single year")
  expect_error(boe_mpr_forecasts(month = c("may", "june"), year = 2025), "month")
  expect_error(boe_mpr_forecasts(year = 2025), "both")
})

# ---- catalogue --------------------------------------------------------------

test_that("an unknown category or frequency is an error that lists the real ones", {
  expect_error(boe_browse(category = "exchange rates"), "exchange_rates")
  expect_error(boe_search("rate", frequency = "weekly"), "monthly")
})

test_that("an empty reply is an error, not a crash or an empty table", {
  skip_if_not_installed("withr")
  local_bank_reply("")
  local_boe_cache()
  expect_error(
    suppressMessages(boe_get("IUDBEDR", from = "2024-01-01", to = "2024-01-31")),
    class = "boe_reply_error"
  )
})

test_that("gilt yields come in order of maturity", {
  skip_if_not_installed("withr")
  local_bank_reply(c(
    "DATE,IUDSNPY,IUDMNPY,IUDLNPY", "02 Jan 2024,3.55,3.72,4.19", "03 Jan 2024,3.56,3.76,4.23"
  ))
  local_boe_cache()
  out <- suppressMessages(boe_yield_curve(from = "2024-01-01", to = "2024-01-05"))
  expect_identical(out$maturity, rep(c("5yr", "10yr", "20yr"), 2))
  expect_identical(out$yield_pct, c(3.55, 3.72, 4.19, 3.56, 3.76, 4.23))
})

test_that("the catalogue's start dates are the first dates in the database", {
  skip_on_cran()
  skip_if_offline()
  early <- boe_series[boe_series$start_date < as.Date("2000-02-01") &
                        boe_series$category != "exchange_rates", ]
  d <- suppressMessages(boe_get(early$code, from = "1963-01-01", to = "2000-02-01"))
  d <- d[!is.na(d$value), ]
  first <- vapply(early$code, function(code) format(min(d$date[d$code == code])), "")
  expect_identical(unname(first), format(early$start_date))
})

test_that("consumer credit starts where the Bank's series do", {
  skip_on_cran()
  skip_if_offline()
  out <- suppressMessages(boe_consumer_credit(to = "1993-12-31"))
  first <- tapply(format(out$date), out$type, min)
  expect_identical(c(first[c("total", "credit_card", "other")]),
                   c(total = "1993-04-30", credit_card = "1993-03-31", other = "1993-03-31"))
})
