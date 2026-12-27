#' Download sterling exchange rates
#'
#' Downloads daily spot exchange rates for sterling against major currencies
#' from the Bank of England, as units of foreign currency per pound. Eleven
#' currencies are available from January 1975 and the rest from later dates
#' (see `start_date` in [boe_series]).
#'
#' The Bank publishes the Czech koruna, Hungarian forint, Israeli shekel and
#' Brazilian real against the US dollar only. For these four the function
#' also downloads the dollar rate for the same day (`XUDLUSS`) and multiplies
#' the two, which is how the Bank's own daily rates page gives them against
#' sterling. Days without a dollar rate are left out.
#'
#' @param currency Character vector. One or more currency codes. Use
#'   [list_exchange_rates()] to see all available currencies. Defaults to
#'   `"USD"`. `"ERI"` is the sterling effective exchange rate index, not a
#'   currency.
#' @param from Date or character (YYYY-MM-DD). Start date. Defaults to
#'   `"1975-01-02"`.
#' @param to Date or character (YYYY-MM-DD). End date. Defaults to today.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#'   \describe{
#'     \item{date}{Date. Observation date.}
#'     \item{currency}{Character. Currency code (e.g. `"USD"`).}
#'     \item{rate}{Numeric. Units of foreign currency per GBP, so a higher
#'       number means a stronger pound. For `"ERI"`, the index (January
#'       2005 = 100).}
#'   }
#'
#' @source
#' <https://www.bankofengland.co.uk/boeapps/database/>
#'
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' # US dollars per pound since 2020
#' try(boe_exchange_rate("USD", from = "2020-01-01"))
#'
#' # Multiple currencies
#' try(boe_exchange_rate(c("USD", "EUR", "JPY"), from = "2020-01-01"))
#' options(op)
#' }
#'
#' @family exchange rates
#' @export
boe_exchange_rate <- function(currency = "USD",
                              from     = "1975-01-02",
                              to       = Sys.Date(),
                              cache    = TRUE) {

  fx_map <- fx_code_map()
  if (!is.character(currency) || length(currency) == 0L || anyNA(currency)) {
    cli::cli_abort("{.arg currency} must be one or more currency codes, e.g. {.val USD}.")
  }
  currency <- unique(toupper(trimws(currency)))

  bad <- setdiff(currency, names(fx_map))
  if (length(bad) > 0) {
    cli::cli_abort(c(
      "Unknown currenc{?y/ies}: {.val {bad}}",
      "i" = "Use {.code list_exchange_rates()} to see available currencies."
    ))
  }

  codes   <- fx_map[currency]
  per_usd <- currency[currency %in% fx_quoted_per_usd()]
  # Four currencies are published per US dollar, so the dollar rate is needed
  # to turn them into rates per pound.
  usd_code <- fx_map[["USD"]]
  wanted   <- unique(c(unname(codes), if (length(per_usd) > 0L) usd_code))

  from <- parse_date_arg(from, "from")
  to   <- parse_date_arg(to, "to")

  out <- boe_fetch(wanted, from = from, to = to, cache = cache)

  if (length(per_usd) > 0L) {
    usd   <- out[out$code == usd_code, ]
    cross <- out$code %in% fx_map[per_usd]
    out$value[cross] <- out$value[cross] *
      usd$value[match(out$date[cross], usd$date)]
    out <- out[!is.na(out$value) & out$code %in% codes, ]
  }

  # Map codes back to currency labels
  code_to_ccy <- stats::setNames(names(codes), codes)
  out$currency <- unname(code_to_ccy[out$code])

  result <- data.frame(
    date     = out$date,
    currency = out$currency,
    rate     = out$value,
    stringsAsFactors = FALSE
  )

  result <- result[order(result$currency, result$date), ]
  rownames(result) <- NULL

  cli::cli_progress_done()
  new_boe_tbl(result, query = list(
    series_codes  = wanted,
    from          = from,
    to            = to,
    frequency     = "daily",
    function_name = "boe_exchange_rate"
  ))
}


#' List available exchange rate currencies
#'
#' Returns a data frame of currency codes and descriptions available
#' from the Bank of England exchange rate series.
#'
#' @return A data frame with columns:
#'   \describe{
#'     \item{currency}{Character. ISO currency code.}
#'     \item{description}{Character. Currency name.}
#'     \item{boe_code}{Character. BoE series code.}
#'     \item{quoted_per}{Character. What the Bank's series is priced
#'       against: `"GBP"` or `"USD"`. [boe_exchange_rate()] turns the four
#'       dollar ones into rates per pound; [boe_get()] returns them as
#'       published. `NA` for the effective exchange rate index.}
#'   }
#'
#' @examples
#' list_exchange_rates()
#'
#' @family exchange rates
#' @export
list_exchange_rates <- function() {
  codes <- fx_code_map()
  descs <- fx_descriptions()
  data.frame(
    currency    = names(codes),
    description = descs[names(codes)],
    boe_code    = unname(codes),
    quoted_per  = ifelse(names(codes) == "ERI", NA_character_,
                         ifelse(names(codes) %in% fx_quoted_per_usd(),
                                "USD", "GBP")),
    stringsAsFactors = FALSE,
    row.names   = NULL
  )
}


#' Bank of England codes for each currency
#'
#' XUDLUSS is "US $ into Sterling", dollars per pound. Its near-twin XUDLGBD
#' is "Sterling into US $", pounds per dollar.
#' @noRd
fx_code_map <- function() {
  c(
    "USD" = "XUDLUSS",
    "EUR" = "XUDLERS",
    "JPY" = "XUDLJYS",
    "CHF" = "XUDLSFS",
    "AUD" = "XUDLADS",
    "CAD" = "XUDLCDS",
    "NZD" = "XUDLNDS",
    "SEK" = "XUDLSKS",
    "NOK" = "XUDLNKS",
    "DKK" = "XUDLDKS",
    "CNY" = "XUDLBK89",
    "INR" = "XUDLBK97",
    "HKD" = "XUDLHDS",
    "SGD" = "XUDLSGS",
    "KRW" = "XUDLBK93",
    "ZAR" = "XUDLZRS",
    "TRY" = "XUDLBK95",
    "PLN" = "XUDLBK47",
    "CZK" = "XUDLBK27",
    "HUF" = "XUDLBK35",
    "ILS" = "XUDLBK65",
    "SAR" = "XUDLSRS",
    "THB" = "XUDLBK87",
    "TWD" = "XUDLTWS",
    "BRL" = "XUDLB8KL",
    "MYR" = "XUDLBK83",
    "ERI" = "XUDLBK67"
  )
}


#' Currencies whose Bank of England series is priced per US dollar
#' @noRd
fx_quoted_per_usd <- function() c("CZK", "HUF", "ILS", "BRL")


#' @noRd
fx_descriptions <- function() {
  c(
    "USD" = "US Dollar",
    "EUR" = "Euro",
    "JPY" = "Japanese Yen",
    "CHF" = "Swiss Franc",
    "AUD" = "Australian Dollar",
    "CAD" = "Canadian Dollar",
    "NZD" = "New Zealand Dollar",
    "SEK" = "Swedish Krona",
    "NOK" = "Norwegian Krone",
    "DKK" = "Danish Krone",
    "CNY" = "Chinese Yuan",
    "INR" = "Indian Rupee",
    "HKD" = "Hong Kong Dollar",
    "SGD" = "Singapore Dollar",
    "KRW" = "South Korean Won",
    "ZAR" = "South African Rand",
    "TRY" = "Turkish Lira",
    "PLN" = "Polish Zloty",
    "CZK" = "Czech Koruna",
    "HUF" = "Hungarian Forint",
    "ILS" = "Israeli Shekel",
    "SAR" = "Saudi Riyal",
    "THB" = "Thai Baht",
    "TWD" = "Taiwan Dollar",
    "BRL" = "Brazilian Real",
    "MYR" = "Malaysian Ringgit",
    "ERI" = "Sterling Effective Exchange Rate Index"
  )
}
