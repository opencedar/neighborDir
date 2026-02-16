#' Build a sorted names frame from directory data
#'
#' For each household, extracts all unique last names. If a household has
#' multiple last names (e.g., unmarried couples), creates a primary entry
#' and cross-reference entries for the additional names.
#'
#' @param directory_data Data frame of directory entries from Google Sheet.
#' @param last_name_cols Character vector of last name column names.
#' @param first_name_cols Character vector of first name column names.
#' @return A data frame sorted by last name then first name, with columns:
#'   `lastName`, `firstName`, `Index` (row in original data), `Full` (logical),
#'   `useInIndex` (logical).
#' @keywords internal
unique_last <- function(directory_data, last_name_cols, first_name_cols) {
  results <- vector("list", nrow(directory_data))

  for (i in seq_len(nrow(directory_data))) {
    x <- as.vector(t(directory_data[i, colnames(directory_data) %in% last_name_cols]))
    x <- x[which(nchar(x) > 0)]

    if (length(unique(na.omit(x))) > 1) {
      x <- unique(na.omit(as.vector(t(directory_data[i, colnames(directory_data) %in% last_name_cols]))))
      x <- x[vapply(x, is_not_null_na_empty, logical(1))]
      y <- unique(na.omit(as.vector(t(directory_data[i, colnames(directory_data) %in% first_name_cols]))))
      y <- y[vapply(y, is_not_null_na_empty, logical(1))]
      insert <- data.frame(lastName = x, firstName = y, stringsAsFactors = FALSE)
      insert$Index <- i
      insert$Full <- c(TRUE, rep(FALSE, nrow(insert) - 1))
      insert$useInIndex <- c(FALSE, rep(TRUE, nrow(insert) - 1))
    } else {
      insert <- data.frame(
        lastName = directory_data$LastName1[i],
        firstName = directory_data$FirstName1[i],
        Index = i,
        Full = TRUE,
        useInIndex = FALSE,
        stringsAsFactors = FALSE
      )
    }
    results[[i]] <- insert
  }

  sorted_names_frame <- do.call(rbind, results)
  sorted_names_frame[order(sorted_names_frame$lastName, sorted_names_frame$firstName), ]
}

#' Filter sorted names frame to full entries only
#'
#' @param sorted_names_frame Data frame from [unique_last()].
#' @return Subset where `Full == TRUE`.
#' @keywords internal
full_vectors <- function(sorted_names_frame) {
  sorted_names_frame[sorted_names_frame$Full == TRUE, ]
}
