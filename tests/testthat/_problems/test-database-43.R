# Extracted from test-database.R:43

# test -------------------------------------------------------------------------
local_cache()
local_bank(list(
    "XUDLUSS,XUDLERS,XUDLBK27" = c("DATE,XUDLUSS,XUDLERS,XUDLBK27,XUDLBK35", "23 Dec 2026,1.2,1.1,22,343"),
    "XUDLBK27,XUDLUSS" = c("DATE,XUDLBK27,XUDLUSS", "23 Dec 2026,22,1.2"),
    "LPMVZRJ" = c("DATE,LPMVZRJ,LPMVZRI", "30 Apr 1993,3,2")
  ))
series <- function(x) sub("^.*series \\[(.*)\\].*$", "\\1", capture.output(print(x))[1L])
day <- "2026-12-23"
x <- quiet(boe_exchange_rate(c("USD", "EUR", "CZK", "HUF"), day, day))
expect_identical(series(x), "XUDLUSS,XUDLERS,XUDLBK27,XUDLBK35")
expect_identical(series(x[x$currency == "EUR", ]), "XUDLERS")
expect_identical(series(x[x$currency == "USD", ]), "XUDLUSS")
expect_identical(series(x[x$currency == "CZK", ]), "XUDLBK27,XUDLUSS")
expect_identical(series(rbind(x[x$currency == "EUR", ], x[x$currency == "CZK", ])), "XUDLERS,XUDLBK27,XUDLUSS")
expect_identical(series(quiet(boe_exchange_rate("CZK", day, day))), "XUDLBK27,XUDLUSS")
x <- quiet(boe_consumer_credit(c("total", "other"), to = "1993-12-31", include_student_loans = TRUE))
