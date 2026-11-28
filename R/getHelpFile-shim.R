#' Enable or disable help translation
#'
#' Controls whether rdlocal translates help pages in the current R session.
#' The setting applies the next time you open a help page. It leaves the
#' session language unchanged.
#'
#' @param enabled `TRUE` to use available translations or `FALSE` to show the
#'   original help pages. Translation is enabled when rdlocal starts unless
#'   the `rdlocal_translate` option is set to `FALSE`.
#' @return The previous effective setting, invisibly.
#' @export
set_help_translation <- function(enabled) {
  if (!isTRUE(enabled) && !isFALSE(enabled)) {
    stop("`enabled` must be TRUE or FALSE.", call. = FALSE)
  }

  previous <- !identical(getOption("rdlocal_translate"), FALSE)
  options(rdlocal_translate = isTRUE(enabled))
  invisible(previous)
}

.translateHelpFile <- function(
  rd,
  pkgname,
  file,
  language = Sys.getenv("LANGUAGE", "en")
) {
  if (identical(getOption("rdlocal_translate"), FALSE) || is.null(language)) {
    return(rd)
  }

  name <- basename(file)
  translation_modules <- get_translation_modules(pkgname, language = language)
  if (length(translation_modules) == 0) {
    return(rd)
  }

  translations <- get(
    "translations",
    envir = asNamespace(translation_modules[1])
  )[[name]]

  if (is.null(translations)) {
    return(rd)
  }

  rd <- rd_translate(rd, translations)

  return(rd)
}
