#' Monetary Policy Committee voting history
#'
#' Downloads the Bank of England's published MPC voting record and
#' returns it in long format. Each row is one (meeting, member) pair
#' showing the rate the member voted for, whether that was a vote to raise,
#' hold or cut, and whether it was a dissent from the committee's decision.
#'
#' Coverage runs from the first MPC meeting in June 1997 through the
#' most recent published minutes. Both current and past committee
#' members are included.
#'
#' @param cache Logical. Use cached download if less than 24 hours old
#'   (default `TRUE`). The voting workbook is small (~110 KB).
#'
#' @return A `boe_tbl` data frame with columns:
#'   \describe{
#'     \item{date}{Date. Meeting date.}
#'     \item{member}{Character. MPC member name.}
#'     \item{member_vote_pct}{Numeric. The Bank Rate the member voted
#'       for (percent). `NA` for 23 votes in 1998, see Details.}
#'     \item{vote}{Character. `"increase"`, `"maintain"` or `"decrease"`,
#'       relative to Bank Rate before the meeting.}
#'     \item{decision_pct}{Numeric. The committee's decision (percent).}
#'     \item{dissent}{Logical. `TRUE` if the member's vote differed from
#'       the committee decision.}
#'   }
#'
#' @details Requires the \pkg{readxl} package.
#'
#' For 23 votes between January and October 1998 the Bank records only that
#' the member wanted an increase or a decrease, not the rate. These rows
#' have `member_vote_pct = NA`. All count as dissents. Two of them, by Willem
#' Buiter and DeAnne Julius on 8 October 1998, were for a decrease at a
#' meeting that did cut the rate by 0.25 percentage points: they wanted a
#' larger cut.
#'
#' @source <https://www.bankofengland.co.uk/monetary-policy>
#'
#' @examples
#' \donttest{
#' if (requireNamespace("readxl", quietly = TRUE)) {
#'   op <- options(boe.cache_dir = tempdir())
#'   try({
#'     votes <- boe_mpc_votes()
#'
#'     # Recent dissents
#'     recent <- subset(votes, dissent & date >= as.Date("2024-01-01"))
#'     head(recent)
#'   })
#'
#'   options(op)
#' }
#' }
#'
#' @family monetary policy
#' @seealso [boe_mpc_decisions()]
#' @export
boe_mpc_votes <- function(cache = TRUE) {

  if (!requireNamespace("readxl", quietly = TRUE)) {
    cli::cli_abort(c(
      "Package {.pkg readxl} is required to parse the MPC voting file.",
      "i" = "Install it with {.code install.packages(\"readxl\")}."
    ))
  }

  cache_file <- file.path(boe_cache_dir(), "mpcvoting.xlsx")
  dir.create(dirname(cache_file), recursive = TRUE, showWarnings = FALSE)

  fresh <- cache &&
    file.exists(cache_file) &&
    as.numeric(difftime(Sys.time(), file.info(cache_file)$mtime,
                        units = "hours")) < 24

  if (fresh) {
    cli::cli_progress_step("Using cached MPC voting record")
  } else {
    cli::cli_progress_step("Downloading MPC voting record from Bank of England")
    url <- mpcvoting_url()
    boe_perform_download(url, cache_file, timeout = 60, check = check_boe_zip)
  }

  parse_mpcvoting(cache_file)
}


#' @noRd
mpcvoting_url <- function() {
  "https://www.bankofengland.co.uk/-/media/boe/files/monetary-policy-summary-and-minutes/mpcvoting.xlsx"
}


#' Parse the BoE MPC voting workbook
#' @noRd
parse_mpcvoting <- function(path) {
  raw <- suppressMessages(readxl::read_excel(
    path, sheet = "Bank Rate Decisions", col_names = FALSE
  ))
  long <- tidy_mpcvoting(as.data.frame(raw, stringsAsFactors = FALSE))

  cli::cli_progress_done()
  new_boe_tbl(long, query = list(
    series_codes  = "MPCVOTING_BANKRATE",
    from          = min(long$date),
    to            = max(long$date),
    frequency     = "meeting",
    function_name = "boe_mpc_votes"
  ))
}


#' Reshape the voting sheet to one row per meeting and member
#'
#' Sheet "Bank Rate Decisions" lays out one row per meeting (from row
#' 11 downwards) and one column per member (names in row 3). Column 2 holds
#' an Excel serial meeting date and column 3 holds the rate as a
#' decimal (e.g. 0.04 for 4.00%). Row 10 holds Bank Rate before the first
#' meeting. A vote is a rate, or the word "Increase" or "Decrease" where the
#' minutes did not give one.
#'
#' @noRd
tidy_mpcvoting <- function(raw) {
  if (nrow(raw) < 11L || ncol(raw) < 4L) {
    cli::cli_abort("MPC voting sheet is too small to parse.")
  }

  # Some names are split over two lines in the workbook.
  header  <- trimws(gsub("\\s+", " ", as.character(unlist(raw[3L, ]))))
  is_name <- !is.na(header) &
             nzchar(header) &
             !header %in% c("Current members", "Past members")
  member_cols  <- which(is_name)
  member_names <- header[member_cols]

  if (length(member_cols) == 0L) {
    cli::cli_abort("No MPC member names found on row 3 of the voting sheet.")
  }

  start_rate <- suppressWarnings(as.numeric(raw[10L, 3L]))
  body    <- raw[11L:nrow(raw), , drop = FALSE]
  serials <- suppressWarnings(as.numeric(body[[2L]]))
  rates   <- suppressWarnings(as.numeric(body[[3L]]))
  good    <- !is.na(serials) & !is.na(rates) & serials > 30000
  body    <- body[good, , drop = FALSE]
  serials <- serials[good]
  rates   <- rates[good]

  if (nrow(body) == 0L) {
    cli::cli_abort("No meeting rows found in the MPC voting sheet.")
  }

  # The rate before each meeting is the previous meeting's decision.
  ord     <- order(serials)
  body    <- body[ord, , drop = FALSE]
  serials <- serials[ord]
  rates   <- rates[ord]
  before  <- c(start_rate, utils::head(rates, -1L))

  parts <- lapply(seq_along(member_cols), function(k) {
    cell  <- trimws(as.character(body[[member_cols[[k]]]]))
    voted <- !is.na(cell) & nzchar(cell)
    cell  <- cell[voted]
    rate  <- suppressWarnings(as.numeric(cell))
    word  <- match(tolower(cell), c("decrease", "increase"))
    if (any(is.na(rate) & is.na(word))) {
      cli::cli_abort(c(
        "The MPC voting sheet has a vote this package cannot read.",
        "x" = "{member_names[[k]]}: {.val {unique(cell[is.na(rate) & is.na(word)])}}"
      ))
    }
    step <- ifelse(is.na(rate), c(-1, 1)[word],
                   sign(round((rate - before[voted]) * 1e6)))
    data.frame(
      date            = as.Date(serials[voted], origin = "1899-12-30"),
      member          = rep(member_names[[k]], length(cell)),
      member_vote_pct = round(rate * 100, 6),
      vote            = c("decrease", "maintain", "increase")[step + 2],
      decision_pct    = round(rates[voted] * 100, 6),
      # A direction was only recorded for members who were outvoted.
      dissent         = is.na(rate) | abs(rate - rates[voted]) > 1e-8,
      stringsAsFactors = FALSE
    )
  })
  long <- do.call(rbind, parts)
  long <- long[order(long$date, long$member), , drop = FALSE]
  rownames(long) <- NULL
  long
}
