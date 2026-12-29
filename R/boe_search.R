#' Find a series in the catalogue
#'
#' Looks through [boe_series], the series that have their own function in this
#' package. The Bank's database holds thousands more: look for those at the
#' [Interactive Statistical Database](https://www.bankofengland.co.uk/boeapps/database/)
#' and fetch them with [boe_get()].
#'
#' @param query Text to look for in the title and the code. Capitals do not matter.
#' @param category One or more of `"interest_rates"`, `"exchange_rates"`,
#'   `"mortgage_market"`, `"consumer_credit"` and `"monetary_aggregates"`.
#' @param frequency One or more of `"daily"`, `"monthly"` and `"annual"`.
#'
#' @return The rows of [boe_series] that match. With no arguments, all of them.
#'
#' @examples
#' boe_search("mortgage")[c("code", "title", "start_date")]
#'
#' # The currencies that boe_exchange_rate() takes
#' boe_search(category = "exchange_rates")$option
#' @export
boe_search <- function(query = NULL, category = NULL, frequency = NULL) {
  out <- boe::boe_series
  if (!is.null(query)) {
    if (!is.character(query) || length(query) == 0L || anyNA(query)) {
      cli::cli_abort("{.arg query} must be text, such as {.val mortgage}.", call = NULL)
    }
    text <- tolower(paste(out$title, out$code))
    out  <- out[grepl(tolower(paste(query, collapse = " ")), text, fixed = TRUE), ]
  }
  if (!is.null(category)) {
    category <- check_choice(category, sort(unique(boe::boe_series$category)), "category", several = TRUE)
    out <- out[out$category %in% category, ]
  }
  if (!is.null(frequency)) {
    frequency <- check_choice(frequency, c("daily", "monthly", "annual"), "frequency", several = TRUE)
    out <- out[out$frequency %in% frequency, ]
  }
  if (nrow(out) == 0L) {
    cli::cli_inform(c(
      "No series with its own function matches.",
      "i" = "Look in the whole database, {.url https://www.bankofengland.co.uk/boeapps/database/}, and use {.fn boe_get}."
    ))
  }
  rownames(out) <- NULL
  out
}


#' The series that have their own function
#'
#' @format A data frame with one row for each series:
#' \describe{
#'   \item{code}{The Bank's series code, for [boe_get()].}
#'   \item{title}{What it is.}
#'   \item{category}{`"interest_rates"`, `"exchange_rates"`, `"mortgage_market"`,
#'     `"consumer_credit"` or `"monetary_aggregates"`.}
#'   \item{frequency}{`"daily"`, `"monthly"` or `"annual"`.}
#'   \item{unit}{`"percent"`, `"millions_gbp"`, `"currency_per_gbp"`,
#'     `"currency_per_usd"`, `"index"` or `"count"`.}
#'   \item{start_date}{First date in the database.}
#'   \item{seasonal_adjustment}{`"SA"` (adjusted), `"NSA"` (not adjusted), or `NA`.}
#'   \item{helper}{The function that returns it.}
#'   \item{option}{What to ask that function for, such as the currency.}
#' }
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' table(boe_series$category)
"boe_series"
