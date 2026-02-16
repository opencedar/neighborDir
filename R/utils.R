#' Check if a value is non-null, non-NA, and non-empty
#'
#' @param x A scalar value to check.
#' @return Logical. `TRUE` if `x` is not null, not NA, and has at least one
#'   character.
#' @keywords internal
is_not_null_na_empty <- function(x) {
  !is.null(x) && !is.na(x) && nchar(x) > 0
}
