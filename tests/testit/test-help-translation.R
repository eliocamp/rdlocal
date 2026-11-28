(function() {
  lib <- tempfile("rdlocal-help-library-")
  dir.create(lib)
  old_libpaths <- .libPaths()
  old_language <- Sys.getenv("LANGUAGE", unset = NA_character_)
  old_setting <- options(rdlocal_translate = NULL)
  on.exit({
    options(old_setting)
    if (is.na(old_language)) {
      Sys.unsetenv("LANGUAGE")
    } else {
      Sys.setenv(LANGUAGE = old_language)
    }
    .libPaths(old_libpaths, include.site = FALSE)
  })

  .libPaths(c(lib, old_libpaths), include.site = FALSE)
  utils::install.packages(
    c("rdshowcase", "rdshowcase.es.fixture"),
    lib = lib, repos = NULL, type = "source"
  )
  Sys.setenv(LANGUAGE = "es")

  read_help <- function() {
    topic <- utils::help(
      "plain", package = "rdshowcase", lib.loc = lib, help_type = "text"
    )
    capture.output(tools::Rd2txt(utils:::.getHelpFile(topic)))
  }

  assert("help switches between Spanish and original English without changing LANGUAGE", {
    spanish <- read_help()
    (any(grepl("Este texto de ayuda", spanish, fixed = TRUE)))
    (identical(Sys.getenv("LANGUAGE"), "es"))

    previous <- withVisible(rdlocal::set_help_translation(FALSE))
    (identical(previous, list(value = TRUE, visible = FALSE)))
    original <- read_help()
    (any(grepl("This paragraph is plain static prose", original, fixed = TRUE)))
    (!any(grepl("Este texto de ayuda", original, fixed = TRUE)))
    (identical(Sys.getenv("LANGUAGE"), "es"))

    (inherits(try(rdlocal::set_help_translation(NA), silent = TRUE), "try-error"))
    (identical(getOption("rdlocal_translate"), FALSE))

    (identical(rdlocal::set_help_translation(TRUE), FALSE))
    (identical(read_help(), spanish))
    (identical(Sys.getenv("LANGUAGE"), "es"))
  })
})()
