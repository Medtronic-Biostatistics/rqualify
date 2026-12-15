# Changelog

## rqualify 1.2.1

CRAN release: 2026-12-14

### Major changes

- Both report formats now show the operating system, system name, system
  release, R build platform, and R session time zone. The Installation
  Qualification section explains why system names and versions can
  differ on Windows, macOS, and Linux. All five values are available in
  `result$system` with `details = TRUE` and in `validation_result.rds`
  ([\#74](https://github.com/Medtronic-Biostatistics/rqualify/issues/74)).

- Exported and documented eight functions for preparing custom
  qualification reports. The report templates and vignette now call
  these functions directly, for example
  [`rqualify::run_validation_suite()`](https://medtronic-biostatistics.github.io/rqualify/reference/run_validation_suite.md).

### Minor changes

- Both report formats now show the `rqualify` version on the title page
  and cite the package with a link to CRAN in the Introduction. The
  results record the Git commit in `result$versions$rqualify_sha` when
  available.

- For file comparisons longer than 20 lines in passing suites, the PDF
  can show the first and last changes and the path to the complete log.
  Failed suites and comparisons with warnings or errors appear in full.

- Clarified the scope of installation and operational qualification in
  the README and vignettes. Added links to regulatory guidance and
  resources for assessing contributed R packages in the Background
  vignette.

## rqualify 1.2.0

CRAN release: 2026-10-09

### Major changes

- Qualification now requires a successful subprocess exit and an
  explicit PASS completion result.

- Summary checking now validates all eight expected suites, required
  columns, allowed statuses, and consistency with available execution
  evidence. Missing or malformed summaries cannot establish a successful
  qualification.

- Added `details = TRUE` to
  [`rqualify()`](https://medtronic-biostatistics.github.io/rqualify/reference/rqualify.md)
  to return overall status, per-suite evidence, report paths,
  timestamps, and R/tool versions. These results are also saved as
  `validation_result.rds`; the default return remains the output
  directory path.

- Quarto uses its bundled Pandoc and Typst without checking for or
  installing TinyTeX or standalone Pandoc. The selected R executable is
  passed to Quarto explicitly.

- Invalid engines, logical arguments, and output paths are rejected
  before setup. Dependency checks precede directory creation, allowing
  retries after a missing prerequisite is resolved.

### Minor changes

- Fixed the Windows CI test for TinyTeX PATH activation to use the
  native path separator and executable name.

- Both report formats now share execution and result-classification
  functions. Subprocess scripts and logs are retained, and paths
  containing spaces or quotes are handled safely.

- Added regression tests for subprocess failures, malformed summaries,
  engine-specific prerequisites, retries, tool discovery, and structured
  results. Added opt-in PDF rendering smoke tests for both templates and
  a dedicated CI workflow using short failure fixtures.

- Expanded test coverage for tool-version metadata, all six package test
  suites, subprocess diagnostics, template and directory failures, and
  missing renderers.

- Clarified that core system tests use `scope = "basic"`; development
  and internet scopes are not run. Updated the templates, function
  documentation, and vignettes to describe the actual checks and
  results.

- Added a light, dark, and automatic theme selector to the pkgdown
  website, with code highlighting for both light and dark modes.

## rqualify 1.1.0

CRAN release: 2026-08-28

### Major changes

- Support for report generation via quarto and typst, enabling RStudio
  users to run a report without having to install tinytex or pandoc
  (quarto, pandoc and typst are included in the RStudio installation).

### Minor changes

- Added several functions to increase modularity and allow for easier
  development of unit tests.

- Added several unit tests for the new functions.

## rqualify 1.0.2

CRAN release: 2026-04-16

### Major changes

- None.

### Minor changes

- Altered rqualify code to include on.exit calls for resetting locale
  and env settings, and the working directory in response to additional
  CRAN comments, core functionality remained unchanged.

## rqualify 1.0.1

### Major changes

- None.

### Minor changes

- Altered rqualify function example and vignette in response to CRAN
  comments, core functionality remained unchanged.

## rqualify 1.0.0

### Major changes

- Initial release for CRAN.
