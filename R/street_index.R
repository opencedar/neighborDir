#' Sort directory data by street name and number
#'
#' @param directory_frame The directory data frame.
#' @return Data frame sorted by `StreetName` then `StreetNumber`, with an
#'   added `origIndex` column.
#' @keywords internal
make_street_frame <- function(directory_frame) {
  street_frame <- directory_frame
  street_frame$origIndex <- seq_len(nrow(street_frame))
  street_frame[order(street_frame$StreetName, street_frame$StreetNumber), ]
}

#' Flag first entry per street name
#'
#' @param street_frame Data frame from [make_street_frame()].
#' @return The input with an added `streetStarts` logical column.
#' @keywords internal
make_street_starts <- function(street_frame) {
  n <- nrow(street_frame)
  street_starts <- logical(n)
  street_starts[1] <- TRUE

  for (i in 2:n) {
    street_starts[i] <- street_frame$StreetName[i] != street_frame$StreetName[i - 1]
  }

  street_frame$streetStarts <- street_starts
  street_frame
}

#' Generate LaTeX street index entries
#'
#' @param street_frame Data frame from [make_street_starts()], must have
#'   `streetStarts` column.
#' @return Character vector of LaTeX-formatted street index entries.
#' @keywords internal
make_street_entries <- function(street_frame) {
  n <- nrow(street_frame)
  directory_entries <- character(n)

  for (i in seq_len(n)) {
    x <- with(street_frame[i, ], paste0(
      if (streetStarts == TRUE) {
        paste0("\\textbf{\\uppercase{", StreetName, "}} \\newline \\newline")
      },
      StreetNumber, ": ",
      if (is_not_null_na_empty(VacantForSale)) {
        ""
      } else if (LastName1 == LastName2 | !is_not_null_na_empty(LastName2)) {
        LastName1
      } else {
        paste0(LastName1, " / ", LastName2)
      }
    ))
    directory_entries[i] <- x
  }
  directory_entries
}
