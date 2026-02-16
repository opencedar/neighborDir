#' Resolve the file path for a static section
#'
#' Uses a three-tier resolution strategy:
#' - `FALSE`: omit the section (returns NULL)
#' - Character string: use the user's custom .tex file
#' - `NULL`: use the package default from inst/sections/
#'
#' @param section_name Character. The section identifier.
#' @param config The validated config list.
#' @param project_dir The project directory path.
#' @return File path to the .tex file, or NULL if the section should be omitted.
#' @keywords internal
resolve_section_path <- function(section_name, config, project_dir) {
  section_config <- config$sections[[section_name]]

  # Tier 1: Explicit omission
  if (identical(section_config, FALSE)) {
    return(NULL)
  }

  # Tier 2: User-provided override file
  if (is.character(section_config) && nchar(section_config) > 0) {
    override_path <- file.path(project_dir, section_config)
    if (!file.exists(override_path)) {
      stop(
        "Section override file not found: ", section_config,
        " (resolved to ", override_path, ")",
        call. = FALSE
      )
    }
    return(normalizePath(override_path))
  }

  # Tier 3: Package default
  default_path <- system.file("sections", paste0(section_name, ".tex"),
    package = "neighborDir"
  )
  if (default_path == "") {
    return(NULL)
  }
  default_path
}

#' Generate title page LaTeX from config
#'
#' @param config The validated config list.
#' @return Character string of LaTeX for the title page.
#' @keywords internal
generate_title_page_latex <- function(config) {
  subtitle_block <- if (!is.null(config$title_page$subtitle) &&
    nchar(config$title_page$subtitle) > 0) {
    sprintf(
      "  {\\Huge\\bfseries %s\\par}\n  \\vspace{2cm}\n",
      config$title_page$subtitle
    )
  } else {
    ""
  }

  cover_block <- if (!is.null(config$title_page$cover_image) &&
    nchar(config$title_page$cover_image) > 0) {
    sprintf(
      "  \\includegraphics[width=0.9\\textwidth]{%s}\\par\\vspace{2cm}\n",
      config$title_page$cover_image
    )
  } else {
    "  \\vspace{4cm}\n"
  }

  footer <- config$title_page$footer_text

  paste0(
    "\\begin{titlepage}\n",
    "  \\centering\n",
    "  {\\Huge\\bfseries ", config$directory_title, "\\par}\n",
    "  \\vspace{2cm}\n",
    subtitle_block,
    "  {\\huge\\itshape ", config$year_range, "\\par}\n",
    "  \\vspace{1cm}\n",
    cover_block,
    "  \\vfill\n",
    "  {Printed on \\today}\n",
    "  \\par\n",
    "  ", footer, "\n",
    "\\end{titlepage}\n"
  )
}

#' Generate board section LaTeX from config
#'
#' @param config The validated config list.
#' @return Character string of LaTeX for the board section.
#' @keywords internal
generate_board_latex <- function(config) {
  board <- config$board
  lines <- character(0)

  lines <- c(lines, sprintf(
    "\\cleardoublepage\\phantomsection\n\\section{%s %s Board}\n",
    config$org_name, config$year_range
  ))

  # Officers
  if (length(board$officers) > 0) {
    lines <- c(lines, "## Officers\n")
    lines <- c(lines, "\\begin{tabular}{l l}")
    for (o in board$officers) {
      lines <- c(lines, sprintf("%s & %s \\\\", o$title, o$name))
    }
    lines <- c(lines, "\\end{tabular}\n")
  }

  # Directors
  if (length(board$directors) > 0) {
    lines <- c(lines, "## Directors\n")
    lines <- c(lines, "\\begin{tabular}{l}")
    for (d in board$directors) {
      lines <- c(lines, sprintf("%s \\\\", d))
    }
    lines <- c(lines, "\\end{tabular}\n")
  }

  # Members-at-Large
  if (length(board$members_at_large) > 0) {
    lines <- c(lines, "## Members-at-Large\n")
    lines <- c(lines, "\\begin{tabular}{l}")
    for (m in board$members_at_large) {
      lines <- c(lines, sprintf("%s \\\\", m))
    }
    lines <- c(lines, "\\end{tabular}\n")
  }

  # Committee Chairs
  if (length(board$committee_chairs) > 0) {
    lines <- c(lines, "## Standing Committee Chairs\n")
    lines <- c(lines, "\\begin{itemize}")
    for (cc in board$committee_chairs) {
      lines <- c(lines, sprintf("\\item %s: %s", cc$committee, cc$chair))
    }
    lines <- c(lines, "\\end{itemize}\n")
  }

  # Caretaker info
  if (!is.null(board$caretaker_info) && nchar(board$caretaker_info) > 0) {
    lines <- c(lines, "## Community House Caretaker / Reservations\n")
    lines <- c(lines, board$caretaker_info, "\n")
  }

  lines <- c(lines, "\\pagebreak")
  paste(lines, collapse = "\n")
}

#' Get the path to a package template file
#'
#' @param filename The template file name (e.g., "notitle.tex").
#' @return The full path to the template file.
#' @keywords internal
get_template_path <- function(filename) {
  system.file("templates", filename, package = "neighborDir")
}
