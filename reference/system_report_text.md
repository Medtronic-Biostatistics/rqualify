# Format system information for a qualification report

Prepare the operating system, system name and release, R build platform,
and session time zone for display in R Markdown or Quarto.

## Usage

``` r
system_report_text(info = validation_system_info())

system_explanation(sysname)
```

## Arguments

- info:

  Named list of system details, such as the `system` entry returned by
  [`rqualify()`](https://medtronic-biostatistics.github.io/rqualify/reference/rqualify.md)
  with `details = TRUE`. Defaults to the current R session.

- sysname:

  System name, for example `Sys.info()[["sysname"]]`.

## Value

`system_report_text()` returns a list with the same names as `info`,
with Markdown punctuation escaped and missing or empty values shown as
`"Not reported"`.

`system_explanation()` returns a character string explaining how the
system name and release relate to the operating system.

## Examples

``` r
info <- system_report_text()
writeLines(strwrap(system_explanation(info$sysname), width = 65))
#> The system release identifies the Linux kernel. The Linux
#> distribution has its own name and version number.
```
