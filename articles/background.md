# Background

## What the report covers

The `rqualify` report documents a specific R installation and the
results of post-installation testing. It builds on Marc Schwartz’s
[R-IQ-OQ](https://github.com/marcschwartz/R-IQ-OQ) and has two parts.

- **Installation Qualification (IQ)** records the R version,
  installation path, operating system, and other details of the
  computing environment.
- **Operational Qualification (OQ)** runs R’s basic system tests and the
  examples, vignettes, and tests supplied with base and recommended
  packages.

The [R Installation and Administration
manual](https://cran.r-project.org/doc/manuals/r-release/R-admin.html)
describes post-installation testing in Sections 2.8 and 3.3. See
[Qualification
Details](https://medtronic-biostatistics.github.io/rqualify/articles/details.md)
for the tests that `rqualify` runs and an example report.

Organizations can use the report as evidence under their standard
operating procedures. A passing result applies to the tests run on that
installation. Assessing contributed packages and validating
study-specific analyses are separate activities.

## Regulatory context

[Section 5.8 of ICH
E9](https://www.fda.gov/media/71336/download#page=37) recommends using
reliable software for data management and statistical analysis.
Documentation of appropriate software testing procedures should be
available.

The FDA’s [Statistical Software Clarifying
Statement](https://www.fda.gov/media/161196/download) explains that the
agency does not require specific statistical software. It recommends
that sponsors document the software used for statistical analyses in the
submission, including the version and build. Neither ICH E9 nor the FDA
statement prescribes a particular IQ/OQ procedure.

For EU clinical trials of medicinal products, the [EMA notice to
sponsors](https://www.ema.europa.eu/en/documents/regulatory-procedural-guideline/notice-sponsors-validation-qualification-computerised-systems-used-clinical-trials_en.pdf)
distinguishes qualification from validation. Qualification verifies
system functionality. Validation establishes and documents whether the
system consistently meets specified requirements throughout its life
cycle.

The R Foundation’s [R: Regulatory Compliance and Validation
Issues](https://www.r-project.org/doc/R-FDA.pdf) discusses the role of
qualification in software validation (Section 5) and explains how users
can run R’s tests to check their own installation (Section 6.3). Its
companion document, [R: Software Development Life
Cycle](https://www.r-project.org/doc/R-SDLC.pdf), describes how R is
developed, tested, released, and maintained.

## Related resources

The [R Validation Hub](https://pharmar.org/) white paper discusses
[system qualification in Section
5](https://pharmar.org/white-paper/#5-system-qualification) and proposes
a [framework for assessing individual packages in Section
6](https://pharmar.org/white-paper/#6-a-proposed-r-package-risk-assessment-framework).
The Hub’s [`riskmetric`](https://pharmar.github.io/riskmetric/) package
and its successor, [`val.meter`](https://pharmar.github.io/val.meter/),
provide information on package maintenance, documentation, and testing
to help users assess contributed packages for their intended use.
