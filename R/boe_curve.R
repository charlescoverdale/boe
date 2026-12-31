# Where the yield curves are ---------------------------------------------------
#
# https://www.bankofengland.co.uk/statistics/yield-curves
#
# Each curve has one zip of daily and one of month-end data, with a workbook for
# each period. They are replaced early in each month. YIELD_LATEST has the
# current month of every curve but blc, and is replaced each working day.
#
# If the live test for boe_curve() fails, open the page above and compare the
# addresses of the zips, then the names of the workbooks and sheets, with what
# follows. All the names the code looks for are here.

YIELD_FOLDER <- "https://www.bankofengland.co.uk/-/media/boe/files/statistics/yield-curves/"
YIELD_LATEST <- "latest-yield-curve-data.zip"
YIELD_FILES  <- utils::read.csv(row.names = 1, strip.white = TRUE, text = "
curve,     workbook,      daily,                   monthly
nominal,   GLC Nominal,   glcnominalddata.zip,     glcnominalmonthedata.zip
real,      GLC Real,      glcrealddata.zip,        glcrealmonthedata.zip
inflation, GLC Inflation, glcinflationddata.zip,   glcinflationmonthedata.zip
ois,       OIS,           oisddata.zip,            oismonthedata.zip
blc,       BLC Nominal,   blcnomddata.zip,         blcnominalmonthedata.zip
")

# How the names of the sheets end. Early workbooks put the curve in front:
# "4. nominal spot curve".
YIELD_SHEETS <- c(
  "spot standard"    = "spot curve", "spot short"    = "spot, short end",
  "forward standard" = "fwd curve",  "forward short" = "fwds, short end"
)
YIELD_HEADER <- "years:"  # starts the row of maturities, with the dates below it

# This workbook has two sheets, not four. They have the standard names and hold
# the short end: monthly steps to five years, and nothing longer.
YIELD_OIS_EARLY <- "2009 to 2015"


#' The Bank of England's yield curves
#'
#' Interest rates at every maturity, from the curves the Bank fits each working day
#' to the prices of government bonds and interest rate swaps, with the method of
#' Anderson and Sleath (2001).
#'
#' With no dates you get the current month so far, which is a small download. With
#' `from`, `to` or `frequency = "monthly"` you get the whole history, which for daily
#' data is up to 40 MB to download the first time.
#'
#' | `curve` | What it is | From |
#' |---|---|---|
#' | `"nominal"` | Government bonds (gilts) | 1979, or 1970 for month-ends |
#' | `"real"` | Index-linked gilts: the return above inflation | 1985 |
#' | `"inflation"` | The gap between the two: the inflation that markets price in | 1985 |
#' | `"ois"` | Overnight index swaps: the path of SONIA that markets price in | 2009 |
#' | `"blc"` | Borrowing by commercial banks | 1990 to 2021 |
#'
#' The Bank fits the short end of each curve separately. `segment = "short"` gives
#' it in steps of one month up to five years. For `"ois"` it starts at one month, and
#' for `"blc"` nearly always at one or two. For bonds the start changes from day to day,
#' with the shortest bond that has a price: from one month to 14 for `"nominal"`, and
#' from two years to a little over four for `"real"` and `"inflation"`.
#' `segment = "standard"` has steps of half a year, up to 25 or 40 years. For `"ois"` it
#' stops at five years before 2016.
#'
#' Rates are continuously compounded. A spot rate is the average from today to that
#' maturity, and a forward rate is the rate at that point. So the average rate
#' between years `a` and `b` is `(b * spot_b - a * spot_a) / (b - a)`, from spot
#' rates.
#'
#' Be careful with long maturities in the 1970s. At the end of December 1974 the Bank's
#' nominal forward rate climbs from 21 per cent at ten years to 37 at 24.
#'
#' From the curve for 18 December 2026 the Bank uses prices from other suppliers. The
#' method is the same, and in its tests the nominal and OIS curves moved by 0.5 to 2
#' basis points on average. It publishes no curves over Christmas and New Year, and
#' adds the missing days in January.
#'
#' Index-linked gilts pay the Retail Prices Index, so `"real"` and `"inflation"` are
#' about RPI inflation, not CPI. In February 2030 the RPI is due to take on the methods
#' and data of the CPIH, so maturities on either side of that date are about different
#' measures. The Bank says that this is likely to affect the curve around that point.
#'
#' @param curve One of the names in the table.
#' @param measure `"spot"` or `"forward"`.
#' @param segment `"standard"` or `"short"`.
#' @param frequency `"daily"`, or `"monthly"` for the end of each month. The Bank dates
#'   these by the last day of the month until May 2024, even at a weekend, and by the last
#'   working day since. So use the month, not the date, to match them with daily figures.
#' @param from,to First and last date, as a `Date` or as text with the year first
#'   (`"2020-01-31"`), or `NULL`.
#' @param cache `TRUE` uses a saved copy if there is a recent one. `FALSE` downloads
#'   again.
#' @param cache_ttl_h How many hours a saved copy counts as recent. `NULL` means 24
#'   for the current month and 720 (30 days) for the history.
#'
#' @return A data frame with one row for each date and maturity: `date`,
#'   `maturity_years` (a whole number of months divided by 12) and `rate_pct` (per
#'   cent). It has no rows, and there is a warning, if there is no curve in the range.
#'
#' @references
#' Anderson, N. and Sleath, J. (2001). New estimates of the UK real and nominal yield
#' curves. Bank of England Working Paper 126.
#' <https://www.bankofengland.co.uk/working-paper/2001/new-estimates-of-the-uk-real-and-nominal-yield-curves>
#'
#' @source <https://www.bankofengland.co.uk/statistics/yield-curves>
#'
#' @examplesIf requireNamespace("readxl", quietly = TRUE)
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' # The path of the overnight rate that markets price in, month by month
#' try(head(boe_curve("ois", "forward", "short")))
#' options(op)
#' }
#' @family interest rates
#' @export
boe_curve <- function(curve = c("nominal", "real", "inflation", "ois", "blc"),
                      measure = c("spot", "forward"),
                      segment = c("standard", "short"),
                      frequency = c("daily", "monthly"),
                      from = NULL, to = NULL, cache = TRUE, cache_ttl_h = NULL) {
  curve     <- check_choice(curve, c("nominal", "real", "inflation", "ois", "blc"), "curve")
  measure   <- check_choice(measure, c("spot", "forward"), "measure")
  segment   <- check_choice(segment, c("standard", "short"), "segment")
  frequency <- check_choice(frequency, c("daily", "monthly"), "frequency")
  if (!is.null(from)) from <- check_date(from, "from")
  if (!is.null(to))   to   <- check_date(to, "to")
  if (!is.null(from) && !is.null(to)) check_order(from, to)
  check_flag(cache, "cache")
  if (!is.null(cache_ttl_h)) check_number(cache_ttl_h, "cache_ttl_h")
  check_readxl()

  paths <- urls <- character()
  read <- function(file, name, max_age_h) {
    url    <- paste0(YIELD_FOLDER, file)
    path   <- boe_download(url, name, max_age_h, cache, check_zip)
    urls  <<- union(urls, url)
    paths <<- union(paths, path)
    read_curve(path, YIELD_FILES[curve, "workbook"], measure, segment)
  }
  history <- function(max_age_h) {
    read(YIELD_FILES[curve, frequency], sprintf("yield-archive-%s-%s.zip", curve, frequency), max_age_h)
  }
  current <- function() {
    read(YIELD_LATEST, "yield-curve-latest.zip", if (is.null(cache_ttl_h)) 24 else cache_ttl_h)
  }

  if (curve != "blc" && frequency == "daily" && is.null(from) && is.null(to)) {
    out <- current()
  } else {
    out <- history(if (is.null(cache_ttl_h)) 720 else cache_ttl_h)
    # The history stops at a month-end. The days since are in the current month.
    if (curve != "blc" && frequency == "daily" && (is.null(to) || to > max(out$date))) {
      recent <- current()
      behind <- function() min(recent$date) - max(out$date) > 7
      if (behind() && cache) out <- history(0)  # saved before the last month ended
      if (behind()) {
        cli::cli_warn("The Bank has not published the {curve} curve between {max(out$date)} and {min(recent$date)} yet.")
      }
      out <- rbind(out, recent[recent$date > max(out$date), ])
    }
  }

  span <- range(out$date)
  if (!is.null(from)) out <- out[out$date >= from, ]
  if (!is.null(to))   out <- out[out$date <= to, ]
  if (nrow(out) == 0L) {
    cli::cli_warn("There is no {curve} curve in these dates. The Bank's {frequency} data run from {span[1]} to {span[2]}.")
  } else {
    from <- min(out$date)
    to   <- max(out$date)
  }
  new_boe_tbl(out, paths, function_name = "boe_curve",
              series_codes = toupper(paste0("AS_", curve, "_", measure, if (segment == "short") "_SHORT")),
              from = from, to = to, frequency = frequency, segment = segment, source_url = urls)
}

# One curve from every workbook in a zip, in order of date and maturity.
read_curve <- function(zip, workbook, measure, segment) {
  books <- unzip_workbooks(zip, workbook)
  on.exit(unlink(books))
  parts <- lapply(books, function(path) {
    in_book <- if (grepl(YIELD_OIS_EARLY, path, fixed = TRUE) && workbook == "OIS") "standard" else segment
    sheet   <- find_sheet(path, YIELD_SHEETS[[paste(measure, in_book)]], same = endsWith)
    read_curve_sheet(read_sheet(path, sheet), path)
  })
  out <- do.call(rbind, parts)
  if (segment == "standard") out <- out[out$maturity_years %% 0.5 == 0, ]
  out <- out[order(out$date, out$maturity_years), ]
  if (nrow(out) == 0L || anyDuplicated(out[c("date", "maturity_years")])) {
    layout_error("Its workbooks have no rates, or two for the same day.", zip)
  }
  out
}

# Dates down the side, maturities across the top.
read_curve_sheet <- function(x, path) {
  top   <- find_row(x, YIELD_HEADER, path)
  years <- as_number(x[top, -1L], path)
  day   <- excel_date(x[, 1L])
  # Rows without a date are left out. Most are blank. In December 2026 the inflation
  # sheets had one with the date "#VALUE!" and the rates of 22 March 2024.
  rows  <- which(seq_along(day) > top & !is.na(day))
  out   <- data.frame(
    date           = rep(day[rows], times = length(years)),
    # The sheets add up a rounded twelfth, so five years is given as 4.9999998.
    maturity_years = rep(round(years * 12) / 12, each = length(rows)),
    rate_pct       = as_number(c(x[rows, -1L]), path)
  )
  out[!is.na(out$rate_pct), ]
}
