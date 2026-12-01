# CRAN submission comments: boe 0.4.1

## Reason for this submission

Bug-fix release. A download that fails with an HTTP error status (for
example a 404 after the Bank of England moves a file) is now reported
with the status code and URL, instead of telling the user to check
their internet connection. All five download paths now share one
helper. Details in NEWS.md.

## R CMD check results

0 errors | 0 warnings | 2 notes (`R CMD check --as-cran --run-donttest`
with the remote incoming checks, R 4.5.2, macOS):

* Examples with elapsed time over 5 s: the `\donttest{}` example for
  `boe_mpr_forecasts()` downloads a Monetary Policy Report workbook
  (under 1 s of CPU; the rest is the network).
* HTML Tidy on this machine is too old to validate the HTML manual.

## Notes for CRAN reviewers

* Network examples are wrapped in `\donttest{}` (lightweight calls) or
  `\dontrun{}` (slow multi-decade archive downloads); tests use
  `skip_on_cran()` and `skip_if_offline()`.
* In examples, caching is redirected to `tempdir()`, so no files are
  written to the user's home filespace.

## Downstream dependencies

None on CRAN.
