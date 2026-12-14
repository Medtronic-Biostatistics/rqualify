# Run and summarise R qualification tests

These functions support custom qualification reports. Use
[`rqualify()`](https://medtronic-biostatistics.github.io/rqualify/reference/rqualify.md)
to generate a complete report.

## Usage

``` r
run_validation_suite(suite, folder_output)

summarise_validation_runs(runs)

validation_output(code_block, file_prefix, folder_output)

suite_report_file(run)
```

## Arguments

- suite:

  Name of the suite to run. Use `"iq"` to check that a fresh R session
  starts and completes successfully, or `"basic"` for R's basic system
  tests. For package suites, combine `"base_"` or `"recommended_"` with
  `"examples"`, `"vignettes"`, or `"tests"`. For example,
  `"recommended_tests"` runs the tests supplied with the recommended
  packages.

- folder_output:

  Existing, writable directory for the R scripts and logs. Use a fresh
  directory for each qualification. Running the same suite again
  replaces its script and log.

- runs:

  List of results from `run_validation_suite()`, one for each of the
  eight suites, in any order.

- code_block:

  Character vector of R code to run in a fresh R session. Use only
  trusted code.

- file_prefix:

  File name prefix for the script and its output. For example,
  `"sysinfo"` produces `sysinfo.R` and `sysinfoOut.txt`.

- run:

  Result of `run_validation_suite()` with its log in `IQ-OQ-TestOutput`
  under the current working directory.

## Value

`run_validation_suite()` returns a list containing the suite name,
output, exit status, completion indicator, system and test results,
paths to the script and log, and elapsed time in seconds.

`summarise_validation_runs()` returns a data frame with one row per
suite in report order. The system result is `NA` for `"iq"`.

`validation_output()` returns the output of the supplied R code as a
character vector. It stops with an error if the R session fails.

`suite_report_file()` returns the relative path to the log or to an
excerpt for a passing suite with long file comparisons. The original log
is retained.

## Examples

``` r
folder <- tempfile()
dir.create(folder)
iq <- run_validation_suite("iq", folder)
iq$test_results
#> [1] "PASS"
unlink(folder, recursive = TRUE)
```
