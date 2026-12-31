# Where the forecasts are ------------------------------------------------------
#
# Each Monetary Policy Report has a zip of its charts and data, and in it a
# workbook called the Projections Databank. The Bank redesigned it twice in 2026.
# All the names the code looks for are here, so a new design should need changes
# here only.
#
# WHEN A NEW REPORT COMES OUT, run the live tests:
#   LIVE_CHECKS=true Rscript -e 'testthat::test_local(filter = "live")'
# If they pass, there is nothing to do. If the one for boe_mpr_forecasts() fails,
# its message says what is missing. Download the zip and check, in this order:
#   1. the address of the zip (MPR_ZIP) and the name of the workbook (MPR_BOOK);
#   2. the tabs that start the two groups of sheets (MPR_GROUPS);
#   3. the names of the sheets, without their numbers (MPR_SERIES);
#   4. what the first cell of the header row says (MPR_HEADER);
#   5. whether the report has central projections: if not, add it to
#      MPR_NO_CENTRAL.
# From November 2026 the zip also has the central projections as a plain CSV file. It
# is simpler to read, and good for checking the sheets against. But it rounds Bank
# Rate to one decimal place. Its path for Bank Rate in the reports of May and August
# 2013 is not the workbook's, and is the one those reports printed: in August 2013, 0.5
# per cent throughout. The help page says so.

MPR_ZIP  <- "https://www.bankofengland.co.uk/-/media/boe/files/monetary-policy-report/{year}/{month}/mpr-{month}-{year}-charts-slides-and-data.zip"
MPR_BOOK <- "Projections Databank"

# The sheet with the central projection of each series, the one with the scenarios,
# and how many quarters its data come out after the quarter of the report.
MPR_SERIES <- utils::read.csv(row.names = 1, strip.white = TRUE, text = "
series,              central,       scenario,                late
cpi_inflation,       CPI inflation, CPI inflation,           0
gdp_growth,          GDP growth,    GDP growth,              1
gdp_level,           GDP level,     ,                        1
unemployment,        Unemployment,  Unemployment,            1
bank_rate,           Bank Rate,     ,                        0
output_gap,          ,              Output gap,              0
energy_prices,       ,              Energy prices,           0
average_earnings,    ,              Average weekly earnings, 0
world_export_prices, ,              World export prices,     0
")
# Series whose central projections the workbook has by year only. They are not read.
MPR_BY_YEAR <- c("output_gap", "energy_prices", "average_earnings")
MPR_GROUPS <- c(central = "Central projections", scenario = "Quarterly scenario")
MPR_HEADER <- c(central = "Date of publication", scenario = "Date")

MPR_FIRST_BOOK      <- as.Date("2025-11-01")  # the first report with a databank
MPR_FIRST_SCENARIOS <- as.Date("2026-04-01")  # and the first with scenario sheets
MPR_NO_CENTRAL      <- as.Date("2026-04-01")  # reports with scenarios only


#' The forecasts in the Monetary Policy Report
#'
#' What the Bank expected for inflation, growth and unemployment, and the path of Bank
#' Rate that it assumed, in every report since February 2004. Also the scenarios it has
#' published since April 2026.
#'
#' You get the projections of the report you ask for and of every report before it. The
#' central projections start in February 2004 for CPI inflation, November 2004 for Bank
#' Rate, August 2007 for GDP and August 2013 for unemployment.
#'
#' `"bank_rate"` is not the Bank's forecast of its own decisions. It is the path
#' implied by market interest rates in the days before the report, which the projections
#' take as given. August 2013 is an exception: that report assumed that Bank Rate would
#' stay at 0.5 per cent, but the Bank's workbook, and so this function, has the market
#' path. For May 2013, three quarters differ by 0.1 from the table in the report.
#'
#' Four series come as scenarios only: `"output_gap"`, `"energy_prices"`,
#' `"average_earnings"` (regular pay in the private sector) and `"world_export_prices"`.
#' For the first three the Bank's workbook also has central projections by year, which
#' this function does not read, because everything here is by quarter. Scenarios come
#' from the report you ask for, not from earlier ones. The April 2026 report had
#' scenarios and no central projection, so asking for it gives its scenarios alone. Its
#' path for Bank Rate is in the workbooks of later reports: leave out `month` and `year`
#' to get it.
#'
#' Each path starts with past data, except Bank Rate. The first report with a series has
#' none, and each later one has about a quarter more, so recent reports have many years.
#' `projection` tells them apart: it is `TRUE` from the quarter of the report on, or from one quarter earlier for GDP and
#' unemployment, whose data come out later. That is how the Bank shades its workbook.
#'
#' Reports before November 2025 have no databank of their own. Their projections are
#' read from the newest one, which keeps those of every past report as they were.
#'
#' @param series One or more of `"cpi_inflation"`, `"gdp_growth"`, `"gdp_level"`,
#'   `"unemployment"` and `"bank_rate"`, which are the default, and the four scenario
#'   series.
#' @param month,year The report, such as `month = "february", year = 2026`. The default
#'   is the latest. Reports come out four times a year, not always in the same months.
#' @param cache `TRUE` uses a saved copy if it is less than a day old. `FALSE` downloads
#'   again (about 10 MB).
#'
#' @return A data frame with one row for each report, quarter, series and scenario:
#'   \describe{
#'     \item{date}{First day of the month of the report.}
#'     \item{horizon}{The quarter, such as `"2026 Q1"`.}
#'     \item{horizon_date}{First day of the quarter.}
#'     \item{series}{The series.}
#'     \item{scenario}{Name of the scenario, or `NA` for the central projection. Some
#'       reports give the central projection again among the scenarios, as
#'       `"Memo: central projection"`.}
#'     \item{value}{Per cent, except that `gdp_level` is an index (2008 = 100) and
#'       `energy_prices` is the percentage points that energy adds to CPI inflation.
#'       Inflation, growth, earnings and export prices are changes on a year earlier.
#'       `output_gap` is per cent of potential GDP, and negative when output is below it.}
#'     \item{projection}{`TRUE` for a projection, `FALSE` for past data.}
#'   }
#'   There is a warning if the report does not have one of the series.
#'
#' @source <https://www.bankofengland.co.uk/monetary-policy-report/monetary-policy-report>
#'
#' @examplesIf requireNamespace("readxl", quietly = TRUE)
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' # What the Bank expected for inflation in its latest report
#' try({
#'   cpi <- boe_mpr_forecasts("cpi_inflation")
#'   subset(cpi, date == max(date) & projection & is.na(scenario))
#' })
#' options(op)
#' }
#' @family monetary policy
#' @export
boe_mpr_forecasts <- function(series = c("cpi_inflation", "gdp_growth", "gdp_level",
                                         "unemployment", "bank_rate"),
                              month = NULL, year = NULL, cache = TRUE) {
  series <- check_choice(series, rownames(MPR_SERIES), "series", several = TRUE)
  report <- check_report(month, year)
  check_flag(cache, "cache")
  check_readxl()

  # An early report is read from the newest workbook that has central projections.
  early  <- !is.null(report) && report < MPR_FIRST_BOOK
  source <- if (is.null(report) || early) latest_databank(cache, central = early) else databank(report, cache)
  if (is.null(report)) report <- source$report
  groups <- c(if (!source$report %in% MPR_NO_CENTRAL) "central",
              if (report >= MPR_FIRST_SCENARIOS) "scenario")

  book <- unzip_workbooks(source$path, MPR_BOOK)
  on.exit(unlink(book))
  if (length(book) != 1L) layout_error("It has more than one workbook named {.val {MPR_BOOK}}.", source$path)
  dates <- as.Date(character())
  parts <- list()
  for (s in series) for (group in groups) {
    sheet <- MPR_SERIES[s, group]
    if (!nzchar(sheet)) next
    x <- read_projections(book, sheet, group, source$report)
    dates <- unique(c(dates, x$date))
    # In an early report a series may not have started. In its own workbook every
    # report must be there.
    if (!report %in% x$date) {
      if (early) next
      layout_error("The sheet {.val {sheet}} has no projection for {month_year(report)}.", book)
    }
    x <- x[x$date <= report, ]
    x$series <- rep(s, nrow(x))
    parts <- c(parts, list(x))
  }
  out    <- do.call(rbind, parts)
  absent <- setdiff(series, out$series)
  if (length(absent) > 0L) {
    same_year <- sort(dates[format(dates, "%Y") == format(report, "%Y")])
    say <- if (is.null(out)) cli::cli_abort else cli::cli_warn
    say(c(
      "This function has no projections of {.val {absent}} for {month_year(report)}.",
      "i" = if (any(MPR_BY_YEAR %in% absent)) {
        "The Bank's workbook has projections of {.val {intersect(MPR_BY_YEAR, absent)}} by year only, and this function reads quarters."
      },
      "i" = if (report %in% MPR_NO_CENTRAL && "bank_rate" %in% absent) {
        "The path of Bank Rate in this report is in later workbooks: leave out {.arg month} and {.arg year} to get it."
      },
      "i" = if (is.null(out) && length(same_year) > 0L && !report %in% dates) {
        "The reports of that year came out in {month_year(same_year)}."
      } else {
        "See {.help boe::boe_mpr_forecasts} for when each series starts."
      }
    ))
  }

  quarter <- function(day) as.integer(format(day, "%Y")) * 4L + (as.integer(format(day, "%m")) - 1L) %/% 3L
  out$horizon_date <- as.Date(paste(substr(out$horizon, 1L, 4L), as.integer(sub(".*Q", "", out$horizon)) * 3L - 2L, 1L),
                              format = "%Y %m %d")
  out$projection   <- quarter(out$horizon_date) >= quarter(out$date) - MPR_SERIES[out$series, "late"]
  out <- out[order(out$date, out$horizon_date, out$series, out$scenario, method = "radix"),
             c("date", "horizon", "horizon_date", "series", "scenario", "value", "projection")]
  new_boe_tbl(out, source$path, function_name = "boe_mpr_forecasts",
              series_codes = stats::setNames(paste0("MPR_", toupper(unique(out$series))), unique(out$series)),
              from = min(out$date), to = max(out$date), frequency = "quarterly",
              vintage = month_year(report), databank = month_year(source$report))
}

check_report <- function(month, year) {
  if (is.null(month) && is.null(year)) return(NULL)
  number <- if (is.character(month) && length(month) == 1L) match(tolower(trimws(month)), tolower(month.name)) else NA
  if (is.na(number)) {
    cli::cli_abort("{.arg month} must be the name of a month, such as {.val february}, given with {.arg year}.", call = NULL)
  }
  whole <- if (length(year) == 1L) suppressWarnings(as.integer(year)) else NA
  if (is.na(whole) || whole < 2004L || whole > as.integer(format(Sys.Date(), "%Y"))) {
    cli::cli_abort("{.arg year} must be a year from 2004 to this one, given with {.arg month}.", call = NULL)
  }
  as.Date(sprintf("%d-%02d-01", whole, number))
}

month_year <- function(day) {
  paste(month.name[as.integer(format(day, "%m"))], format(day, "%Y"))
}

databank_name <- function(report) {
  paste0("mpr-", tolower(sub(" ", "-", month_year(report))), ".zip")
}

databank <- function(report, cache) {
  url <- gsub("{month}", tolower(month.name[as.integer(format(report, "%m"))]), MPR_ZIP, fixed = TRUE)
  url <- gsub("{year}", format(report, "%Y"), url, fixed = TRUE)
  list(report = report, path = boe_download(url, databank_name(report), 24, cache, check_zip))
}

# The Bank has no list of its reports to read, and the months vary. So this asks for
# one month after another, going back until there is a report.
latest_databank <- function(cache, central) {
  today  <- as.Date(format(Sys.Date(), "%Y-%m-01"))
  months <- seq(today, by = "-1 month", length.out = 8L)
  if (central) months <- months[!months %in% MPR_NO_CENTRAL]
  for (i in seq_along(months)) {
    found <- tryCatch(databank(months[i], cache), boe_not_there = function(e) NULL, boe_no_file = function(e) {
      saved <- months[file.exists(file.path(boe_cache_dir(), databank_name(months)))]
      if (!cache || length(saved) == 0L) stop(e)
      cli::cli_warn(c("This is the {month_year(saved[1])} report, the newest saved copy. There may be a later one.",
                      "x" = "{conditionMessage(e)}"))
      list(report = saved[1L], path = file.path(boe_cache_dir(), databank_name(saved[1L])))
    })
    if (!is.null(found)) return(found)
  }
  cli::cli_abort(c(
    "There is no Monetary Policy Report at the usual address for any of the last 8 months.",
    "i" = "The Bank may have moved them. Please report it at {.url {BOE_ISSUES}}."
  ), class = "boe_no_file", call = NULL)
}

# One sheet as rows of date, horizon, scenario and value. Central projections have
# the reports down the side and quarters across the top. Scenarios have quarters down
# the side and the scenarios across the top.
read_projections <- function(path, sheet, group, report) {
  x    <- read_sheet(path, find_sheet(path, sheet, after = MPR_GROUPS[[group]]))
  top  <- find_row(x, MPR_HEADER[[group]], path)
  rows <- seq_len(nrow(x)) > top
  side <- rep(x[rows, 1L], times = ncol(x) - 1L)
  head <- rep(x[top, -1L], each = sum(rows))
  out  <- if (group == "central") {
    data.frame(date = report_date(side, report), horizon = head, scenario = NA_character_)
  } else {
    data.frame(date = rep(report, length(side)), horizon = side, scenario = head)
  }
  out$value <- c(x[rows, -1L])
  out <- out[grepl("^[0-9]{4} ?Q[1-4]$", out$horizon) & !is.na(out$value), ]
  if (nrow(out) == 0L || anyNA(out$date) || (group == "scenario" && anyNA(out$scenario))) {
    layout_error("The sheet {.val {sheet}} should have quarters such as {.val 2026 Q1}, and a name for every projection.", path)
  }
  out$value <- as_number(out$value, path)
  out[!is.na(out$value), ]
}

# The first day of a report's month, from an Excel date or from text such as
# "November 2022 (e) (f)". The July 2026 workbook dates its own report in August, so
# a last date within 45 days of the report counts as the report's own.
report_date <- function(x, report) {
  words <- strsplit(ifelse(is.na(x), "", x), " ", fixed = TRUE)
  text  <- as.Date(vapply(words, function(w) paste(w[2L], match(w[1L], month.name), 1L), ""), format = "%Y %m %d")
  day   <- excel_date(x)
  day[is.na(day)] <- text[is.na(day)]
  day   <- as.Date(format(day, "%Y-%m-01"))
  own   <- !is.na(day) & day == max(day, na.rm = TRUE) & abs(day - report) < 45
  day[own] <- report
  day
}
