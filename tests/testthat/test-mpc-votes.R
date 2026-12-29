# The fixture is laid out like the Bank's voting workbook, with seven meetings. The
# members and rates are made up.
skip_if_not_installed("readxl")

test_that("votes given as a word are kept, as votes against the decision", {
  local_cache()
  local_bank(list(mpcvoting = fixture("mpcvoting.xlsx")))
  v <- quiet(boe_mpc_votes())
  on <- function(day) v[v$date == day, ]

  # The first meeting raised the rate from 7.25 to 7.5 per cent, with all in favour.
  expect_equal(on("1997-06-06")$vote, rep("increase", 6))
  expect_equal(unique(on("1997-06-06")$decision_pct), 7.5)

  feb <- on("1998-02-05")
  expect_equal(nrow(feb), 8L)
  expect_setequal(feb$member[feb$dissent], paste("Member", c("J", "K", "O", "Q")))
  expect_equal(feb$vote[feb$dissent], rep("increase", 4))
  expect_true(all(is.na(feb$member_vote_pct[feb$dissent])))

  # October 1998: a cut, and two members who wanted a larger one.
  oct <- on("1998-10-08")
  expect_equal(unique(oct$vote), "decrease")
  expect_setequal(oct$member[oct$dissent], paste("Member", c("K", "P")))

  dec <- on("2026-12-17")
  expect_equal(sum(dec$dissent), 4L)
  expect_equal(dec$member_vote_pct[dec$member == "Member F"], 5.25)
})

test_that("a label that has gone, or an odd vote, is named", {
  path <- fixture("mpcvoting.xlsx")
  x <- read_sheet(path, "Bank Rate Decisions")
  expect_error(find_sheet(path, "Votes"), "no sheet named \"Votes\"", class = "boe_layout_error")
  y <- x
  y[y == "Current members"] <- "Members"
  expect_error(read_votes(y, path), "Current members", class = "boe_layout_error")
  y <- x
  y[y == "Increase"] <- "Abstained"
  expect_error(read_votes(y, path), "Abstained", class = "boe_layout_error")
  expect_error(read_votes(x[seq_len(which(x == "Bank Rate", arr.ind = TRUE)[1L] + 1L), ], path), "one row for each meeting", class = "boe_layout_error")
})
