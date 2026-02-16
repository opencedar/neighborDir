#' Read and validate a directory configuration file
#'
#' Reads a YAML configuration file and validates required fields, applying
#' defaults for optional fields.
#'
#' @param config_path Character. Path to the YAML configuration file.
#' @return A validated config list.
#' @export
#' @importFrom yaml read_yaml
read_config <- function(config_path) {
  if (!file.exists(config_path)) {
    stop("Config file not found: ", config_path, call. = FALSE)
  }
  config <- yaml::read_yaml(config_path)
  validate_config(config)
}

#' Validate and apply defaults to a config list
#'
#' @param config A list parsed from YAML.
#' @return The config list with defaults applied.
#' @keywords internal
validate_config <- function(config) {
  # Required fields
  required <- c("google_sheet_url", "year_range", "org_name")
  missing <- setdiff(required, names(config))
  if (length(missing) > 0) {
    stop(
      "Missing required config fields: ",
      paste(missing, collapse = ", "),
      call. = FALSE
    )
  }

  # Defaults for optional fields
  if (is.null(config$directory_title)) {
    config$directory_title <- paste(config$org_name, "Community Directory")
  }
  if (is.null(config$contact_email)) {
    config$contact_email <- ""
  }

  # Title page defaults
  if (is.null(config$title_page)) {
    config$title_page <- list()
  }
  if (is.null(config$title_page$subtitle)) {
    config$title_page$subtitle <- NULL
  }
  if (is.null(config$title_page$cover_image)) {
    config$title_page$cover_image <- NULL
  }
  if (is.null(config$title_page$footer_text)) {
    config$title_page$footer_text <- if (nchar(config$contact_email) > 0) {
      paste0(
        "For directory changes, please email ", config$contact_email,
        ", and changes will be reflected in the next printed version."
      )
    } else {
      ""
    }
  }

  # Board defaults
  if (is.null(config$board)) {
    config$board <- list(
      officers = list(),
      directors = list(),
      members_at_large = list(),
      committee_chairs = list(),
      caretaker_info = ""
    )
  }

  # Sections defaults
  if (is.null(config$sections)) {
    config$sections <- list()
  }
  section_names <- c(
    "community_map", "about", "history", "community_house",
    "tennis", "parking", "helpful_numbers", "bylaws"
  )
  for (s in section_names) {
    if (!s %in% names(config$sections)) {
      config$sections[[s]] <- NULL
    }
  }

  # Output defaults
  if (is.null(config$output)) {
    config$output <- list()
  }
  if (is.null(config$output$filename)) {
    config$output$filename <- paste0("Directory_", gsub("-.*", "", config$year_range), ".pdf")
  }
  if (is.null(config$output$keep_tex)) {
    config$output$keep_tex <- FALSE
  }

  # Column mapping defaults
  if (is.null(config$columns)) {
    config$columns <- list()
  }
  if (is.null(config$columns$last_names)) {
    config$columns$last_names <- c("LastName1", "LastName2", "LastName3", "LastName4")
  }
  if (is.null(config$columns$first_names)) {
    config$columns$first_names <- c("FirstName1", "FirstName2", "FirstName3", "FirstName4")
  }

  config
}
