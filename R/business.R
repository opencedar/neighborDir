#' Extract business entries from directory data
#'
#' @param directory_frame The directory data frame.
#' @return Data frame with columns `index`, `businessName`, `businessNumber`,
#'   `businessStreet` for rows that have a non-empty `BusinessName`.
#' @keywords internal
get_business_entries <- function(directory_frame) {
  biz_mask <- vapply(directory_frame$BusinessName, is_not_null_na_empty, logical(1))
  biz_idx <- which(biz_mask)

  if (length(biz_idx) == 0) {
    return(data.frame(
      index = integer(0),
      businessName = character(0),
      businessNumber = character(0),
      businessStreet = character(0),
      stringsAsFactors = FALSE
    ))
  }

  data.frame(
    index = biz_idx,
    businessName = directory_frame$BusinessName[biz_idx],
    businessNumber = directory_frame$StreetNumber[biz_idx],
    businessStreet = directory_frame$StreetName[biz_idx],
    stringsAsFactors = FALSE
  )
}

#' Generate LaTeX business directory entries
#'
#' @param business_entries Data frame from [get_business_entries()].
#' @param directory_frame The original directory data frame.
#' @return Character vector of LaTeX-formatted business directory entries.
#' @keywords internal
make_business_directory <- function(business_entries, directory_frame) {
  n <- nrow(business_entries)
  business_directory <- character(n)

  for (i in seq_len(n)) {
    row <- business_entries$index[i]
    business_directory[i] <- paste0(
      " \\textbf{", business_entries$businessName[i], "} \\newline ",
      business_entries$businessNumber[i], " ", business_entries$businessStreet[i],
      " \\newline See ",
      directory_frame[row, ]$LastName1, ", ", directory_frame[row, ]$FirstName1,
      " \\newline "
    )
  }
  business_directory
}
