#' Create a new directory project
#'
#' Scaffolds a project directory with a YAML configuration template,
#' image directory, and optional copies of the default static content
#' sections for customization.
#'
#' @param path Character. Path where the project directory will be created.
#' @param org_name Character. Organization name, used to customize the
#'   config template. Default: "My Community".
#' @param include_sample_sections Logical. If TRUE, copies all default .tex
#'   section files into the project's `sections/` subdirectory so the user
#'   can edit them directly. Default: FALSE.
#' @return The path to the created project directory, invisibly.
#' @export
new_directory_project <- function(path,
                                  org_name = "My Community",
                                  include_sample_sections = FALSE) {
  if (file.exists(path) && length(list.files(path, all.files = TRUE, no.. = TRUE)) > 0) {
    stop("Directory already exists and is not empty: ", path, call. = FALSE)
  }

  # Create directory structure
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  dir.create(file.path(path, "images"), showWarnings = FALSE)

  # Read and customize the default config
  default_config <- system.file("defaults", "config.yml", package = "neighborDir")
  config_lines <- readLines(default_config, warn = FALSE)
  config_lines <- gsub("Battery Park", org_name, config_lines)
  config_lines <- gsub(
    "BPCADirectory@gmail.com",
    paste0(gsub(" ", "", org_name), "Directory@gmail.com"),
    config_lines
  )
  writeLines(config_lines, file.path(path, "_directory.yml"))

  # Write .gitignore
  writeLines(
    c("*.pdf", "*.tex", "*.log", "*.aux", "*.toc", "*.gz", "*.out",
      ".RData", ".Rhistory"),
    file.path(path, ".gitignore")
  )

  # Write images README
  writeLines(
    c(
      "# Images",
      "",
      "Place your directory images here:",
      "- Cover image (referenced in _directory.yml as title_page.cover_image)",
      "- Community map (CommunityMap.png)",
      "- Historical photos and other figures referenced by the .tex section files",
      "",
      "Image formats supported: .jpg, .jpeg, .png, .pdf, .emf"
    ),
    file.path(path, "images", "README.md")
  )

  # Optionally copy sample sections
  if (include_sample_sections) {
    sections_dir <- file.path(path, "sections")
    dir.create(sections_dir, showWarnings = FALSE)

    pkg_sections <- system.file("sections", package = "neighborDir")
    section_files <- list.files(pkg_sections, pattern = "\\.tex$", full.names = TRUE)
    for (f in section_files) {
      file.copy(f, file.path(sections_dir, basename(f)))
    }

    # Update config to point to local section files
    config_path <- file.path(path, "_directory.yml")
    config_lines <- readLines(config_path, warn = FALSE)
    section_names <- c(
      "community_map", "about", "history", "community_house",
      "tennis", "parking", "helpful_numbers", "bylaws"
    )
    for (s in section_names) {
      pattern <- paste0("^(\\s*", s, ":)\\s*~\\s*$")
      replacement <- paste0("\\1 \"sections/", s, ".tex\"")
      config_lines <- gsub(pattern, replacement, config_lines)
    }
    writeLines(config_lines, config_path)

    message(
      "Project created at: ", path,
      "\nSection files copied to sections/ for editing."
    )
  } else {
    message(
      "Project created at: ", path,
      "\nEdit _directory.yml to configure your directory."
    )
  }

  message("Run render_directory(\"", path, "\") to generate the PDF.")
  invisible(normalizePath(path))
}
