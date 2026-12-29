# Checks of what the user typed. Each stops with a message that names the
# argument and says what is allowed.

check_choice <- function(x, choices, arg, several = FALSE, abbreviate = TRUE) {
  if (!several && identical(x, choices)) return(choices[[1L]])
  ok <- is.character(x) && length(x) > 0L && !anyNA(x) && (several || length(x) == 1L)
  if (ok) {
    x   <- unique(x)
    hit <- if (abbreviate) pmatch(x, choices) else match(x, choices)
    ok  <- !anyNA(hit)
  }
  if (!ok) {
    cli::cli_abort(c(
      "{.arg {arg}} must be {if (several) 'one or more' else 'one'} of {.or {.val {choices}}}.",
      "x" = if (length(x) > 0L) "You gave {.val {x}}."
    ), call = NULL)
  }
  choices[hit]
}

check_flag <- function(x, arg) {
  if (!isTRUE(x) && !isFALSE(x)) {
    cli::cli_abort("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.", call = NULL)
  }
}

check_number <- function(x, arg) {
  if (!is.numeric(x) || length(x) != 1L || is.na(x) || x < 0) {
    cli::cli_abort("{.arg {arg}} must be a single number, zero or more.", call = NULL)
  }
}

# Text dates must put the year first. as.Date("01/02/2024") is a day in the
# year 1, which the Bank then reads as something else again.
check_date <- function(x, arg) {
  day <- as.Date(NA)
  if (length(x) == 1L && inherits(x, c("Date", "POSIXt"))) {
    day <- as.Date(x)
  } else if (is.character(x) && length(x) == 1L &&
             grepl("^\\d{4}([-/])\\d{1,2}\\1\\d{1,2}$", trimws(x))) {
    day <- as.Date(gsub("/", "-", trimws(x)), format = "%Y-%m-%d")
  }
  if (is.na(day)) {
    cli::cli_abort(
      "{.arg {arg}} must be a single date with the year first, such as {.val 2020-01-31}.",
      call = NULL
    )
  }
  day
}

check_order <- function(from, to) {
  if (from > to) {
    cli::cli_abort("{.arg from} ({from}) must not be after {.arg to} ({to}).", call = NULL)
  }
}

check_readxl <- function() {
  if (!requireNamespace("readxl", quietly = TRUE)) {
    cli::cli_abort(c(
      "This function reads Excel files, which needs the {.pkg readxl} package.",
      "i" = "Install it with {.code install.packages(\"readxl\")}."
    ), call = NULL)
  }
}
