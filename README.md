# rqualify <a href="https://medtronic-biostatistics.github.io/rqualify/"><img src="man/figures/logo.png" alt="rqualify website" align="right" height="140"/></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/Medtronic-Biostatistics/rqualify/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/Medtronic-Biostatistics/rqualify/actions/workflows/R-CMD-check.yaml) [![Codecov test coverage](https://codecov.io/gh/Medtronic-Biostatistics/rqualify/graph/badge.svg)](https://app.codecov.io/gh/Medtronic-Biostatistics/rqualify) [![CRAN_Status_Badge](https://www.r-pkg.org/badges/version-last-release/rqualify)](https://cran.r-project.org/package=rqualify) [![](http://cranlogs.r-pkg.org/badges/rqualify)](https://CRAN.R-project.org/package=rqualify) [![](https://cranlogs.r-pkg.org/badges/grand-total/rqualify)](https://CRAN.R-project.org/package=rqualify) [![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.19617153.svg)](https://doi.org/10.5281/zenodo.19617153)

<!-- badges: end -->

## Installation

You can install the package via CRAN:

```r
install.packages("rqualify")
```

The package can also be installed from this Github repository using the following:

```r
# If needed install.packages("remotes")
remotes::install_github("Medtronic-Biostatistics/rqualify")
```

## Purpose

The `rqualify` package automates the Installation Qualification (IQ) and Operational Qualification (OQ) of R installations. It generates a report documenting the computing environment and the results of tests on R and its base and recommended packages.

The report supports software validation in regulated settings, including clinical trials. Assessment of contributed R packages and validation of study-specific analyses are outside its scope.

See the [Background vignette](https://medtronic-biostatistics.github.io/rqualify/articles/background.html) for regulatory context and related resources.

## R Software Qualification

To generate the qualification report, you can install Pandoc and TinyTeX before running `rqualify()`.

```r
library(rqualify)

# Install and activate Pandoc
pandoc::pandoc_install()
pandoc::pandoc_activate()

# Install the TinyTeX bundle plus the grfext package
tinytex::install_tinytex(bundle="TinyTeX",
                force=FALSE,
                extra_packages="grfext")
              
rqualify(path_save     = tempdir(),
         setup_tinytex = FALSE,
         setup_pandoc  = FALSE)
```

Alternatively, `rqualify()` can install Pandoc and TinyTeX for you.

```r
library(rqualify)
rqualify(path_save = tempdir())
```

You can also generate the report using Quarto, including from within RStudio.

```r
library(rqualify)
rqualify(path_save     = tempdir(),
         setup_tinytex = FALSE,
         setup_pandoc  = FALSE,
         engine        = "quarto")
```

In any case, ensure that the `path_save` location does not already include a folder named `R-validation`. See `?rqualify` for more info.

Pass `details = TRUE` to return the overall status, per-suite results, report paths, system information, and tool versions. The `system` entry lists the operating system, system name, system release, R build platform, and R session time zone shown in the report. The same results are saved as `validation_result.rds` in the output folder. A status of `"ok"` requires a complete, valid summary with all tests passing.

For lengthy file comparisons, the PDF shows the first and last changes and points to the full log in `IQ-OQ-TestOutput`. Failed suites are shown in full.

The title page shows the `rqualify` version (`result$versions$rqualify`). The Introduction cites the package and links to CRAN.

Quarto uses its bundled Pandoc and Typst; the TinyTeX and Pandoc setup arguments apply only to the LaTeX engine. Existing tools are reused when available.

## Special Thanks

We would like to thank [Marc Schwartz](https://github.com/marcschwartz/) for allowing us to modify [R-IQ-OQ](https://github.com/marcschwartz/R-IQ-OQ) into the RMarkdown file made available by this package. As the original code was released under the GNU GPL version 2 license, we are adhering to the licensing and releasing this package under GNU GPL version 2 as well.
