# Identify and cite the software used for a qualification report

Record software versions for the selected report format and prepare the
package citation used in the report.

## Usage

``` r
validation_tool_versions(engine)

rqualify_report_text(
  versions,
  description = utils::packageDescription("rqualify")
)
```

## Arguments

- engine:

  Report format. Use `"latex"` for R Markdown and LaTeX or `"quarto"`
  for Quarto and Typst.

- versions:

  List returned by `validation_tool_versions()` or the `versions` entry
  of a saved qualification result.

- description:

  Package metadata for the version being cited. Defaults to the
  installed copy of rqualify.

## Value

`validation_tool_versions()` returns a named list of R, rqualify, and
rendering tool versions, the R installation path, and the package Git
commit when available. For Quarto the list also includes the Quarto
path. Unavailable version information is `NA`.

`rqualify_report_text()` returns a list containing the package
`version`, an in-text `citation`, and a Markdown `reference`.

## Examples

``` r
versions <- validation_tool_versions("latex")
software <- rqualify_report_text(versions)
software$citation
#> [1] "(Musgrove, Hickey, and Schwartz, 2026)"
```
