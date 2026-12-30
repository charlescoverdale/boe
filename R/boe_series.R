#' The series behind the functions, and nine bond yields
#'
#' The codes of the series behind the functions of this package, and of nine yields on
#' government bonds that [boe_get()] fetches by code. The Bank's database has thousands
#' more.
#'
#' A par yield is the yield on a bond priced at its face value, here one that pays
#' interest twice a year. A zero-coupon yield is that on a single payment at the end, and
#' is continuously compounded. The Bank has no par yields for index-linked bonds.
#'
#' @section Days that are wrong in the database:
#' On some days the database repeats all the bond yields of an earlier day, to the
#' fourth decimal place. For par yields that is 29 days since 2006, up to December 2026:
#' on 19 June 2026 they had in fact risen by 0.10 percentage points. For zero-coupon
#' yields it is ten days from April to June 2019 and, for real ones, 28 November 2022,
#' when they are more than one percentage point too high. Single yields are out on other
#' days, most of them in 2006 to 2009, 2012 and 2013, and usually by less than 0.05
#' points. The five-year zero-coupon yield for 12 September 2003 is 0.42 points too high.
#' The files that [boe_curve()] reads have none of this. Use them for anything that
#' depends on changes from day to day.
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
#'   \item{option}{What to ask that function for, such as the currency or, for
#'     [boe_get()], the code.}
#' }
#' @source <https://www.bankofengland.co.uk/boeapps/database/>
#' @examples
#' table(boe_series$category)
#' boe_series[grepl("mortgage", boe_series$title, ignore.case = TRUE), c("code", "title")]
"boe_series"
