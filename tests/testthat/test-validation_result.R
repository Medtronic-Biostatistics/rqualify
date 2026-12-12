test_that("system details identify the running OS separately from the R build", {
  info <- validation_system_info()
  expect_identical(info, list(
    operating_system = as.character(utils::sessionInfo()$running)[1L],
    sysname = Sys.info()[["sysname"]],
    release = Sys.info()[["release"]],
    r_platform = R.version$platform,
    time_zone = if (nzchar(Sys.getenv("TZ"))) Sys.getenv("TZ") else Sys.timezone()
  ))
  expect_match(system_explanation("Darwin"), "Darwin kernel")
  expect_match(system_explanation("Linux"), "Linux kernel")
  expect_match(system_explanation("Windows"), "Windows 11")
  expect_identical(system_explanation("SunOS"), system_explanation(NA_character_))
})

test_that("the system time zone is recorded when TZ is unset", {
  withr::local_envvar(TZ = NA_character_)
  local_mocked_bindings(Sys.timezone = function() "Europe/London", .package = "base")
  expect_identical(validation_system_info()$time_zone, "Europe/London")
})

test_that("missing and special values are formatted only for the report", {
  info <- validation_system_info(NULL, c(sysname = "Linux", release = " "), "x86_64-pc-linux-gnu")
  text <- system_report_text(info)
  expect_identical(text$operating_system, "Not reported")
  expect_identical(text$release, "Not reported")
  expect_identical(text$r_platform, "x86\\_64-pc-linux-gnu")
  expect_identical(info$operating_system, NA_character_)
  expect_identical(info$r_platform, "x86_64-pc-linux-gnu")
})

test_that("the software reference uses the recorded version, package authors, and citation year", {
  description <- utils::packageDescription("rqualify")
  description[["Date/Publication"]] <- "2024-10-09 12:00:00 UTC"
  versions <- list(rqualify = "1.2.3.9000", rqualify_sha = strrep("0123456789", 4))
  description$RemoteType <- "github"
  description$RemoteHost <- "api.github.com"
  description$RemoteSha <- versions$rqualify_sha
  software <- rqualify_report_text(versions, description)
  expect_identical(software$version, versions$rqualify)
  expect_identical(software$citation, "(Musgrove, Hickey, and Schwartz, 2024)")
  expect_match(software$reference, "Musgrove D, Hickey G, Schwartz M (2024)", fixed = TRUE)
  expect_match(software$reference, description$Title, fixed = TRUE)
  expect_match(software$reference, "R package version 1.2.3.9000.", fixed = TRUE)
  expect_match(software$reference, "<https://CRAN.R-project.org/package=rqualify>", fixed = TRUE)
  expect_false(any(grepl(versions$rqualify_sha, unlist(software), fixed = TRUE)))
  expect_false(any(grepl("commit", unlist(software), ignore.case = TRUE)))

  description$RemoteSha <- NULL
  versions$rqualify_sha <- NA_character_
  expect_identical(rqualify_report_text(versions, description), software)

  description[c("Date/Publication", "Date", "Packaged")] <- NULL
  expect_silent(undated <- rqualify_report_text(versions, description))
  expect_match(undated$citation, "n.d.", fixed = TRUE)
  expect_match(undated$reference, "(n.d.)", fixed = TRUE)
})

test_that("the Git commit comes from the installed package when available", {
  sha <- strrep("abcdef01", 5)
  expect_identical(rqualify_sha(list(RemoteSha = sha, GithubSHA1 = "abcdef0")), sha)
  expect_identical(rqualify_sha(list(GithubSHA1 = sha)), sha)
  expect_identical(rqualify_sha(list(git_last_commit = sha)), sha)
  expect_identical(rqualify_sha(list(RemoteSha = "HEAD")), NA_character_)
  expect_identical(rqualify_sha(list()), NA_character_)
})

test_that("version probes use the first output line and reject failed commands", {
  r <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "R.exe" else "R")
  expect_true(startsWith(command_version(r), R.version$version.string))
  for (command in list(NULL, NA_character_, "")) {
    expect_identical(command_version(command), NA_character_)
  }
  tmp <- withr::local_tempdir()
  expect_identical(command_version(file.path(tmp, "missing-executable")), NA_character_)

  for (code in list(
    "q(status = 0L)",
    c('cat("misleading version 1.0\\n")', "q(status = 1L)")
  )) {
    script <- file.path(tmp, "version probe.R")
    writeLines(code, script)
    expect_identical(command_version(r, c("--vanilla", "--slave", shQuote(paste0("--file=", script)))), NA_character_)
  }
  local_mocked_bindings(system2 = function(...) stop("cannot start command"), .package = "base")
  expect_identical(command_version(r), NA_character_)
})

test_that("Quarto version metadata comes from its selected bundled tools", {
  binary <- "/Selected Tools/quarto"
  seen <- list()
  local_mocked_bindings(quarto_path = function() binary, .package = "quarto")
  local_mocked_bindings(
    command_version = function(command, args = "--version") {
      seen[[length(seen) + 1L]] <<- list(command = command, args = args)
      switch(args[1], "--version" = "1.8.0", pandoc = "pandoc 3.6", typst = "typst 0.13")
    },
    find_pdflatex = function() stop("must not inspect LaTeX")
  )
  result <- validation_tool_versions("quarto")
  expect_identical(result$quarto_path, binary)
  expect_identical(result$quarto, "1.8.0")
  expect_identical(result$pandoc, "pandoc 3.6")
  expect_identical(result$typst, "typst 0.13")
  expect_identical(result$latex, NA_character_)
  expect_identical(vapply(seen, `[[`, character(1), "command"), rep(binary, 3))
  expect_identical(lapply(seen, `[[`, "args"), list("--version", c("pandoc", "--version"), c("typst", "--version")))
  expect_identical(result$R, as.character(getRversion()))
  expect_identical(result$R_home, normalizePath(R.home(), winslash = "/"))
  expect_identical(result$rqualify, as.character(utils::packageVersion("rqualify")))
  expect_identical(result$rqualify_sha, rqualify_sha(utils::packageDescription("rqualify")))
})

test_that("LaTeX version metadata records unavailable optional tools", {
  local_mocked_bindings(pandoc_version = function() numeric_version("3.6.1"), .package = "rmarkdown")
  local_mocked_bindings(find_pdflatex = function() "")
  result <- validation_tool_versions("latex")
  expect_identical(result$pandoc, "3.6.1")
  expect_identical(result$latex, NA_character_)
  expect_identical(result$quarto, NA_character_)
  expect_identical(result$typst, NA_character_)

  local_mocked_bindings(
    find_pdflatex = function() "/existing/pdflatex",
    command_version = function(command, args = "--version") {
      expect_identical(command, "/existing/pdflatex")
      "pdfTeX 3.141592653"
    }
  )
  expect_identical(validation_tool_versions("latex")$latex, "pdfTeX 3.141592653")
})

test_that("result metadata only reports artifacts that exist", {
  tmp <- withr::local_tempdir()
  paths <- list(path_rvalidation = tmp)
  versions <- list(R = as.character(getRversion()))
  started <- Sys.time()
  system_info <- validation_system_info()
  result <- collect_validation_result(paths, "latex", versions, started, system_info)
  expect_identical(result$status, "missing")
  expect_null(result$summary)
  expect_null(result$files$source)
  expect_null(result$files$latex)
  expect_null(result$files$pdf)
  expect_null(result$files$summary)

  file.create(file.path(tmp, c("R-validation.qmd", "R-validation.pdf")))
  write_test_summary(tmp)
  result <- collect_validation_result(paths, "quarto", versions, started, system_info)
  expect_identical(result$status, "ok")
  expect_identical(result$files$source, file.path(tmp, "R-validation.qmd"))
  expect_identical(result$files$pdf, file.path(tmp, "R-validation.pdf"))
  expect_identical(result$files$summary, file.path(tmp, "IQ-OQ-TestOutput", "test_summary.csv"))
  expect_identical(result$files$metadata, file.path(tmp, "validation_result.rds"))
  expect_identical(result$versions, versions)
  expect_identical(result$started_at, started)
  expect_gte(result$finished_at, started)
})
