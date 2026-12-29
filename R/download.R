# Everything that fetches, saves or opens a file from the Bank of England.

BOE_ISSUES <- "https://github.com/charlescoverdale/boe/issues"

boe_cache_dir <- function() {
  getOption("boe.cache_dir", default = tools::R_user_dir("boe", "cache"))
}

# Fetch `url` and return the path of the saved copy.
#
# `file` is the name of the copy, which is used again until it is `max_age_h`
# hours old. `check` looks at a new download and stops if it is not the kind of
# file expected: the Bank sends its error pages with an ordinary status. A new
# file replaces the old one only when it is complete and has passed the check.
# If there is no new file, an old copy is used with a warning.
boe_download <- function(url, file, max_age_h, cache, check) {
  path  <- file.path(boe_cache_dir(), file)
  saved <- file.exists(path)
  day   <- if (saved) format(file.mtime(path), "%Y-%m-%d")
  if (cache && saved &&
      difftime(Sys.time(), file.mtime(path), units = "hours") < max_age_h) {
    cli::cli_inform("Using the copy saved on {day}.")
    return(path)
  }

  cli::cli_inform("Downloading from the Bank of England.")
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  part <- paste0(path, ".part")
  on.exit(unlink(part))
  problem <- tryCatch({
    boe_request(url, part)
    check(part)
    if (!file.rename(part, path)) {
      no_file("could not write to the folder {boe_cache_dir()}",
              "Choose another with options(boe.cache_dir = ).")
    }
    NULL
  }, boe_no_file = identity)
  if (is.null(problem)) return(path)

  reason <- conditionMessage(problem)
  if (cache && saved) {
    cli::cli_warn(c(
      "No new file from the Bank of England, so this is the copy saved on {day}.",
      "x" = "{reason}", "i" = "Address: {.url {url}}"
    ))
    return(path)
  }
  cli::cli_abort(c(
    "Could not get this from the Bank of England: {.url {url}}",
    "x" = "{reason}", "i" = "{problem$advice}",
    "i" = if (saved) "There is a copy saved on {day}: use it with {.code cache = TRUE}."
  ), class = setdiff(class(problem), c("rlang_error", "error", "condition")), call = NULL)
}

# Stop inside boe_download(), with the reason and what to do about it.
no_file <- function(reason, advice, class = NULL, .envir = parent.frame()) {
  rlang::abort(cli::format_inline(reason, .envir = .envir), advice = advice,
               class = c(class, "boe_no_file"), call = NULL)
}

# One request: at most five in ten seconds, three tries, no wait of over 20
# seconds between them.
boe_request <- function(url, path) {
  resp <- tryCatch(
    httr2::request(url) |>
      httr2::req_user_agent("boe R package (https://github.com/charlescoverdale/boe)") |>
      httr2::req_throttle(capacity = 5, fill_time_s = 10) |>
      httr2::req_timeout(300) |>
      httr2::req_retry(max_tries = 3, retry_on_failure = TRUE, backoff = function(i) 1,
                       is_transient = boe_worth_a_wait) |>
      httr2::req_error(is_error = function(resp) FALSE) |>
      httr2::req_perform(path = path),
    error = function(e) {
      cause <- conditionMessage(if (is.null(e$parent)) e else e$parent)
      no_file("the website could not be reached ({cause})",
              "Check your internet connection, or try again later.")
    }
  )
  status <- httr2::resp_status(resp)
  if (status %in% c(404L, 410L)) {
    no_file("there is no file at this address (HTTP {status})",
            paste("The Bank may have moved it. Please report it at", BOE_ISSUES),
            class = "boe_not_there")
  }
  if (status >= 400L) {
    no_file("the website answered with an error (HTTP {status})", "Try again later.")
  }
  # A mocked reply is not written to `path`.
  if (!file.exists(path)) {
    writeBin(if (httr2::resp_has_body(resp)) httr2::resp_body_raw(resp) else raw(0), path)
  }
}

# httr2 sleeps for as long as the server asks, which can be an hour.
boe_worth_a_wait <- function(resp) {
  wait <- httr2::resp_retry_after(resp)
  httr2::resp_status(resp) %in% c(429L, 500L, 502L, 503L, 504L) && (is.na(wait) || wait <= 20)
}

# Excel workbooks are zip files too. Listing one needs its last bytes, so this
# also finds a download that was cut short.
check_zip <- function(path) {
  ok <- tryCatch(nrow(utils::unzip(path, list = TRUE)) > 0L,
                 error = function(e) FALSE, warning = function(w) FALSE)
  if (!ok) {
    no_file("the Bank sent something else in place of the file, such as a web page",
            paste("Try again later. If it goes on, please report it at", BOE_ISSUES))
  }
}


# Reading the Bank's workbooks ------------------------------------------------

# The one message for a file that is not laid out as expected.
layout_error <- function(problem, file, .envir = parent.frame()) {
  problem <- cli::format_inline(problem, .envir = .envir)
  file    <- basename(file)
  cli::cli_abort(c(
    "The Bank of England has changed the layout of {.file {file}}, and boe cannot read it.",
    "x" = "{problem}",
    "i" = "Please report it at {.url {BOE_ISSUES}}."
  ), class = "boe_layout_error", call = NULL)
}

# Unpack the workbooks in a zip whose names contain `label`.
unzip_workbooks <- function(zip, label) {
  files <- utils::unzip(zip, list = TRUE)$Name
  hits  <- files[grepl(label, basename(files), fixed = TRUE) & grepl("\\.xlsx$", files)]
  if (length(hits) == 0L) layout_error("It has no workbook named {.val {label}}.", zip)
  utils::unzip(zip, files = hits, exdir = tempfile("boe_"), junkpaths = TRUE)
}

# The first sheet named `label`, leaving out the number in front ("4. "), which
# changes from file to file. `same` is endsWith() where the name may start with
# something else. With `after`, only sheets behind the tab starting with that.
find_sheet <- function(path, label, same = `==`, after = NULL) {
  sheets <- readxl::excel_sheets(path)
  start  <- if (is.null(after)) 0L else which(startsWith(sheets, after))[1L]
  if (is.na(start)) layout_error("It has no tab that starts with {.val {after}}.", path)
  names <- trimws(sub("^[0-9]+\\.", "", sheets))
  hit   <- which(same(names, label) & seq_along(sheets) > start)
  if (length(hit) == 0L) {
    layout_error("It has no sheet named {.val {label}}{if (!is.null(after)) paste0(' after the tab ', after)}.", path)
  }
  sheets[[hit[[1L]]]]
}

# A sheet as a matrix of text, with line breaks and double spaces tidied.
read_sheet <- function(path, sheet) {
  x <- suppressMessages(readxl::read_excel(path, sheet, col_names = FALSE, col_types = "text"))
  x <- unname(as.matrix(x))
  x[] <- trimws(gsub("\\s+", " ", x))
  x[x %in% ""] <- NA
  x
}

# The row of the only cell in the first column that says `label`.
find_row <- function(x, label, path) {
  row <- which(x[, 1L] == label)
  if (length(row) != 1L) {
    layout_error("A sheet should have one row that starts with {.val {label}}, and has {length(row)}.", path)
  }
  row
}

excel_date <- function(x) {
  as.Date(suppressWarnings(as.numeric(x)), origin = "1899-12-30")
}

as_number <- function(x, path) {
  x[x %in% "n.a."] <- NA
  number <- suppressWarnings(as.numeric(x))
  odd    <- unique(x[is.na(number) & !is.na(x)])
  if (length(odd) > 0L) layout_error("It has text where a number should be: {.val {odd}}.", path)
  number
}


#' Delete the saved copies of Bank of England files
#'
#' Every download is saved in `tools::R_user_dir("boe", "cache")`, or in the
#' folder set with `options(boe.cache_dir = )`. In a folder of your own, only
#' files that boe saved are deleted.
#'
#' @param max_age_days Delete only copies older than this many days. The default,
#'   `NULL`, deletes them all.
#'
#' @return The number of files deleted, invisibly.
#'
#' @examples
#' op <- options(boe.cache_dir = file.path(tempdir(), "boe"))
#' clear_cache(max_age_days = 7)
#' options(op)
#' @export
clear_cache <- function(max_age_days = NULL) {
  if (!is.null(max_age_days)) check_number(max_age_days, "max_age_days")
  dir   <- boe_cache_dir()
  files <- list.files(dir, full.names = TRUE)
  files <- files[!dir.exists(files)]
  if (!is.null(getOption("boe.cache_dir"))) {
    # Names given by this version, and by those up to 0.4.1.
    ours  <- paste0("^(iadb-[0-9a-f]{32}\\.csv|[0-9]{10}_[0-9]{4}\\.csv|yield-curve-latest\\.zip|",
                    "yield-archive-[a-z]+-[a-z]+\\.zip|mpr-[a-z]+-[0-9]{4}\\.zip|",
                    "mpcvoting\\.xlsx)(\\.part)?$")
    files <- files[grepl(ours, basename(files))]
  }
  if (!is.null(max_age_days)) {
    files <- files[difftime(Sys.time(), file.mtime(files), units = "days") > max_age_days]
  }
  unlink(files)
  cli::cli_inform("Deleted {length(files)} saved file{?s} from {.path {dir}}.")
  invisible(length(files))
}
