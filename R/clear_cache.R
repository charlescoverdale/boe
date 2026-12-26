# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(boe.cache_dir = ) may also
# hold the user's work, so there only files with the names this package
# gives them count.
.boe_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("boe", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- paste0(
    "^(iadb-[0-9a-f]{32}\\.csv|[0-9]{10}_[0-9]{4}\\.csv|yield-curve-latest\\.zip|",
    "yield-archive-[a-z]+-[a-z]+\\.zip|",
    "mpr-[A-Za-z]+-[0-9]{4}\\.zip|mpcvoting\\.xlsx)(\\.part)?$"
  )
  files[grepl(pattern, basename(files)) & !dir.exists(files)]
}

# How many other files and folders are in the cache folder.
.boe_cache_others <- function(dir) {
  length(setdiff(list.files(dir), basename(.boe_cache_files(dir))))
}

#' Clear locally cached Bank of England data
#'
#' Removes cached data files downloaded from the Bank of England.
#'
#' In a folder set with `options(boe.cache_dir = )`, only files that boe
#' downloaded are deleted. Anything else there is left alone.
#'
#' @param max_age_days Numeric or `NULL`. If specified, only removes files
#'   older than this many days. If `NULL` (the default), removes all
#'   cached files.
#'
#' @return Invisibly returns the number of files removed.
#'
#' @examples
#' \donttest{
#' op <- options(boe.cache_dir = file.path(tempdir(), "boe"))
#' # Remove files older than 7 days
#' clear_cache(max_age_days = 7)
#'
#' # Remove everything
#' clear_cache()
#' options(op)
#' }
#'
#' @family data access
#' @export
clear_cache <- function(max_age_days = NULL) {
  cache_dir <- boe_cache_dir()

  if (!dir.exists(cache_dir)) {
    cli::cli_alert_info("No cache directory found.")
    return(invisible(0L))
  }

  files <- .boe_cache_files(cache_dir)
  others <- .boe_cache_others(cache_dir)

  if (length(files) == 0) {
    cli::cli_alert_info("Cache is empty.")
    return(invisible(0L))
  }

  if (!is.null(max_age_days)) {
    info    <- file.info(files)
    age     <- difftime(Sys.time(), info$mtime, units = "days")
    files   <- files[age > max_age_days]
  }

  if (length(files) == 0) {
    cli::cli_alert_info("No files older than {max_age_days} day{?s}.")
    return(invisible(0L))
  }

  unlink(files)
  cli::cli_alert_success("Removed {length(files)} cached file{?s}.")
  if (others > 0L) {
    cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  }
  invisible(length(files))
}
