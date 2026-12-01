showcase_es <- "rdshowcase.es"

unlink(showcase_es, recursive = TRUE)

i18n_module_create(
  package_path = "rdshowcase",
  language = "es",
  module_name = "rdshowcase.es"
)

install_yaml <- file.path(showcase_es, "inst", "translations", "sexpr_install.yaml")
description <- yaml::read_yaml(install_yaml)$description

assert("module creation records the install-stage placeholder and its span", {
  (isTRUE(grepl("{ISEXPR_0}", description$original, fixed = TRUE)))
  (identical(description$spans[["0"]], "2026-10-19 13:02:16 AEDT"))
})
