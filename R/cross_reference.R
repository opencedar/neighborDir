#' Generate cross-reference index entries
#'
#' For households with multiple last names, creates "SecondaryName: see
#' PrimaryName" entries.
#'
#' @param sorted_names_frame_index Subset of sorted names frame where
#'   `useInIndex == TRUE`.
#' @param data_frame The original directory data frame.
#' @return Character vector of cross-reference strings.
#' @keywords internal
make_last_name_index <- function(sorted_names_frame_index, data_frame) {
  n <- nrow(sorted_names_frame_index)
  directory_entries <- character(n)

  for (i in seq_len(n)) {
    directory_entries[i] <- with(sorted_names_frame_index[i, ], paste0(
      lastName, ", ", firstName, ": see ",
      data_frame$LastName1[Index], ", ", data_frame$FirstName1[Index]
    ))
  }
  directory_entries
}
