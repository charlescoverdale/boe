# Named functions for the series people use most. Each is boe_get() with the code
# looked up in the table `boe_series` (data/boe_series.R), so a code that changes
# is changed there and nowhere else.

# The rows of the table for a function and what the user chose.
series_rows <- function(helper, options) {
  rows <- boe::boe_series[boe::boe_series$helper == helper, ]
  rows[match(options, rows$option), ]
}

# Columns: date, `label` (what was chosen, if there can be several) and `value`.
shortcut <- function(helper, options, value, from, to, cache, label = NULL) {
  rows <- series_rows(helper, options)
  x    <- boe_get(rows$code, from = from, to = to, cache = cache)
  out  <- data.frame(date = x$date, label = rows$option[match(x$code, rows$code)], value = x$value)
  out  <- out[order(out$label, out$date, method = "radix"), ]
  names(out) <- c("date", if (is.null(label)) "label" else label, value)
  if (is.null(label)) out$label <- NULL
  source <- attr(x, "boe_query")
  source$function_name <- helper
  source$frequency     <- rows$frequency[[1L]]
  rownames(out) <- NULL
  structure(out, boe_query = source, class = class(x))
}


#' Bank Rate
#'
#' The Bank of England's official interest rate, for every working day since January
#' 1975, or the average of each month. The Monetary Policy Committee has set it since
#' June 1997. The database joins it to the official rates that came before, under
#' other names.
#'
#' @param from,to First and last date, as a `Date` or as text with the year first
#'   (`"2020-01-31"`).
#' @param frequency `"daily"`, or `"monthly"` for the average of the month.
#' @inheritParams boe_get
#'
#' @return A data frame with the columns `date` and `rate_pct` (per cent).
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' try(boe_bank_rate(from = "2024-07-01", to = "2024-12-31", frequency = "monthly"))
#' options(op)
#' }
#' @family interest rates
#' @export
boe_bank_rate <- function(from = "1975-01-02", to = Sys.Date(),
                          frequency = c("daily", "monthly"), cache = TRUE) {
  frequency <- check_choice(frequency, c("daily", "monthly"), "frequency")
  shortcut("boe_bank_rate", frequency, "rate_pct", from, to, cache)
}


#' SONIA, the overnight interest rate
#'
#' The Sterling Overnight Index Average: what banks pay to borrow pounds
#' overnight, and the benchmark for most sterling loans and swaps. It starts in
#' January 1997. On 23 April 2018 the Bank took over its calculation and widened the
#' market it covers, so it is not quite the same rate before and after.
#'
#' @param frequency `"daily"`, or `"monthly"` or `"annual"` for averages.
#' @inheritParams boe_bank_rate
#'
#' @return A data frame with the columns `date` and `rate_pct` (per cent).
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' try(boe_sonia(from = "2020-01-01", frequency = "annual"))
#' options(op)
#' }
#' @family interest rates
#' @export
boe_sonia <- function(from = "1997-01-02", to = Sys.Date(),
                      frequency = c("daily", "monthly", "annual"), cache = TRUE) {
  frequency <- check_choice(frequency, c("daily", "monthly", "annual"), "frequency")
  shortcut("boe_sonia", frequency, "rate_pct", from, to, cache)
}


#' Exchange rates of the pound
#'
#' Daily rates for 26 currencies, as units of foreign currency for one pound, and
#' the sterling index. Eleven currencies start in January 1975 and the others
#' later: `boe_search(category = "exchange_rates")` lists them all with their
#' first date.
#'
#' The Bank publishes the Czech koruna, Hungarian forint, Israeli shekel and
#' Brazilian real against the US dollar only. For these, the rate is multiplied by
#' that day's dollars per pound. This agrees with the Bank's own daily rates page to
#' within 0.01 per cent (the page leaves out the real). Days without a dollar rate are
#' left out.
#'
#' @param currency One or more three-letter codes, such as `"USD"` or
#'   `c("EUR", "JPY")`. `"ERI"` is the sterling effective exchange rate index.
#' @inheritParams boe_bank_rate
#'
#' @return A data frame with the columns `date`, `currency` and `rate`. A higher
#'   rate means a stronger pound. For `"ERI"` it is an index, January 2005 = 100.
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' try(boe_exchange_rate(c("USD", "EUR"), from = "2024-01-02", to = "2024-01-05"))
#' options(op)
#' }
#' @export
boe_exchange_rate <- function(currency = "USD", from = "1975-01-02", to = Sys.Date(), cache = TRUE) {
  known    <- boe::boe_series[boe::boe_series$helper == "boe_exchange_rate", ]
  if (is.character(currency)) currency <- toupper(trimws(currency))
  currency <- check_choice(currency, known$option, "currency", several = TRUE, abbreviate = FALSE)

  per_usd <- intersect(currency, known$option[known$unit == "currency_per_usd"])
  fetch   <- unique(c(currency, if (length(per_usd) > 0L) "USD"))
  out     <- shortcut("boe_exchange_rate", fetch, "rate", from, to, cache, label = "currency")
  if (length(per_usd) > 0L) {
    usd   <- out[out$currency == "USD", ]
    cross <- out$currency %in% per_usd
    out$rate[cross] <- out$rate[cross] * usd$rate[match(out$date[cross], usd$date)]
    out   <- out[out$currency %in% currency & !is.na(out$rate), ]
    rownames(out) <- NULL
  }
  out
}


#' Gilt yields at 5, 10 and 20 years
#'
#' Daily yields on UK government bonds at three maturities, from the database. For
#' every maturity use [boe_curve()].
#'
#' Nominal par yields start in 1993 (5 and 10 years) and 2000 (20 years), nominal
#' zero-coupon yields in 1982 and 1992, and real ones in 1985 and 1996. Zero-coupon
#' yields are continuously compounded. Par yields are for bonds that pay interest
#' twice a year.
#'
#' @section Days that are wrong in the database:
#' On some days the database repeats all the yields of an earlier day, to the fourth
#' decimal place. For par yields that is 29 days since 2006, up to December 2026: on 19
#' June 2026 they had in fact risen by 0.10 percentage points. For zero-coupon yields it
#' is ten days from April to June 2019 and, for real ones, 28 November 2022, when they
#' are more than one percentage point too high. If you ask for all three maturities, a
#' message says how many such days there are. For that, the 90 days before `from` are
#' fetched too.
#'
#' Single yields are out on other days, most of them in 2006 to 2009, 2012 and 2013,
#' and usually by less than 0.05 points. The five-year zero-coupon yield for 12 September 2003 is 0.42 points too high.
#' The Bank's curve files, which [boe_curve()] reads, have none of this. Use them for
#' anything that depends on changes from day to day.
#'
#' @param maturity One or more of `"5yr"`, `"10yr"` and `"20yr"`.
#' @param type `"nominal"`, or `"real"` for index-linked gilts.
#' @param measure `"par_yield"`, the yield on a bond priced at its face value, or
#'   `"zero_coupon"`, the yield on a single payment at that date. Real yields are
#'   published as zero-coupon only.
#' @inheritParams boe_bank_rate
#'
#' @return A data frame with the columns `date`, `maturity` and `yield_pct` (per
#'   cent).
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' try(boe_yield_curve(from = "2024-01-02", to = "2024-01-05"))
#' options(op)
#' }
#' @family interest rates
#' @export
boe_yield_curve <- function(from = "2000-01-01", to = Sys.Date(),
                            maturity = c("5yr", "10yr", "20yr"),
                            type = c("nominal", "real"),
                            measure = c("par_yield", "zero_coupon"), cache = TRUE) {
  maturity <- check_choice(maturity, c("5yr", "10yr", "20yr"), "maturity", several = TRUE)
  type     <- check_choice(type, c("nominal", "real"), "type")
  measure  <- check_choice(measure, c("par_yield", "zero_coupon"), "measure")
  if (type == "real" && measure == "par_yield") {
    cli::cli_abort("The Bank has no real par yields. Use {.code measure = \"zero_coupon\"} with {.code type = \"real\"}.",
                   call = NULL)
  }
  yields <- function(from, to) {
    x <- shortcut("boe_yield_curve", paste(type, measure, maturity), "yield_pct",
                  from, to, cache, label = "maturity")
    x$maturity <- sub(".* ", "", x$maturity)
    x <- x[order(x$date, match(x$maturity, maturity)), ]
    rownames(x) <- NULL
    x
  }
  out <- yields(from, to)
  if (length(maturity) == 3L) {
    # The first days asked for may repeat a day before them, so look at those too.
    from <- check_date(from, "from")
    before <- if (from > BOE_FIRST_DATE) {
      tryCatch(suppressMessages(suppressWarnings(yields(from - 90, from - 1))), error = function(e) {
        cli::cli_inform("The Bank's figures for the days before {from} could not be fetched. The first days may repeat them.")
      })
    }
    days <- repeated_days(rbind(before, out))
    say_repeated_days(days[days >= from])
  }
  out
}

# Three yields that all equal those of an earlier day, to four decimal places, are the
# database's mistake and not chance. Copies seen so far are of a day up to 44 before.
repeated_days <- function(x) {
  key <- tapply(sprintf("%.4f", x$yield_pct), x$date, paste, collapse = " ")
  key <- key[tabulate(match(x$date, unique(x$date))) == 3L]
  same <- vapply(seq_along(key), function(i) key[[i]] %in% key[seq(max(1L, i - 60L), length.out = min(i - 1L, 60L))], NA)
  as.Date(names(key)[same])
}

say_repeated_days <- function(days) {
  if (length(days) > 0L) {
    cli::cli_inform(c("!" = "On {length(days)} of these days, the last {format(max(days))}, the Bank's database repeats all the yields of an earlier day.",
                      "i" = "{.fn boe_curve} reads files that are right on those days."))
  }
}


#' Mortgage rates
#'
#' The average rates that banks and building societies advertise each month, from
#' January 1995: fixed for two, three or five years on a loan of 75 per cent of
#' the value of the home, and the rate that borrowers move to when a fix ends, which
#' used to be called the standard variable rate.
#'
#' They are weighted by how much each lender lends, and not seasonally adjusted. From
#' February 2019 they are averages over the month, and before that the rates at the end
#' of it.
#'
#' @param type One or more of `"2yr_fixed"`, `"3yr_fixed"`, `"5yr_fixed"` and
#'   `"svr"`.
#' @inheritParams boe_bank_rate
#'
#' @return A data frame with the columns `date` (end of the month), `type` and
#'   `rate_pct` (per cent).
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' try(boe_mortgage_rates("2yr_fixed", from = "2022-06-01", to = "2022-12-31"))
#' options(op)
#' }
#' @family credit and money
#' @export
boe_mortgage_rates <- function(type = c("2yr_fixed", "3yr_fixed", "5yr_fixed", "svr"),
                               from = "1995-01-01", to = Sys.Date(), cache = TRUE) {
  type <- check_choice(type, c("2yr_fixed", "3yr_fixed", "5yr_fixed", "svr"), "type", several = TRUE)
  shortcut("boe_mortgage_rates", type, "rate_pct", from, to, cache, label = "type")
}


#' Mortgage approvals
#'
#' The number of mortgages approved each month for buying a home, from April 1993.
#' Approvals come before sales, so they show early where the housing market is
#' going.
#'
#' @param seasonally_adjusted `TRUE` takes out the usual pattern of the year.
#'   `FALSE` gives the raw figures.
#' @inheritParams boe_bank_rate
#'
#' @return A data frame with the columns `date` (end of the month) and `approvals`.
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' try(boe_mortgage_approvals(from = "2024-01-01", to = "2024-06-30"))
#' options(op)
#' }
#' @family credit and money
#' @export
boe_mortgage_approvals <- function(from = "1993-04-01", to = Sys.Date(),
                                   seasonally_adjusted = TRUE, cache = TRUE) {
  check_flag(seasonally_adjusted, "seasonally_adjusted")
  shortcut("boe_mortgage_approvals", if (seasonally_adjusted) "SA" else "NSA", "approvals", from, to, cache)
}


#' M4, the money supply
#'
#' How much money households and businesses hold, in notes and coins and in bank
#' and building society accounts. Businesses include financial ones, other than banks
#' and building societies. The Bank's monthly Money and Credit release quotes a narrower
#' measure, M4ex, which leaves out some financial firms, so the two do not match. The amount outstanding at the end of each month, from June
#' 1982.
#'
#' @inheritParams boe_mortgage_approvals
#'
#' @return A data frame with the columns `date` (end of the month) and
#'   `amount_gbp_m` (millions of pounds).
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' try(boe_money_supply(from = "2024-01-01", to = "2024-06-30"))
#' options(op)
#' }
#' @family credit and money
#' @export
boe_money_supply <- function(from = "1982-06-01", to = Sys.Date(),
                             seasonally_adjusted = TRUE, cache = TRUE) {
  check_flag(seasonally_adjusted, "seasonally_adjusted")
  shortcut("boe_money_supply", if (seasonally_adjusted) "SA" else "NSA", "amount_gbp_m", from, to, cache)
}


#' Consumer credit
#'
#' What people owe on credit cards and other loans that are not mortgages, at the
#' end of each month, seasonally adjusted. Cards and other loans start in March
#' 1993 and the total in April 1993.
#'
#' @param type One or more of `"total"`, `"credit_card"` and `"other"`.
#' @param include_student_loans `FALSE` leaves out the Student Loans Company, as in
#'   the Bank's monthly Money and Credit release. `TRUE` puts it in the total and in
#'   other loans, but the Bank updates those series only once a year, so the most
#'   recent months are missing. Credit cards are the same either way.
#' @inheritParams boe_bank_rate
#'
#' @return A data frame with the columns `date` (end of the month), `type` and
#'   `amount_gbp_m` (millions of pounds).
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = tempdir())
#' try(boe_consumer_credit("credit_card", from = "2024-01-01", to = "2024-06-30"))
#' options(op)
#' }
#' @family credit and money
#' @export
boe_consumer_credit <- function(type = c("total", "credit_card", "other"),
                                from = "1993-03-01", to = Sys.Date(), cache = TRUE,
                                include_student_loans = FALSE) {
  type <- check_choice(type, c("total", "credit_card", "other"), "type", several = TRUE)
  check_flag(include_student_loans, "include_student_loans")
  if (include_student_loans) type <- sub("^(total|other)$", "\\1 with student loans", type)
  out <- shortcut("boe_consumer_credit", type, "amount_gbp_m", from, to, cache, label = "type")
  out$type <- sub(" with student loans", "", out$type, fixed = TRUE)
  out
}
