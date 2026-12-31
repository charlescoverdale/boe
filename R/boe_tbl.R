# Every result is a data frame that remembers where it came from. The details
# are in attr(x, "boe_query"). `path` is the saved file, whose age says when the
# data were downloaded. `series_codes` can have names: the value of `code`, `type`,
# `series` or `currency` in the rows that each code is for. A code that is used for rows
# of several kinds is there once for each.
new_boe_tbl <- function(df, path, ...) {
  rownames(df) <- NULL
  attr(df, "boe_query") <- list(..., fetched_at = min(file.mtime(path)))
  class(df) <- c("boe_tbl", "data.frame")
  df
}

# The series and dates on top are those of the rows below it, which after `[` or tail()
# can be fewer than were asked for.
#' @export
print.boe_tbl <- function(x, ...) {
  q <- attr(x, "boe_query")
  if (is.null(q)) return(NextMethod())  # lost when columns are picked
  codes <- codes_in(x, q$series_codes)
  days  <- if (inherits(x$date, "Date") && !all(is.na(x$date))) unique(format(range(x$date, na.rm = TRUE)))
  parts <- c(
    if (length(codes) > 0L) {
      paste0(length(codes), " series",
             if (length(codes) <= 5L) paste0(" [", paste(codes, collapse = ","), "]"))
    },
    paste(nrow(x), "obs"),
    if (length(days) > 0L) paste(days, collapse = " to "),
    if (!is.null(q$frequency)) paste0("freq=", q$frequency),
    if (!is.null(q$vintage)) paste0("as_of=", q$vintage)
  )
  cat("# BoE [", q$function_name, "]: ",
      paste(parts, collapse = " \u00b7 "), "\n", sep = "")
  NextMethod()
}

codes_in <- function(x, codes) {
  column <- intersect(c("code", "type", "series", "currency"), names(x))
  if (length(column) == 1L && !is.null(names(codes)) && all(nzchar(names(codes)))) {
    codes <- codes[names(codes) %in% x[[column]]]
  }
  unique(unname(codes))
}

# rbind() would leave what was asked for the first table on top of all the rows. The
# record of a stack has every series and the whole range, and nothing that differs.
#' @export
rbind.boe_tbl <- function(..., deparse.level = 1, make.row.names = TRUE,
                          stringsAsFactors = FALSE, factor.exclude = TRUE) {
  out    <- rbind.data.frame(..., make.row.names = make.row.names,
                             stringsAsFactors = stringsAsFactors,
                             factor.exclude = factor.exclude)
  tables <- Filter(length, list(...))
  asked  <- lapply(tables, attr, "boe_query")
  if (any(vapply(asked, is.null, NA))) {
    attr(out, "boe_query") <- NULL
    class(out) <- "data.frame"
    return(out)
  }
  of   <- function(field) lapply(asked, `[[`, field)
  ends <- function(field, f) f(as.Date(vapply(of(field), format, "")))
  fields <- unique(unlist(lapply(asked, names)))
  same   <- vapply(fields, function(f) length(unique(of(f))) == 1L, NA)
  record <- asked[[1L]][fields[same]]
  record$function_name <- paste(unique(unlist(of("function_name"))), collapse = ", ")
  codes <- unlist(unname(of("series_codes")))
  record$series_codes  <- codes[!duplicated(paste(names(codes), codes))]
  dated <- !any(vapply(c(of("from"), of("to")), is.null, NA))
  if (dated && !same[["from"]]) record$from <- ends("from", min)
  if (dated && !same[["to"]])   record$to   <- ends("to", max)
  attr(out, "boe_query") <- record
  out
}
