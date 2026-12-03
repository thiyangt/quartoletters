#' Create a Quarto Letter
#'
#' @param name Name of the output Quarto document.
#' @param template Letter template to use.
#' @param path Directory where the document will be created.
#' @param overwrite Whether to overwrite existing files.
#'
#' @export
use_quarto_letter <- function(
    name = "letter",
    template = c(
      "university",
      "general",
      "academic",
      "recommendation",
      "invitation",
      "cover"
    ),
    path = ".",
    overwrite = FALSE
) {

  template <- match.arg(template)

  package_dir <- system.file(
    "quarto",
    package = "quartoletters"
  )

  if (package_dir == "") {
    stop("Quarto resources not found.")
  }

  # Install extension into the project
  extension_source <- file.path(
    package_dir,
    "_extensions"
  )

  extension_dest <- file.path(
    path,
    "_extensions"
  )

  dir.create(
    extension_dest,
    recursive = TRUE,
    showWarnings = FALSE
  )

  file.copy(
    extension_source,
    extension_dest,
    recursive = TRUE,
    overwrite = overwrite
  )

  # Copy selected letter template
  source <- file.path(
    package_dir,
    "templates",
    paste0(template, ".qmd")
  )

  destination <- file.path(
    path,
    paste0(name, ".qmd")
  )

  if (!file.exists(source)) {
    stop("Template not found: ", template)
  }

  if (file.exists(destination) && !overwrite) {
    stop("File already exists: ", destination)
  }

  file.copy(
    source,
    destination,
    overwrite = overwrite
  )

  message("Quarto letter created: ", destination)

  invisible(destination)
}
