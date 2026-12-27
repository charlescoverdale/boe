# utils.R: internal helpers for BoE API access + caching

BOE_API <- "https://www.bankofengland.co.uk/boeapps/database/_iadb-fromshowcolumns.asp"

# The Bank's database refuses any request that starts before this date.
BOE_FIRST_DATE <- as.Date("1963-01-01")

#' Fetch series from the Bank of England Interactive Statistical Database
#'
#' @param series_codes Character vector of BoE series codes.
#' @param from Date or character. Start date (inclusive).
#' @param to Date or character. End date (inclusive). Defaults to today.
#' @param cache Logical. Use cached response if available?
#' @return A data frame with columns: date, code, value.
#' @noRd
boe_fetch <- function(series_codes, from, to = Sys.Date(), cache = TRUE) {
  from <- parse_date_arg(from, "from")
  to   <- parse_date_arg(to, "to")
  if (from > to) {
    cli::cli_abort("{.arg from} ({.val {from}}) must be before {.arg to} ({.val {to}}).")
  }
  if (to < BOE_FIRST_DATE) {
    cli::cli_abort("The Bank's database holds nothing before {.val {BOE_FIRST_DATE}}.")
  }
  if (from < BOE_FIRST_DATE) {
    cli::cli_inform(c(
      "i" = "The Bank's database starts on {.val {BOE_FIRST_DATE}}, so {.arg from} was moved up to it."
    ))
    from <- BOE_FIRST_DATE
  }

  series_codes <- unique(unname(series_codes))
  url <- paste0(
    BOE_API,
    "?csv.x=yes",
    "&Datefrom=", format_boe_date(from),
    "&Dateto=", format_boe_date(to),
    "&SeriesCodes=", paste(series_codes, collapse = ","),
    "&UsingCodes=Y",
    "&CSVF=TN"
  )

  path <- download_cached_boe(url, cache = cache, series_codes = series_codes)
  parse_boe_csv(path, series_codes)
}

#' Format a date for the BoE API (DD/Mon/YYYY)
#'
#' The Bank wants English month names, so they come from `month.abb` and not
#' from `format()`, which follows the user's locale.
#' @noRd
format_boe_date <- function(x) {
  x <- as.POSIXlt(as.Date(x))
  sprintf("%02d/%s/%04d", x$mday, month.abb[x$mon + 1L], x$year + 1900L)
}

#' Read the Bank's "02 Jan 1975" dates in any locale
#' @noRd
parse_boe_date <- function(x) {
  m   <- regmatches(x, regexec("^\\s*(\\d{1,2})[ /-]([A-Za-z]{3})[ /-](\\d{4})\\s*$", x))
  iso <- vapply(m, function(p) {
    mon <- if (length(p) == 4L) match(tolower(p[3L]), tolower(month.abb)) else NA
    if (is.na(mon)) return(NA_character_)
    sprintf("%s-%02d-%02d", p[4L], mon, as.integer(p[2L]))
  }, character(1L))
  as.Date(iso, format = "%Y-%m-%d")
}

#' Stop unless a downloaded file is the database's CSV
#'
#' The Bank answers a bad request with an HTML page and a normal status, so
#' the reply is read before it is cached or parsed. Its own words are passed
#' on: "Access denied" is not a fault in the series codes.
#' @noRd
check_boe_csv <- function(path, series_codes) {
  lines <- readLines(path, warn = FALSE)
  lines <- lines[nzchar(trimws(lines))]
  if (length(lines) == 0L) {
    cli::cli_abort("The Bank of England sent an empty reply for {.val {series_codes}}.",
                   class = "boe_reply_error", call = NULL)
  }
  if (grepl("^\\W*DATE\\b", lines[[1L]], useBytes = TRUE)) return(invisible(path))

  reason <- boe_error_reason(lines)
  denied <- grepl("denied|unavailable|maintenance", reason, ignore.case = TRUE)
  cli::cli_abort(c(
    "The Bank of England did not return data.",
    "x" = if (nzchar(reason)) "Its database replied: {reason}",
    "i" = if (denied) {
      "The database is refusing requests at the moment. Try again later."
    } else {
      "Check that the series code{?s} {.val {series_codes}} {?is/are} valid. One bad code stops the whole request."
    }
  ), class = "boe_reply_error", call = NULL)
}

#' The message on the Bank's HTML error page, or "" if there is none
#' @noRd
boe_error_reason <- function(lines) {
  txt <- paste(lines, collapse = " ")
  txt <- gsub("<(script|style)[^>]*>.*?</\\1>", " ", txt, perl = TRUE,
              ignore.case = TRUE)
  txt <- gsub("<[^>]+>", "\n", txt)
  txt <- trimws(strsplit(txt, "\n", fixed = TRUE)[[1L]])
  txt <- txt[nzchar(txt)]
  # The page repeats the word "Error": in its title, then above the message.
  at <- which(txt == "Error")
  if (length(at) == 0L || max(at) == length(txt)) return("")
  substr(txt[[max(at) + 1L]], 1L, 200L)
}

#' Parse BoE CSV response into a tidy data frame
#' @noRd
parse_boe_csv <- function(path, expected_codes) {
  check_boe_csv(path, expected_codes)
  lines <- readLines(path, warn = FALSE)
  lines <- lines[nzchar(trimws(lines))]
  raw   <- if (length(lines) > 1L) {
    utils::read.csv(text = lines, stringsAsFactors = FALSE, check.names = FALSE,
                    colClasses = "character")
  }
  if (is.null(raw) || nrow(raw) == 0L) {
    cli::cli_abort("No data returned for series: {.val {expected_codes}}")
  }

  # First column is DATE; remaining columns are series codes
  dates <- parse_boe_date(raw[[1L]])
  if (anyNA(dates)) {
    cli::cli_abort(c(
      "The Bank of England's reply has dates this package cannot read.",
      "x" = "For example: {.val {utils::head(raw[[1L]][is.na(dates)], 3)}}"
    ))
  }

  code_cols <- names(raw)[-1L]
  unread    <- 0L
  results <- lapply(code_cols, function(col) {
    txt  <- trimws(raw[[col]])
    vals <- suppressWarnings(as.numeric(txt))
    unread <<- unread + sum(is.na(vals) & !is.na(txt) & nzchar(txt))
    data.frame(
      date  = dates,
      code  = rep(col, length(dates)),
      value = vals,
      stringsAsFactors = FALSE
    )
  })
  if (unread > 0L) {
    cli::cli_warn("{unread} value{?s} from the Bank of England {?is/are} not a number and {?was/were} left out.")
  }

  out <- do.call(rbind, results)
  # Mixed-frequency requests leave gaps where a series has no observation.
  out <- out[!is.na(out$value), ]
  rownames(out) <- NULL

  absent <- setdiff(toupper(expected_codes), toupper(unique(out$code)))
  if (nrow(out) == 0L) {
    cli::cli_abort("No data returned for series: {.val {expected_codes}}")
  }
  if (length(absent) > 0L) {
    cli::cli_warn("The Bank of England has no data in this date range for {.val {absent}}.")
  }
  out
}

#' Get the cache directory, respecting the boe.cache_dir option
#' @noRd
boe_cache_dir <- function() {
  getOption("boe.cache_dir", default = tools::R_user_dir("boe", "cache"))
}

#' Download a URL with local caching
#'
#' Cached responses expire after `boe.cache_ttl_h` hours (default 720,
#' i.e. 30 days) so that BoE revisions eventually reach queries pinned
#' to a fixed date range. Queries whose `to` date is today produce a new
#' URL (and so a fresh download) each day regardless of the TTL. Set
#' `options(boe.cache_ttl_h = Inf)` to keep cached files indefinitely,
#' e.g. to freeze inputs for a reproducible run.
#' @noRd
download_cached_boe <- function(url, cache = TRUE, series_codes = character(0)) {
  cache_dir  <- boe_cache_dir()
  cache_file <- file.path(cache_dir, paste0("iadb-", digest_url_boe(url), ".csv"))
  ttl_h      <- getOption("boe.cache_ttl_h", default = 720)

  if (cache && file.exists(cache_file)) {
    age_h <- as.numeric(difftime(Sys.time(),
                                 file.info(cache_file)$mtime,
                                 units = "hours"))
    if (age_h < ttl_h) {
      cli::cli_progress_step("Using cached data")
      return(cache_file)
    }
  }

  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
  cli::cli_progress_step("Downloading from Bank of England")

  boe_perform_download(url, cache_file, timeout = 60, throttle = TRUE,
                       check = function(p) check_boe_csv(p, series_codes))

  cache_file
}

#' Perform a download to `path`, reporting failures informatively
#'
#' The single request path for every file download in the package. An HTTP
#' error status (e.g. 404 after an upstream move) is reported with its status
#' code and URL; only genuine transport failures (DNS, refused connection,
#' timeout) get the "check your internet connection" hint.
#'
#' The file is written beside `path` and moved into place once `check` has
#' passed, so a failed download, or an error page sent with a normal status,
#' never replaces or removes a good copy that is already there.
#' @noRd
boe_perform_download <- function(url, path, timeout = 60, throttle = FALSE,
                                 offline_hint = "Check your internet connection.",
                                 check = NULL) {
  part <- paste0(path, ".part")
  on.exit(unlink(part), add = TRUE)
  kept <- if (file.exists(path)) {
    sprintf("The copy downloaded on %s is still in the cache.",
            format(as.Date(file.info(path)$mtime)))
  }

  req <- httr2::request(url) |>
    httr2::req_user_agent("boe R package (https://github.com/charlescoverdale/boe)")
  # Five requests in ten seconds. `rate =` alone would let the first 30 go at once.
  if (throttle) req <- httr2::req_throttle(req, capacity = 5, fill_time_s = 10)
  req <- req |>
    httr2::req_retry(
      max_tries    = 3,
      is_transient = boe_worth_a_wait
    ) |>
    httr2::req_timeout(timeout) |>
    httr2::req_error(is_error = function(resp) FALSE)

  resp <- tryCatch(
    httr2::req_perform(req, path = part),
    error = function(e) {
      cli::cli_abort(c(
        "Download failed for {.url {url}}.",
        "i" = offline_hint,
        "i" = kept,
        "x" = conditionMessage(e)
      ), class = "boe_offline_error", call = NULL)
    }
  )

  status <- httr2::resp_status(resp)
  if (status >= 400L) {
    cli::cli_abort(c(
      "Bank of England server returned HTTP {status} {httr2::resp_status_desc(resp)}.",
      "i" = "URL: {.url {url}}",
      "i" = if (status == 404L) "The file may have moved or been withdrawn upstream.",
      "i" = kept
    ), class = "boe_http_error", call = NULL)
  }

  if (!file.exists(part)) {
    writeBin(if (httr2::resp_has_body(resp)) httr2::resp_body_raw(resp) else raw(0), part)
  }
  if (!is.null(check)) check(part)
  if (!file.rename(part, path)) {
    cli::cli_abort("Could not write to {.file {path}}.", call = NULL)
  }

  invisible(path)
}

#' Is a refusal worth waiting out?
#'
#' httr2 sleeps for as long as the server asks, which can be an hour. A wait of
#' over 20 seconds is reported instead.
#' @noRd
boe_worth_a_wait <- function(resp) {
  wait <- httr2::resp_retry_after(resp)
  httr2::resp_status(resp) %in% c(429L, 503L) && (is.na(wait) || wait <= 20)
}

#' Stop unless a downloaded file is a zip archive
#'
#' Excel workbooks are zip archives too. Both start with the bytes "PK".
#' @noRd
check_boe_zip <- function(path) {
  if (!identical(readBin(path, "raw", 2L), charToRaw("PK"))) {
    cli::cli_abort(c(
      "The Bank of England sent a web page instead of the data file.",
      "i" = "The file may have moved. Try again later."
    ), class = "boe_reply_error", call = NULL)
  }
  invisible(path)
}

#' Cache file name for a URL: the MD5 of the whole address
#' @noRd
digest_url_boe <- function(url) {
  tmp <- tempfile()
  on.exit(unlink(tmp), add = TRUE)
  writeBin(charToRaw(enc2utf8(url)), tmp)
  unname(tools::md5sum(tmp))
}

#' Validate and parse date arguments
#'
#' Text dates must put the year first. `as.Date("01/02/2024")` is the first of
#' February in the year 1, which the Bank then reads as something else again.
#' @noRd
parse_date_arg <- function(x, arg_name = "from", null_ok = FALSE) {
  if (is.null(x) && null_ok) return(NULL)
  ok <- length(x) == 1L && !is.na(x)
  if (ok) {
    x <- if (inherits(x, c("Date", "POSIXt"))) {
      as.Date(x)
    } else if (is.character(x) &&
               grepl("^\\d{4}([-/])\\d{1,2}\\1\\d{1,2}$", trimws(x))) {
      as.Date(gsub("/", "-", trimws(x), fixed = TRUE), format = "%Y-%m-%d")
    } else {
      as.Date(NA)
    }
    ok <- !is.na(x)
  }
  if (!ok) {
    cli::cli_abort(
      "{.arg {arg_name}} must be a single valid date, year first (e.g. {.val 2020-01-31}).",
      call = NULL
    )
  }
  x
}
