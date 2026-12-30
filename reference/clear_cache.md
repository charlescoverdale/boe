# Delete the saved copies of Bank of England files

Every download is saved in `tools::R_user_dir("boe", "cache")`, or in
the folder set with `options(boe.cache_dir = )`. In a folder of your
own, only files that boe saved are deleted.

## Usage

``` r
clear_cache(max_age_days = NULL)
```

## Arguments

- max_age_days:

  Delete only copies older than this many days. The default, `NULL`,
  deletes them all.

## Value

The number of files deleted, invisibly.

## Examples

``` r
op <- options(boe.cache_dir = file.path(tempdir(), "boe"))
clear_cache(max_age_days = 7)
#> Deleted 0 saved files from /tmp/RtmpJf56Ds/boe.
options(op)
```
