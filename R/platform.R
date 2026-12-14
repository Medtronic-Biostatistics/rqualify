#' Thin wrappers around `.Platform` to keep platform detection mockable
#'
#' These exist solely so tests can stub OS-specific branches via
#' [testthat::local_mocked_bindings()] — `.Platform` itself is a base-R
#' constant and not mockable.
#'
#' @return `os_type()` returns `"windows"` or `"unix"`; `path_sep()`
#'   returns the platform path separator (`";"` on Windows, `":"` elsewhere).
#'
#' @keywords internal
#' @noRd
os_type <- function() {
  .Platform$OS.type
}

#' @rdname os_type
#' @noRd
path_sep <- function() {
  .Platform$path.sep
}

#' Thin wrapper around `base::dir.exists()` for mockability in tests.
#'
#' @keywords internal
#' @noRd
dir_exists <- function(paths) {
  dir.exists(paths)
}

# utils::osVersion is the value printed under "Running under" by sessionInfo().
validation_system_info <- function(running = utils::osVersion, info = Sys.info(),
                                   platform = R.version$platform) {
  # A test process inherits TZ even if the calling R session has cached a
  # different system time zone.
  time_zone <- Sys.getenv("TZ")
  if (!nzchar(time_zone)) time_zone <- Sys.timezone()
  list(
    operating_system = as.character(running)[1L],
    sysname = unname(info["sysname"]),
    release = unname(info["release"]),
    r_platform = platform,
    time_zone = time_zone
  )
}

#' @rdname system_report_text
#' @param sysname System name, for example \code{Sys.info()[["sysname"]]}.
#' @export
system_explanation <- function(sysname) {
  switch(sysname,
    Darwin = "Darwin is the system name for macOS. The Darwin kernel and macOS use different release numbers.",
    Linux = "The system release identifies the Linux kernel. The Linux distribution has its own name and version number.",
    Windows = "Windows 10 and Windows 11 share the internal version number 10.0. The system release can therefore begin with 10 on a computer running Windows 11.",
    "The operating system and the underlying system software can use different names and release numbers."
  )
}

#' Format system information for a qualification report
#'
#' Prepare the operating system, system name and release, R build platform,
#' and session time zone for display in R Markdown or Quarto.
#'
#' @param info Named list of system details, such as the \code{system} entry
#'   returned by \code{\link{rqualify}()} with \code{details = TRUE}.
#'   Defaults to the current R session.
#'
#' @return \code{system_report_text()} returns a list with the same names as
#'   \code{info}, with Markdown punctuation escaped and missing or empty
#'   values shown as \code{"Not reported"}.
#'
#'   \code{system_explanation()} returns a character string explaining how
#'   the system name and release relate to the operating system.
#'
#' @examples
#' info <- system_report_text()
#' writeLines(strwrap(system_explanation(info$sysname), width = 65))
#'
#' @order 1
#' @export
system_report_text <- function(info = validation_system_info()) {
  # Quarto parameters cannot contain NA. Keep missing values in the saved results.
  lapply(info, function(value) {
    if (!length(value) || is.na(value) || !nzchar(trimws(value))) return("Not reported")
    gsub("(?=[[:punct:]])(?![().,:/-])", "\\\\", value, perl = TRUE)
  })
}
