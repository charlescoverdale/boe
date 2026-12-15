# Pre-render the pkgdown showcase article, which reads the Bank of England
# yield curve archive, the IADB and the MPR databank.
#
# Run from the package root:
#   Rscript vignettes/precompute.R
#
# This knits each .Rmd.orig into the .Rmd that pkgdown renders. Figures
# are written to vignettes/articles/figures/ and committed with the .Rmd.
# vignettes/articles is .Rbuildignored, so none of this reaches CRAN.

library(knitr)

# Knit from each file's own folder so figures land beside it.
orig_files <- list.files("vignettes", pattern = "\\.Rmd\\.orig$",
                         full.names = TRUE, recursive = TRUE)

for (orig in orig_files) {
  message("Rendering ", orig)
  withr::with_dir(dirname(orig), {
    dir.create("figures", showWarnings = FALSE)
    knit(basename(orig), output = sub("\\.orig$", "", basename(orig)))
  })
}

message("Done. Commit the .Rmd files and their figures/ directories.")
