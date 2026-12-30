# Every result is a data frame that remembers where it came from. The details
# are in attr(x, "boe_query"). `path` is the saved file, whose age says when the
# data were downloaded.
new_boe_tbl <- function(df, path, ...) {
  rownames(df) <- NULL
  attr(df, "boe_query") <- list(..., fetched_at = min(file.mtime(path)))
  class(df) <- c("boe_tbl", "data.frame")
  df
}

#' @export
print.boe_tbl <- function(x, ...) {
  q <- attr(x, "boe_query")
  if (is.null(q)) return(NextMethod())  # lost when columns are picked
  codes <- q$series_codes
  parts <- c(
    if (length(codes) > 0L) {
      paste0(length(codes), " series",
             if (length(codes) <= 5L) paste0(" [", paste(codes, collapse = ","), "]"))
    },
    paste(nrow(x), "obs"),
    if (!is.null(q$from) && !is.null(q$to)) paste(q$from, "to", q$to),
    if (!is.null(q$frequency)) paste0("freq=", q$frequency),
    if (!is.null(q$vintage)) paste0("as_of=", q$vintage)
  )
  cat("# BoE [", q$function_name, "]: ",
      paste(parts, collapse = " \u00b7 "), "\n", sep = "")
  NextMethod()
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
  record$series_codes  <- unique(unlist(of("series_codes")))
  dated <- !any(vapply(c(of("from"), of("to")), is.null, NA))
  if (dated && !same[["from"]]) record$from <- ends("from", min)
  if (dated && !same[["to"]])   record$to   <- ends("to", max)
  attr(out, "boe_query") <- record
  out
}
