#' Build all directory data from a Google Sheet
#'
#' Runs the full data processing pipeline: fetches data from the Google Sheet,
#' builds sorted name frames, generates LaTeX strings for directory entries,
#' street index, business directory, and cross-references.
#'
#' @param config A validated config list (from [read_config()]).
#' @return A named list with components:
#'   \describe{
#'     \item{directory_entries}{Character vector of LaTeX strings for the
#'       alphabetical directory.}
#'     \item{street_entries}{Character vector of LaTeX strings for the street
#'       index.}
#'     \item{business_entries}{Character vector of LaTeX strings for the
#'       business directory.}
#'     \item{cross_references}{Character vector of cross-reference strings.}
#'     \item{raw_frame}{The fetched data frame from the Google Sheet.}
#'   }
#' @export
build_directory_data <- function(config) {
  last_name_cols <- config$columns$last_names
  first_name_cols <- config$columns$first_names

  # 1. Fetch data
  directory_frame <- getDirectory(config$google_sheet_url)

  # 2. Build sorted names frame
  sorted_names_all <- unique_last(directory_frame, last_name_cols, first_name_cols)

  # 3. Cross-reference index entries
  sorted_names_index <- sorted_names_all[sorted_names_all$useInIndex == TRUE, ]
  cross_references <- if (nrow(sorted_names_index) > 0) {
    make_last_name_index(sorted_names_index, directory_frame)
  } else {
    character(0)
  }

  # 4. Business entries
  business_entries_frame <- get_business_entries(directory_frame)
  business_entries <- if (nrow(business_entries_frame) > 0) {
    make_business_directory(business_entries_frame, directory_frame)
  } else {
    character(0)
  }

  # 5. Street index
  street_frame <- make_street_frame(directory_frame)
  street_frame <- make_street_starts(street_frame)
  street_entries <- make_street_entries(street_frame)

  # 6. Letter starts + filter vacant + main directory entries
  letter_starts <- make_letter_starts(sorted_names_all)
  sorted_names_all$letterStarts <- letter_starts
  vacant_idx <- which(vapply(
    directory_frame$VacantForSale,
    is_not_null_na_empty,
    logical(1)
  ))
  if (length(vacant_idx) > 0) {
    sorted_names_all <- sorted_names_all[!(sorted_names_all$Index %in% vacant_idx), ]
  }
  directory_entries <- make_directory_entries(sorted_names_all, directory_frame)

  list(
    directory_entries = directory_entries,
    street_entries = street_entries,
    business_entries = business_entries,
    cross_references = cross_references,
    raw_frame = directory_frame
  )
}
