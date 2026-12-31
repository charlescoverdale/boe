# The line on top of a table, and of tables stacked with rbind().

test_that("a stack is headed by every series and the whole range", {
  path <- withr::local_tempfile()
  writeLines("x", path)
  one <- function(code, from, to, frequency = "monthly") {
    new_boe_tbl(data.frame(date = as.Date(c(from, to)), value = 1:2), path, function_name = "boe_get",
                series_codes = code, from = from, to = to, frequency = frequency)
  }
  x <- one("AAA", "2024-01-31", "2024-06-30")
  both <- rbind(x, one("BBB", "2020-01-31", "2024-03-31"))
  expect_identical(capture.output(print(both))[1L],
                   "# BoE [boe_get]: 2 series [AAA,BBB] \u00b7 4 obs \u00b7 2020-01-31 to 2024-06-30 \u00b7 freq=monthly")
  expect_no_match(capture.output(print(rbind(x, one("AAA", "2020-01-31", "2024-03-31", "daily"))))[1L], "freq")
  expect_identical(attr(rbind(x, x), "boe_query"), attr(x, "boe_query"))
  expect_identical(attr(rbind(NULL, x), "boe_query"), attr(x, "boe_query"))
  plain <- rbind(x, data.frame(date = as.Date("2030-01-01"), value = 9L))
  expect_identical(class(plain), "data.frame")
  expect_null(attr(plain, "boe_query"))
  expect_identical(plain$value, c(1L, 2L, 9L))
})

test_that("the line on top is about the rows below it", {
  path <- withr::local_tempfile()
  writeLines("x", path)
  days <- as.Date(c("2024-01-02", "2024-01-03"))
  x <- new_boe_tbl(data.frame(date = rep(days, 2), code = rep(c("AAA", "BBB"), each = 2), value = 1:4), path,
                   function_name = "boe_get", series_codes = c(AAA = "AAA", BBB = "BBB"),
                   from = "2024-01-01", to = "2024-12-31")
  top <- function(x) sub("^# BoE [^:]*: ", "", capture.output(print(x))[1L])
  expect_identical(top(x), "2 series [AAA,BBB] \u00b7 4 obs \u00b7 2024-01-02 to 2024-01-03")
  expect_identical(top(tail(x, 1)), "1 series [BBB] \u00b7 1 obs \u00b7 2024-01-03")
  expect_identical(top(x[x$code == "AAA", ]), "1 series [AAA] \u00b7 2 obs \u00b7 2024-01-02 to 2024-01-03")
  expect_identical(top(x[0, ]), "0 obs")
  # What was asked for stays on record
  expect_identical(attr(tail(x, 1), "boe_query"), attr(x, "boe_query"))
  # A stack of two series, cut to one of them
  stack <- rbind(first = x[x$code == "AAA", ], second = x[x$code == "BBB", ])
  expect_identical(attr(stack, "boe_query")$series_codes, c(AAA = "AAA", BBB = "BBB"))
  expect_identical(top(stack[stack$code == "BBB", ]), top(x[x$code == "BBB", ]))
  x$code <- NULL
  expect_match(top(x), "^2 series")
})
