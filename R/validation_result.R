command_version <- function(command, args = "--version") {
  if (!length(command) || is.na(command) || !nzchar(command)) return(NA_character_)
  output <- tryCatch(suppressWarnings(system2(command, args, stdout = TRUE, stderr = TRUE)),
                     error = function(e) character())
  status <- attr(output, "status")
  if (!length(output) || (!is.null(status) && status != 0L)) return(NA_character_)
  output[1]
}

# Use the installed package metadata. The working directory may be an unrelated project.
rqualify_sha <- function(description) {
  for (field in c("RemoteSha", "GithubSHA1", "git_last_commit")) {
    sha <- description[[field]]
    if (length(sha) && grepl("^([[:xdigit:]]{7,40}|[[:xdigit:]]{64})$", sha)) return(sha)
  }
  NA_character_
}

#' @rdname validation_tool_versions
#' @param versions List returned by \code{validation_tool_versions()} or
#'   the \code{versions} entry of a saved qualification result.
#' @param description Package metadata for the version being cited. Defaults
#'   to the installed copy of \pkg{rqualify}.
#' @export
rqualify_report_text <- function(versions, description = utils::packageDescription("rqualify")) {
  # Local source installations may have no publication or packaging date.
  ref <- suppressWarnings(utils::citation(auto = description))
  if (!length(ref$year) || is.na(ref$year)) ref$year <- "n.d."
  ref$key <- "rqualify"
  citation <- utils::citeNatbib("rqualify", ref, abbreviate = FALSE,
                                bibpunct = c("(", ")", ";", "a", ",", ","))
  authors <- tools::bibstyle("JSS", .default = FALSE)$authorList(ref)
  reference <- sprintf("%s (%s). *%s*. R package version %s. <https://CRAN.R-project.org/package=rqualify>.",
                       authors, ref$year, ref$title, versions$rqualify)
  list(version = versions$rqualify, citation = citation, reference = reference)
}

#' Identify and cite the software used for a qualification report
#'
#' Record software versions for the selected report format and prepare the
#' package citation used in the report.
#'
#' @param engine Report format. Use \code{"latex"} for R Markdown and
#'   LaTeX or \code{"quarto"} for Quarto and Typst.
#'
#' @return \code{validation_tool_versions()} returns a named list of R,
#'   \pkg{rqualify}, and rendering tool versions, the R installation path,
#'   and the package Git commit when available. For Quarto the list also
#'   includes the Quarto path. Unavailable version information is \code{NA}.
#'
#'   \code{rqualify_report_text()} returns a list containing the package
#'   \code{version}, an in-text \code{citation}, and a Markdown \code{reference}.
#'
#' @examples
#' versions <- validation_tool_versions("latex")
#' software <- rqualify_report_text(versions)
#' software$citation
#'
#' @order 1
#' @export
validation_tool_versions <- function(engine) {
  description <- utils::packageDescription("rqualify")
  versions <- list(
    R = as.character(getRversion()), R_home = normalizePath(R.home(), winslash = "/"),
    rqualify = description$Version, rqualify_sha = rqualify_sha(description),
    pandoc = NA_character_, latex = NA_character_, quarto = NA_character_, typst = NA_character_
  )
  if (engine == "quarto") {
    binary <- quarto::quarto_path()
    versions$quarto_path <- binary
    versions$quarto <- command_version(binary)
    versions$pandoc <- command_version(binary, c("pandoc", "--version"))
    versions$typst <- command_version(binary, c("typst", "--version"))
  } else {
    versions$pandoc <- as.character(rmarkdown::pandoc_version())
    versions$latex <- command_version(find_pdflatex())
  }
  versions
}

collect_validation_result <- function(paths, engine, versions, started, system_info) {
  checked <- read_validation_results(paths$path_rvalidation)
  existing <- function(name) {
    path <- file.path(paths$path_rvalidation, name)
    if (file.exists(path)) path else NULL
  }
  structure(list(
    status = checked$status,
    summary = checked$summary,
    output_dir = paths$path_rvalidation,
    files = list(
      source = existing(if (engine == "latex") "R-validation.Rmd" else "R-validation.qmd"),
      latex = existing("R-validation.tex"),
      pdf = existing("R-validation.pdf"),
      summary = existing("IQ-OQ-TestOutput/test_summary.csv"),
      metadata = file.path(paths$path_rvalidation, "validation_result.rds")
    ),
    engine = engine,
    core_test_scope = "basic",
    versions = versions,
    system = system_info,
    started_at = started,
    finished_at = Sys.time()
  ), class = c("rqualify_result", "list"))
}
