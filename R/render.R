#' Render a community directory PDF
#'
#' Reads the configuration, fetches data from the Google Sheet, processes it,
#' and renders a PDF directory using the package's R Markdown template.
#'
#' @param project_dir Character. Path to the project directory containing
#'   `_directory.yml` and image assets. Default: current working directory.
#' @param config_path Character. Path to the YAML config file. If NULL,
#'   looks for `_directory.yml` in `project_dir`. Default: NULL.
#' @param output_file Character. Name of the output PDF file. If NULL,
#'   uses the value from config. Default: NULL.
#' @param output_dir Character. Directory for the output PDF. If NULL,
#'   uses `project_dir`. Default: NULL.
#' @return The path to the rendered PDF, invisibly.
#' @export
render_directory <- function(project_dir = ".",
                             config_path = NULL,
                             output_file = NULL,
                             output_dir = NULL) {
  project_dir <- normalizePath(project_dir, mustWork = TRUE)

  # Resolve config path
  if (is.null(config_path)) {
    config_path <- file.path(project_dir, "_directory.yml")
  }
  if (!file.exists(config_path)) {
    stop(
      "Config file not found: ", config_path,
      "\nRun new_directory_project() to create one.",
      call. = FALSE
    )
  }

  # Read and validate config
  message("Reading configuration...")
  config <- read_config(config_path)

  # Build directory data
  message("Fetching data from Google Sheet...")
  dd <- build_directory_data(config)
  message(
    "Processed ", length(dd$directory_entries), " directory entries, ",
    length(dd$street_entries), " street entries, ",
    length(dd$business_entries), " business entries."
  )

  # Set up temporary working directory
  work_dir <- tempfile("neighborDir_")
  dir.create(work_dir)
  on.exit(unlink(work_dir, recursive = TRUE), add = TRUE)

  # Copy Rmd template
  template_rmd <- system.file("templates", "directory.Rmd", package = "neighborDir")
  file.copy(template_rmd, file.path(work_dir, "directory.Rmd"))

  # Copy notitle.tex template
  template_tex <- system.file("templates", "notitle.tex", package = "neighborDir")
  file.copy(template_tex, file.path(work_dir, "notitle.tex"))

  # Copy image files from project directory, preserving subdirectory structure
  # and also flattening to root so both "images/foo.jpg" and "foo.jpg" work
  image_patterns <- "\\.(jpg|jpeg|png|PNG|pdf|emf|gif|bmp|tiff)$"
  image_files <- list.files(project_dir, pattern = image_patterns,
                            full.names = TRUE, recursive = TRUE)
  if (length(image_files) > 0) {
    for (img in image_files) {
      # Flatten copy to work_dir root
      file.copy(img, file.path(work_dir, basename(img)), overwrite = TRUE)
      # Also preserve relative path structure
      rel_path <- sub(paste0("^", normalizePath(project_dir, winslash = "/"), "/?"),
                      "", normalizePath(img, winslash = "/"))
      if (dirname(rel_path) != ".") {
        sub_dir <- file.path(work_dir, dirname(rel_path))
        dir.create(sub_dir, recursive = TRUE, showWarnings = FALSE)
        file.copy(img, file.path(work_dir, rel_path), overwrite = TRUE)
      }
    }
  }

  # Auto-detect pandoc if rmarkdown can't find it
  if (!rmarkdown::pandoc_available()) {
    # Try the pandoc R package location
    pandoc_dir <- file.path(
      Sys.getenv("LOCALAPPDATA", unset = Sys.getenv("HOME")),
      "r-pandoc", "r-pandoc"
    )
    if (dir.exists(pandoc_dir)) {
      versions <- list.dirs(pandoc_dir, full.names = TRUE, recursive = FALSE)
      if (length(versions) > 0) {
        Sys.setenv(RSTUDIO_PANDOC = versions[length(versions)])
        rmarkdown::find_pandoc(dir = versions[length(versions)])
      }
    }
    # Try common RStudio locations
    if (!rmarkdown::pandoc_available()) {
      rstudio_dirs <- c(
        file.path(Sys.getenv("ProgramFiles"), "RStudio", "resources", "app", "bin", "quarto", "bin", "tools"),
        file.path(Sys.getenv("ProgramFiles"), "RStudio", "bin", "quarto", "bin", "tools"),
        file.path(Sys.getenv("LOCALAPPDATA"), "Programs", "RStudio", "resources", "app", "bin", "quarto", "bin", "tools")
      )
      for (d in rstudio_dirs) {
        if (dir.exists(d)) {
          Sys.setenv(RSTUDIO_PANDOC = d)
          rmarkdown::find_pandoc(dir = d)
          break
        }
      }
    }
    if (!rmarkdown::pandoc_available()) {
      stop(
        "pandoc not found. Install it with: install.packages('pandoc'); pandoc::pandoc_install()",
        call. = FALSE
      )
    }
  }

  # Resolve output
  out_file <- output_file %||% config$output$filename %||% "Directory.pdf"
  out_dir <- output_dir %||% project_dir

  # Render
  message("Rendering PDF...")
  output <- rmarkdown::render(
    input = file.path(work_dir, "directory.Rmd"),
    output_file = out_file,
    output_dir = out_dir,
    params = list(
      config = config,
      directory_data = dd,
      project_dir = project_dir,
      keep_tex = config$output$keep_tex %||% FALSE
    ),
    envir = new.env(parent = globalenv()),
    quiet = FALSE
  )

  message("Directory rendered: ", output)
  invisible(output)
}

# Null-coalescing operator
`%||%` <- function(x, y) {
  if (is.null(x)) y else x
}
