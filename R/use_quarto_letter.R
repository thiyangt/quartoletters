#' Create a Quarto Letter
#'
#' Install a complete Quarto letter template into a project.
#'
#' @param name Name of the output directory.
#' @param template Letter template to use.
#' @param path Directory where the template will be installed.
#' @param overwrite Whether to overwrite existing files.
#'
#' @return Invisibly returns the path to the installed template.
#' @export

use_quarto_letter <- function(
    template = c(
      "universityletter",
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

  # Locate package templates
  package_dir <- system.file(
    "quarto",
    "template",
    package = "quartoletters"
  )

  if (package_dir == "") {
    stop("Quarto templates not found in the package.")
  }

  # Selected template directory
  source <- file.path(package_dir, template)

  if (!dir.exists(source)) {
    stop("Template not found: ", template)
  }

  # Create destination directory
  dir.create(
    path,
    recursive = TRUE,
    showWarnings = FALSE
  )

  # Get all files and directories
  files <- list.files(
    source,
    all.files = TRUE,
    full.names = TRUE,
    recursive = TRUE,
    no.. = TRUE
  )

  if (length(files) == 0) {
    stop("Selected template directory is empty.")
  }

  # Preserve relative paths
  relative_paths <- substring(
    files,
    nchar(source) + 2
  )

  # Create destination subdirectories
  directories <- unique(dirname(relative_paths))

  for (d in directories[directories != "."]) {
    dir.create(
      file.path(path, d),
      recursive = TRUE,
      showWarnings = FALSE
    )
  }

  # Check existing files
  destination_files <- file.path(path, relative_paths)

  existing <- destination_files[file.exists(destination_files)]

  if (length(existing) > 0 && !overwrite) {
    stop(
      "Some files already exist in the destination.\n",
      "Use overwrite = TRUE to replace them."
    )
  }

  # Copy files individually
  copied <- file.copy(
    from = files,
    to = destination_files,
    overwrite = overwrite
  )

  if (!all(copied)) {
    stop("Failed to copy: ",
         paste(relative_paths[!copied], collapse = ", "))
  }

  message(
    "Template successfully copied to: ",
    normalizePath(path)
  )

  invisible(normalizePath(path))
}
