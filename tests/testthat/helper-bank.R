# A stand-in for the Bank's website. No test but test-live.R uses the internet.
#
# `replies` is a named list. An address that contains the name gets that reply:
# lines of text, or a file from the fixtures folder. Any other gets "not found".
# The fixtures have the layout, headings and dates of the Bank's files of December
# 2026. Every figure, name and note in them is made up, because the Bank's terms
# do not allow its files to be published again. test-live.R reads the real ones.
local_bank <- function(replies = list(), status = 200L, env = parent.frame()) {
  seen <- new.env()
  seen$urls <- character()
  httr2::local_mocked_responses(function(req) {
    seen$urls <- c(seen$urls, req$url)
    hit <- which(vapply(names(replies), grepl, NA, x = req$url, fixed = TRUE))
    if (length(hit) == 0L) return(httr2::response(404L, url = req$url))
    reply <- replies[[hit[1L]]]
    body  <- if (inherits(reply, "fixture")) {
      readBin(reply, "raw", file.size(reply))
    } else {
      charToRaw(paste(reply, collapse = "\r\n"))
    }
    httr2::response(status, url = req$url, body = body)
  }, env = env)
  seen
}

local_bank_down <- function(env = parent.frame()) {
  httr2::local_mocked_responses(function(req) stop("Could not resolve host"), env = env)
}

fixture <- function(name) structure(test_path("fixtures", name), class = "fixture")

# An empty folder for saved files, for the length of one test.
local_cache <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  withr::local_options(boe.cache_dir = dir, .local_envir = env)
  dir
}

age_files <- function(dir, days) {
  Sys.setFileTime(list.files(dir, full.names = TRUE), Sys.time() - days * 86400)
}

quiet <- suppressMessages
