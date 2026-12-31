BOE_DATABASE <- "https://www.bankofengland.co.uk/boeapps/database/_iadb-fromshowcolumns.asp"

# The database refuses any request that starts before this date.
BOE_FIRST_DATE <- as.Date("1963-01-01")

#' Get any series from the Bank of England's database
#'
#' Give one or more series codes and get their values. [boe_series] has the codes behind
#' the other functions. Find any other in the
#' [Interactive Statistical Database](https://www.bankofengland.co.uk/boeapps/database/).
#'
#' On some days the database repeats the bond yields of an earlier day. [boe_series] says
#' which.
#'
#' Each answer is saved and used again for 30 days, or for the number of hours
#' in `options(boe.cache_ttl_h = )`. If `to` is in the last 180 days or later, the copy
#' is used for a day, because new figures may still come out for that range.
#'
#' @param series_codes One or more series codes, such as `"IUDBEDR"`. At most 300.
#' @param from,to First and last date, as a `Date` or as text with the year first
#'   (`"2020-01-31"`). The database starts on 1 January 1963.
#' @param cache `TRUE` uses a saved copy if there is a recent one. `FALSE`
#'   downloads again.
#'
#' @return A data frame with one row for each series and date:
#'   \describe{
#'     \item{date}{Date.}
#'     \item{code}{The series code.}
#'     \item{value}{The value, in the units of the series.}
#'   }
#'   It has no rows, and there is a warning, if the Bank has no data in the range.
#'   Printing shows a line on where the data came from.
#'
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#'
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' # Bank Rate and SONIA side by side
#' try(boe_get(c("IUDBEDR", "IUDSOIA"), from = "2024-01-02", to = "2024-01-05"))
#' options(op)
#' }
#' @seealso [boe_series] for the codes behind the other functions.
#' @export
boe_get <- function(series_codes, from = "1963-01-01", to = Sys.Date(), cache = TRUE) {
  codes <- if (is.character(series_codes)) unique(toupper(trimws(series_codes)))
  if (length(codes) == 0L || length(codes) > 300L || !all(grepl("^[A-Z0-9]+$", codes))) {
    cli::cli_abort(c(
      "{.arg series_codes} must be 1 to 300 codes made of letters and digits, such as {.val IUDBEDR}.",
      "x" = if (length(series_codes) > 0L) "You gave {.val {series_codes}}."
    ), call = NULL)
  }
  from <- check_date(from, "from")
  to   <- check_date(to, "to")
  check_order(from, to)
  check_flag(cache, "cache")
  if (to < BOE_FIRST_DATE || from > Sys.Date()) {
    cli::cli_abort("The Bank's database runs from {BOE_FIRST_DATE} to today, and has nothing from {from} to {to}.",
                   call = NULL)
  }
  if (from < BOE_FIRST_DATE) {
    cli::cli_inform("The Bank's database starts on {BOE_FIRST_DATE}, so {.arg from} was moved up to it.")
    from <- BOE_FIRST_DATE
  }

  url <- paste0(
    BOE_DATABASE, "?csv.x=yes&UsingCodes=Y&CSVF=TN",
    "&Datefrom=", database_date(from), "&Dateto=", database_date(to),
    "&SeriesCodes=", paste(codes, collapse = ",")
  )
  # Some quarterly figures come out three months late, and a copy lasts at most a month
  settled <- to < Sys.Date() - 180
  path <- boe_download(url, paste0("iadb-", md5(url), ".csv"),
                       max_age_h = getOption("boe.cache_ttl_h", default = if (settled) 720 else 24),
                       cache = cache, check = check_csv)
  out  <- read_csv(path)

  empty <- setdiff(codes, out$code)
  if (length(empty) > 0L) {
    cli::cli_warn("The Bank of England has no data from {from} to {to} for {.val {empty}}.")
  }
  new_boe_tbl(out, path, function_name = "boe_get",
              series_codes = stats::setNames(codes, codes), from = from, to = to)
}

# "02/Jan/2024". Month names come from R's own list, not from format(), which
# follows the language of the computer.
database_date <- function(day) {
  day <- as.POSIXlt(day)
  sprintf("%02d/%s/%04d", day$mday, month.abb[day$mon + 1L], day$year + 1900L)
}

md5 <- function(text) {
  file <- tempfile()
  on.exit(unlink(file))
  writeBin(charToRaw(text), file)
  unname(tools::md5sum(file))
}

# The database answers a bad request with a web page and an ordinary status. The
# page says "Error" and then why, which is passed on.
check_csv <- function(path) {
  lines <- trimws(readLines(path, warn = FALSE))
  lines <- lines[nzchar(lines)]
  if (length(lines) == 0L) no_file("the Bank sent an empty reply", "Try again later.")
  if (grepl("^\\W*DATE\\b", lines[[1L]], useBytes = TRUE)) return(invisible())
  text <- gsub("(?s)<(script|style).*?</\\1>|<[^>]+>", "\n", paste(lines, collapse = "\n"), perl = TRUE)
  text <- trimws(strsplit(text, "\n", fixed = TRUE)[[1L]])
  text <- text[nzchar(text)]
  why  <- text[max(0L, which(text == "Error")) + 1L]
  if (!"Error" %in% text || is.na(why)) why <- "a web page in place of data"
  why  <- substr(why, 1L, 200L)
  no_file("the Bank replied: {why}", if (grepl("series code", why)) {
    "Check the series codes. One wrong code stops the whole request."
  } else {
    "Try again later."
  })
}

# One column for each series becomes one row for each series and date.
read_csv <- function(path) {
  raw  <- utils::read.csv(text = readLines(path, warn = FALSE), colClasses = "character",
                          check.names = FALSE, strip.white = TRUE)
  text <- raw[[1L]]
  day  <- as.Date(paste(substr(text, 8L, 11L), match(substr(text, 4L, 6L), month.abb), substr(text, 1L, 2L)),
                  format = "%Y %m %d")
  if (anyNA(day)) {
    layout_error("It has dates that are not like {.val 02 Jan 2024}: {.val {utils::head(text[is.na(day)], 3L)}}.", path)
  }
  text   <- unlist(raw[-1L], use.names = FALSE)
  value  <- suppressWarnings(as.numeric(text))
  unread <- sum(is.na(value) & !is.na(text) & nzchar(text))
  if (unread > 0L) {
    cli::cli_warn("{unread} value{?s} from the Bank of England {?is/are} not a number and {?was/were} left out.")
  }
  out <- data.frame(date  = rep(day, times = ncol(raw) - 1L),
                    code  = rep(names(raw)[-1L], each = nrow(raw)),
                    value = value)
  # Series with different dates leave gaps when they are fetched together.
  out <- out[!is.na(out$value), ]
  rownames(out) <- NULL
  out
}
