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
