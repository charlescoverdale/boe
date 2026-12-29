# The fixtures are laid out like the databanks of July and April 2026, with a few
# sheets, reports and quarters. The figures are made up: 1 + 0.1 for each row below the
# headings + 0.3 for each column, + 3 for Bank Rate, and negative for the output gap.
skip_if_not_installed("readxl")

local_reports <- function(env = parent.frame()) {
  local_cache(env)
  local_bank(list("mpr-july-2026" = fixture("mpr-july-2026.zip"), "mpr-april-2026" = fixture("mpr-april-2026.zip")), env = env)
}

test_that("central projections and scenarios come from their own sheets", {
  local_reports()
  x <- quiet(boe_mpr_forecasts(c("cpi_inflation", "gdp_growth", "bank_rate"), "july", 2026))
  value <- function(series, date, horizon, scenario = NA) {
    x$value[x$series == series & x$date == date & x$horizon == horizon & x$scenario %in% scenario]
  }
  # The workbook dates this report August 2026 on the CPI sheet, and July elsewhere.
  expect_equal(max(x$date), as.Date("2026-07-01"))
  expect_equal(value("cpi_inflation", "2026-07-01", "2026 Q4"), 3.7)
  expect_equal(value("cpi_inflation", "2025-11-01", "2027 Q2"), 4.1)
  expect_equal(value("bank_rate", "2022-11-01", "2022 Q4"), 5.0123456789)
  expect_equal(value("bank_rate", "2026-04-01", "2026 Q2"), 6.1)
  expect_equal(value("cpi_inflation", "2026-07-01", "2026 Q4", "Adverse Scenario"), 2.6)
  # The annual sheet of the same name is not read.
  expect_match(x$horizon, "^\\d{4} Q[1-4]$")
  expect_equal(anyDuplicated(x[c("date", "horizon", "series", "scenario")]), 0L)
})

test_that("projections are told from past data as the Bank shades them", {
  local_reports()
  x <- quiet(boe_mpr_forecasts(c("cpi_inflation", "gdp_growth"), "july", 2026))
  first <- function(series, date) {
    min(x$horizon[x$series == series & x$date == date & x$projection & is.na(x$scenario)])
  }
  expect_equal(first("cpi_inflation", "2026-07-01"), "2026 Q3")
  expect_equal(first("gdp_growth", "2026-07-01"), "2026 Q2")
  expect_equal(first("gdp_growth", "2026-02-01"), "2025 Q4")
})

test_that("a report with scenarios only gives those", {
  local_reports()
  expect_warning(x <- quiet(boe_mpr_forecasts(c("cpi_inflation", "output_gap", "bank_rate"), "April", 2026)), "bank_rate")
  expect_equal(unique(x$date), as.Date("2026-04-01"))
  expect_false(anyNA(x$scenario))
  expect_equal(x$value[x$series == "output_gap" & x$horizon == "2026 Q4" & x$scenario == "April 2026 Scenario C"], -3.2)
})

test_that("a report from before the databank is read from the newest one", {
  # So that "the last 8 months" include July 2026 whenever this runs.
  local_reports()
  local_mocked_bindings(latest_databank = function(cache, central) databank(as.Date("2026-07-01"), cache))
  x <- quiet(boe_mpr_forecasts("bank_rate", "november", 2022))
  expect_equal(unique(x$date), as.Date("2022-11-01"))
  expect_error(quiet(boe_mpr_forecasts("bank_rate", "october", 2022)), "that year came out in November 2022")
  expect_error(quiet(boe_mpr_forecasts("output_gap", "november", 2022)), "no projections of \"output_gap\" for November 2022.*by year only")
})

test_that("the latest report is the newest one there is", {
  dir <- local_cache()
  months <- seq(as.Date(format(Sys.Date(), "%Y-%m-01")), by = "-1 month", length.out = 4L)
  there <- databank_name(months[4L])
  local_bank(stats::setNames(list(fixture("mpr-july-2026.zip")), sub("\\.zip$", "", there)))
  expect_equal(quiet(latest_databank(TRUE, central = FALSE))$report, months[4L])

  # With no website, the newest saved report is used, with a warning.
  local_bank_down()
  age_files(dir, days = 2)
  expect_warning(x <- quiet(latest_databank(TRUE, central = FALSE)), "newest saved copy")
  expect_equal(x$report, months[4L])

  local_cache()
  local_bank()
  expect_error(quiet(latest_databank(TRUE, central = FALSE)), "any of the last 8 months")
  expect_error(quiet(boe_mpr_forecasts(month = "november", year = 2026)), "no file at this address")
})

test_that("a tab, sheet or label that has gone is named", {
  local_reports()
  ask <- function() quiet(boe_mpr_forecasts("cpi_inflation", "july", 2026))
  expect_error(quiet(boe_mpr_forecasts("gdp_level", "july", 2026)), "no sheet named \"GDP level\"", class = "boe_layout_error")
  local({
    local_mocked_bindings(MPR_GROUPS = c(central = "Main projections", scenario = "Quarterly scenario"))
    expect_error(ask(), "no tab that starts with \"Main projections\"", class = "boe_layout_error")
  })
  local({
    local_mocked_bindings(MPR_HEADER = c(central = "Report", scenario = "Date"))
    expect_error(ask(), "starts with \"Report\"", class = "boe_layout_error")
  })
  local_mocked_bindings(MPR_BOOK = "Forecasts")
  expect_error(ask(), "no workbook named \"Forecasts\"", class = "boe_layout_error")
})
