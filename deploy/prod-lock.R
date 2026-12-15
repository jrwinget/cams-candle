# Writes a runtime-only lockfile: the packages the app needs at runtime plus
# their recursive dependencies, at exactly the versions pinned in renv.lock.
# Keeps dev tooling (rhino, lintr, styler, testthat, ...) off the Pi, without a
# second hand-maintained lockfile that could drift.
#
#   Rscript --vanilla deploy/prod-lock.R [output path, default renv.prod.lock]

runtime <- c("shiny", "bslib", "box", "lubridate", "htmltools")

args <- commandArgs(trailingOnly = TRUE)
out <- if (length(args) > 0) args[[1]] else "renv.prod.lock"

lock <- renv::lockfile_read("renv.lock")
records <- lock$Packages
base_pkgs <- c("R", rownames(installed.packages(priority = "base")))

deps_of <- function(record) {
  fields <- unlist(record[c("Depends", "Imports", "LinkingTo")])
  if (is.null(fields)) {
    return(character())
  }
  fields <- trimws(unlist(strsplit(fields, ",")))
  sub("[[:space:](].*$", "", fields[nzchar(fields)])
}

needed <- character()
queue <- runtime
while (length(queue) > 0) {
  pkg <- queue[[1]]
  queue <- queue[-1]
  if (pkg %in% needed || pkg %in% base_pkgs) next
  if (!pkg %in% names(records)) {
    stop("'", pkg, "' is needed at runtime but missing from renv.lock")
  }
  needed <- c(needed, pkg)
  queue <- c(queue, deps_of(records[[pkg]]))
}

lock$Packages <- records[sort(needed)]
renv::lockfile_write(lock, file = out)
message(length(needed), " runtime packages written to ", out)
