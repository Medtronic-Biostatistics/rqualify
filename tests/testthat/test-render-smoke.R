test_that("both report templates use exported rqualify functions", {
  exports <- paste0("rqualify::", getNamespaceExports("rqualify"))
  for (ext in c("Rmd", "qmd")) {
    file <- system.file("qualify_r", paste0("R-validation.", ext), package = "rqualify")
    template <- readLines(file)
    calls <- unlist(regmatches(template, gregexpr("rqualify::+[[:alnum:]_.]+", template)))
    expect_identical(setdiff(calls, exports), character())
    expect_equal(sum(calls == "rqualify::run_validation_suite"), 8L)
  }
})

# Opt-in integration tests compile the real templates using short subprocess
# fixtures. The full installed-R test suites are intentionally not run in CI.
smoke_suite <- function(suite, folder_output) {
  # Replace only the code executed by each suite. Both renderers still call
  # the exported function and read the logs it produces.
  testthat::local_mocked_bindings(
    validation_suite_code = function(suite, folder_output) {
      if (suite == "basic") return("stop('deliberate smoke-test crash')")
      c(
        "options(echo = FALSE)",
        if (suite == "base_examples") {
          'writeLines(c("  comparing a to b ... NOTE", rep(c("1c1", "< old", "---", "> new"), 6L)))'
        },
        'writeLines("Test suite result: PASS")'
      )
    },
    .package = "rqualify"
  )
  rqualify::run_validation_suite(suite, folder_output)
}

smoke_template <- function(engine, path) {
  ext <- if (engine == "latex") "Rmd" else "qmd"
  template <- readLines(system.file("qualify_r", paste0("R-validation.", ext), package = "rqualify"))
  template <- gsub("rqualify::run_validation_suite", "smoke_suite", template, fixed = TRUE)
  fixture <- c("smoke_suite <-", deparse(smoke_suite))
  start <- grep("^```\\{r codeexec,", template)
  template <- append(template, fixture, after = start)
  input <- file.path(path, paste0("R-validation.", ext))
  writeLines(template, input)
  input
}

for (engine in c("latex", "quarto")) local({
  engine <- engine
  test_that(paste(engine, "template renders a PDF and preserves a crashed suite as FAIL"), {
    skip_if(Sys.getenv("RQUALIFY_RENDER_SMOKE") != "true", "Opt-in renderer integration test")
    tmp <- withr::local_tempdir()
    withr::local_dir(tmp)
    withr::local_options(tinytex.install_packages = FALSE)
    withr::local_envvar(QUARTO_R = file.path(R.home("bin"), "Rscript"),
                       R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
    dir.create(file.path(tmp, "IQ-OQ-TestOutput"))
    input <- smoke_template(engine, tmp)
    params <- list(system_text = system_report_text())
    if (engine == "latex") {
      rmarkdown::render(input, output_format = "latex_document", quiet = TRUE,
                        params = params, envir = new.env(parent = globalenv()))
      tinytex::pdflatex(file.path(tmp, "R-validation.tex"))
    } else {
      quarto::quarto_render(input, execute_params = params, quiet = TRUE, as_job = FALSE)
    }
    pdf <- file.path(tmp, "R-validation.pdf")
    expect_true(file.exists(pdf))
    expect_identical(readChar(pdf, nchars = 4L, useBytes = TRUE), "%PDF")
    full <- readLines("IQ-OQ-TestOutput/CMDFile2Out.txt")
    expect_equal(sum(full == "1c1"), 6L)
    excerpt <- readLines("IQ-OQ-TestOutput/CMDFile2Out-excerpt.txt")
    expect_equal(sum(excerpt == "1c1"), 2L)
    expect_true(any(grepl("16 lines omitted", excerpt)))
    summary <- read_validation_results(tmp)
    expect_identical(summary$status, "fail")
    expect_identical(summary$summary$test_results, c("PASS", "FAIL", rep("PASS", 6)))
    expect_identical(summary$summary$exit_status[2], 1L)
    expect_false(summary$summary$completed[2])
  })
})
