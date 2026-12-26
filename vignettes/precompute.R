# The guides, the showcase article and the README need the Bank of England's
# files, which R CMD check must not depend on. So they are run here, by hand, and
# the results are committed. After changing a .orig file or README.Rmd, or for
# new data, run from the package root:
#
#   Rscript vignettes/precompute.R
#
# Then read the results: text about the numbers may need changing too.

pkgload::load_all(".", quiet = TRUE, helpers = FALSE)
if (is.null(getOption("boe.cache_dir"))) options(boe.cache_dir = tempfile("boe_"))
options(httr2_progress = FALSE)

knit_in <- function(dir, guide) {
  old <- setwd(dir)
  on.exit(setwd(old))
  knitr::knit(paste0(guide, ".Rmd.orig"), paste0(guide, ".Rmd"), quiet = TRUE,
              envir = new.env(parent = globalenv()))
}
for (guide in c("boe", "monetary-policy", "yield-curves")) knit_in("vignettes", guide)
knit_in("vignettes/articles", "uk-rates")
knitr::knit("README.Rmd", "README.md", quiet = TRUE, envir = new.env(parent = globalenv()))
