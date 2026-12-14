comparison_run <- function(output, status = "PASS") {
  list(output = output, test_results = status, log = "IQ-OQ-TestOutput/CMDFile1Out.txt")
}

test_that("a long PDF comparison keeps both end changes and the full log", {
  tmp <- withr::local_tempdir()
  withr::local_dir(tmp)
  dir.create("IQ-OQ-TestOutput")
  heading <- "  comparing 'reg-plot.pdf' to 'reg-plot.pdf.save' ..."
  first <- c("6811c6811", "< 254.61", "---", "> 254.60")
  middle <- c(unlist(lapply(1:93, function(i) {
    c(paste0(i, "c", i), "< old", "---", "> new")
  })), "7102,7103c7102,7103", "< a", "< b", "---", "> c", "> d")
  last <- c("7143c7143", "< 513.52", "---", "> 513.57")
  after <- c("  running code in 'reg-S4.R'", "Test suite result: PASS")
  log <- c(paste0(heading, first[1]), first[-1], middle, last, "DIFFERED", after)
  run <- comparison_run(log)
  writeLines(log, run$log)
  before <- tools::md5sum(run$log)
  excerpt <- suite_report_file(run)
  expect_false(identical(excerpt, run$log))
  expect_identical(readLines(excerpt), c(
    paste(heading, "DIFFERED"), first, "  [... 378 lines omitted ...]", last,
    paste("  Complete output:", run$log), after
  ))
  expect_identical(tools::md5sum(run$log), before)
  expect_identical(run$output, log)
})

test_that("the 20-line limit applies separately to each comparison", {
  heading <- "  comparing 'a.Rout' to 'a.Rout.save' ... NOTE"
  change <- c("  5c5", "  < old", "  ---", "  > new")
  single <- c(heading, change)
  expect_identical(suite_report_lines(comparison_run(single)), single)
  short <- c(heading, rep(change, 5L))
  first <- c("  1,2d0", "  < line one", "  < line two")
  last <- c("  9a8", "  > final line")
  long <- c(heading, first, rep(change, 4L), last)
  run <- comparison_run(c(short, long, "Warning: inspect output", long, short))
  shown <- c(heading, first, "  [... 16 lines omitted ...]", last,
             paste("  Complete output:", run$log))
  expect_identical(suite_report_lines(run), c(short, shown, "Warning: inspect output", shown, short))
  expect_identical(suite_report_file(comparison_run(short)), run$log)
})

test_that("diagnostics, failures, and incomplete or unfamiliar comparisons remain intact", {
  heading <- "  comparing 'a' to 'b' ..."
  change <- c("1c1", "< old", "---", "> new")
  long <- rep(change, 6L)
  for (message in c("< Warning: check", "> Error in f()", "> FAILED", "< Execution halted")) {
    diagnostic <- change
    diagnostic[if (startsWith(message, "<")) 2L else 4L] <- message
    x <- c(heading, long, diagnostic, long)
    expect_identical(suite_report_lines(comparison_run(x)), x)
  }
  for (x in list(
    long,
    c("  comparing 'a' to 'b' ... ERROR", long),
    c(heading, long, "10,13c10", "< incomplete", "---", "> b"),
    c(heading, long, "12c12", "< old", "---"),
    c(heading, "0a1,25", rep("> added", 25L), change)
  )) expect_identical(suite_report_lines(comparison_run(x)), x)
  failed <- comparison_run(c(heading, long, "Test suite result: FAIL"), "FAIL")
  expect_identical(suite_report_lines(failed), failed$output)
})
