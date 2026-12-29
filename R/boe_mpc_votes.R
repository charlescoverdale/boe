# Where the votes are ----------------------------------------------------------
#
# One workbook, replaced after each meeting. The sheet has a row for each meeting
# and a column for each member. If the live test for boe_mpc_votes() fails, open the
# workbook and compare it with these names: the code looks for nothing else.

MPC_FILE   <- "https://www.bankofengland.co.uk/-/media/boe/files/monetary-policy-summary-and-minutes/mpcvoting.xlsx"
MPC_SHEET  <- "Bank Rate Decisions"
MPC_LABELS <- c(
  members = "Current members",  # in the row of names,
  past    = "Past members",     # as is this
  rate    = "Bank Rate"         # above the decisions, with the dates to their left
)


#' How each member of the Monetary Policy Committee voted
#'
#' Every vote on Bank Rate since the Committee's first meeting in June 1997.
#'
#' For 23 votes in 1998 the Bank recorded only that the member wanted an increase or a
#' decrease, not the rate. For these `member_vote_pct` is `NA`. All of them were
#' against the decision. On 8 October 1998 the Committee cut the rate, and two members
#' recorded as `"decrease"` wanted a larger cut.
#'
#' @section Dates:
#' The dates are those in the Bank's file. From August 2015 that is the day of the
#' announcement, and the meeting usually ended the day before. Until July 2015 it is the
#' last day of the meeting (for September 2013, the day after), when the decision was as
#' a rule announced. Six since 2000 were announced later: those of 9 October 2013, 9
#' April 2014, 8 October 2014, 3 June 2015 and 8 July 2015 on the next day, and that of 8
#' May 2015 on 11 May.
#'
#' @param cache `TRUE` uses a saved copy if it is less than a day old. `FALSE`
#'   downloads again.
#'
#' @return A data frame with one row for each meeting and member:
#'   \describe{
#'     \item{date}{Since August 2015, the day of the announcement. Before that, the last day
#'       of the meeting.}
#'     \item{member}{Name.}
#'     \item{member_vote_pct}{The Bank Rate the member voted for (per cent).}
#'     \item{vote}{`"increase"`, `"maintain"` or `"decrease"`, compared with Bank Rate
#'       before the meeting.}
#'     \item{decision_pct}{The Bank Rate the Committee set (per cent).}
#'     \item{dissent}{`TRUE` if the member voted for something else.}
#'   }
#'
#' @source <https://www.bankofengland.co.uk/monetary-policy>
#'
#' @examplesIf requireNamespace("readxl", quietly = TRUE)
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' # The latest votes against the decision
#' try(tail(subset(boe_mpc_votes(), dissent)))
#' options(op)
#' }
#' @family monetary policy
#' @export
boe_mpc_votes <- function(cache = TRUE) {
  check_flag(cache, "cache")
  check_readxl()
  path <- boe_download(MPC_FILE, "mpcvoting.xlsx", 24, cache, check_zip)
  out  <- read_votes(read_sheet(path, find_sheet(path, MPC_SHEET)), path)
  new_boe_tbl(out, path, function_name = "boe_mpc_votes", series_codes = "MPCVOTING_BANKRATE",
              from = min(out$date), to = max(out$date), frequency = "meeting")
}

read_votes <- function(x, path) {
  cell <- function(label) {
    at <- which(x == label, arr.ind = TRUE)
    if (nrow(at) != 1L) {
      layout_error("The sheet {.val {MPC_SHEET}} should have one cell that says {.val {label}}, and has {nrow(at)}.", path)
    }
    at
  }
  names   <- x[cell(MPC_LABELS[["members"]])[1L], ]
  members <- which(!is.na(names) & !names %in% MPC_LABELS)
  rate    <- cell(MPC_LABELS[["rate"]])

  # Below the label is Bank Rate before the first meeting, then the meetings.
  rows     <- seq(rate[1L] + 1L, nrow(x))
  day      <- excel_date(x[rows, rate[2L] - 1L])
  decision <- suppressWarnings(as.numeric(x[rows, rate[2L]]))
  before   <- c(NA, utils::head(decision, -1L))
  votes    <- x[rows, members, drop = FALSE]
  meeting  <- !is.na(day) & !is.na(decision) & !is.na(before)
  if (!any(meeting) || any(!is.na(votes[!meeting, ])) || is.unsorted(day[meeting], strictly = TRUE)) {
    layout_error("The sheet {.val {MPC_SHEET}} should have one row for each meeting, in order, with its date and rate.", path)
  }

  out <- data.frame(
    date     = rep(day[meeting], times = length(members)),
    member   = rep(names[members], each = sum(meeting)),
    vote     = c(votes[meeting, ]),
    decision = rep(decision[meeting], times = length(members)),
    before   = rep(before[meeting], times = length(members))
  )
  out  <- out[!is.na(out$vote), ]
  out  <- out[order(out$date, out$member, method = "radix"), ]
  # A vote is a rate, or one of two words where the minutes gave no rate.
  word <- c(Increase = 1, Decrease = -1)[out$vote]
  pct  <- as_number(ifelse(is.na(word), out$vote, NA), path)
  step <- ifelse(is.na(word), sign(round(pct - out$before, 8)), word)
  data.frame(
    date            = out$date,
    member          = out$member,
    member_vote_pct = round(pct * 100, 6),
    vote            = c("decrease", "maintain", "increase")[step + 2],
    decision_pct    = round(out$decision * 100, 6),
    dissent         = is.na(pct) | abs(pct - out$decision) > 1e-8
  )
}
