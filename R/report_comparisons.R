# A normal diff groups each change under a line range such as 42c42 or 7,8d6.
# Check the ranges against the actual lines before omitting anything.
complete_change <- function(lines) {
  header <- lines[1L]
  ranges <- strsplit(header, "[acd]")[[1L]]
  counts <- vapply(strsplit(ranges, ",", fixed = TRUE), function(x) {
    x <- as.numeric(x)
    x[length(x)] - x[1L] + 1
  }, numeric(1))
  old <- if (grepl("a", header)) 0 else counts[1L]
  new <- if (grepl("d", header)) 0 else counts[2L]
  change <- grepl("c", header)
  if (any(!is.finite(counts) | counts < 1) ||
      length(lines) != 1 + old + change + new) return(FALSE)
  identical(substring(lines[-1L], 1L, 2L),
            c(rep("< ", old), if (change) "--", rep("> ", new)))
}

# Only abbreviate the comparison itself. R sometimes prints the first change
# on the same line as the file names, and sometimes indents the entire diff.
shorten_comparison <- function(lines, log) {
  command <- "^[0-9]+(,[0-9]+)?[acd][0-9]+(,[0-9]+)?$"
  if (length(lines) <= 20L) return(lines)
  heading <- sub("[.]{3}[[:space:]]*[0-9].*$", "...", lines[1L])
  if (!grepl("[.]{3}[[:space:]]*(NOTE|DIFFERED)?$", heading)) return(lines)
  body <- lines[-1L]
  if (heading != lines[1L]) {
    body <- c(substring(lines[1L], nchar(heading) + 1L), body)
  }
  text <- trimws(body, which = "left")
  starts <- grepl(command, text)
  other <- which(!starts & !grepl("^(< |> |---$)", text))
  n <- if (length(other)) other[1L] - 1L else length(body)
  if (n <= 20L) return(lines)
  changes <- which(starts[seq_len(n)])
  if (length(changes) < 3L || changes[1L] != 1L) return(lines)
  diff <- text[seq_len(n)]
  if (any(grepl("\\b(errors?|warnings?|fail(ed|ures?)?|fatal|execution halted)\\b",
                diff, ignore.case = TRUE))) return(lines)
  groups <- split(diff, cumsum(starts[seq_len(n)]))
  if (!all(vapply(groups, complete_change, logical(1)))) return(lines)

  first_end <- changes[2L] - 1L
  last <- changes[length(changes)]
  rest <- body[-seq_len(n)]
  if (length(rest) && trimws(rest[1L]) == "DIFFERED") {
    heading <- paste(heading, "DIFFERED")
    rest <- rest[-1L]
  }
  c(heading, body[seq_len(first_end)],
    sprintf("  [... %d lines omitted ...]", last - first_end - 1L),
    body[last:n], paste("  Complete output:", log), rest)
}

# Keep the original output for qualification and for all failed suites.
suite_report_lines <- function(run) {
  output <- run$output
  if (!identical(run$test_results, "PASS")) return(output)
  compare <- grep("^[[:space:]]*[Cc]omparing .+ to .+ [.]{3}", output)
  if (!length(compare)) return(output)
  log <- file.path("IQ-OQ-TestOutput", basename(run$log))
  ends <- c(compare[-1L] - 1L, length(output))
  parts <- Map(function(i, j) shorten_comparison(output[i:j], log), compare, ends)
  c(output[seq_len(compare[1L] - 1L)], unlist(parts, use.names = FALSE))
}

#' @rdname run_validation_suite
#' @param run Result of \code{run_validation_suite()} with its log in
#'   \code{IQ-OQ-TestOutput} under the current working directory.
#' @order 4
#' @export
suite_report_file <- function(run) {
  # Keep any excerpt on disk so the LaTeX source can be compiled later.
  path <- file.path("IQ-OQ-TestOutput", basename(run$log))
  lines <- suite_report_lines(run)
  if (identical(lines, run$output)) return(path)
  excerpt <- paste0(tools::file_path_sans_ext(path), "-excerpt.txt")
  writeLines(lines, excerpt, useBytes = TRUE)
  excerpt
}
