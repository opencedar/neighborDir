#' Fetch directory data from a Google Sheet
#'
#' Downloads a publicly shared Google Sheet and returns it as a data frame.
#' The sheet must be accessible via a public sharing link (no authentication
#' required).
#'
#' @param google_address Character. The full URL to the Google Sheet.
#' @return A data frame (tibble) of the spreadsheet contents.
#' @export
#' @importFrom gsheet gsheet2tbl
getDirectory <- function(google_address) {
  gsheet::gsheet2tbl(google_address)
}
