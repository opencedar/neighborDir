#' Detect alphabetical section boundaries
#'
#' Returns a character vector flagging the first occurrence of each new
#' starting letter in the sorted names frame.
#'
#' @param sorted_names_frame Data frame with a `lastName` column, sorted
#'   alphabetically.
#' @return Character vector the same length as `nrow(sorted_names_frame)`.
#'   Empty strings except at letter boundaries, where it contains the
#'   uppercase letter.
#' @keywords internal
make_letter_starts <- function(sorted_names_frame) {
  n <- nrow(sorted_names_frame)
  letter_starts <- character(n)
  letter_starts[1] <- substr(sorted_names_frame$lastName[1], 1, 1)

  for (i in 2:n) {
    a <- tolower(substr(sorted_names_frame$lastName[i], 1, 1))
    b <- tolower(substr(sorted_names_frame$lastName[i - 1], 1, 1))
    if ((a != b) && !is.na(a) && !is.na(b) && !is.null(a) && !is.null(b)) {
      letter_starts[i] <- toupper(a)
    }
  }
  letter_starts
}

#' Generate LaTeX directory entries for all households
#'
#' Produces a character vector of LaTeX-formatted directory entries. Full
#' entries include names, address, phone, email, children, and additional
#' residents. Cross-reference entries show "see PrimaryName".
#'
#' @param sorted_names_frame Data frame with `letterStarts` column already
#'   appended. Must have columns: `lastName`, `firstName`, `Index`, `Full`,
#'   `useInIndex`, `letterStarts`.
#' @param data_frame The original directory data frame from Google Sheet.
#' @return Character vector of LaTeX strings, one per entry.
#' @keywords internal
make_directory_entries <- function(sorted_names_frame, data_frame) {
  n <- nrow(sorted_names_frame)
  directory_entries <- character(n)

  for (i in seq_len(n)) {
    if (sorted_names_frame$Full[i] == TRUE) {
      x <- with(data_frame[sorted_names_frame$Index[i], ], paste0(
        if (is_not_null_na_empty(as.character(sorted_names_frame$letterStarts[i]))) {
          paste0(
            " \\textcolor{white}{---} \\newline \\textbf{\\uppercase{\\LARGE{",
            as.character(sorted_names_frame$letterStarts[i]),
            "}}} \\newline \\newline"
          )
        },
        " \\textbf{",
        LastName1, ", ", FirstName1,
        if (is_not_null_na_empty(LastName2)) {
          if (LastName1 == LastName2) {
            paste0(" and ", FirstName2)
          } else {
            paste0(" and ", FirstName2, " ", LastName2)
          }
        } else {
          ""
        },
        "} ",
        " \\newline ",
        if (is_not_null_na_empty(BusinessName)) {
          paste0(" \\textit{", BusinessName, " } \\newline ")
        } else {
          ""
        },
        if (is_not_null_na_empty(Absentee)) {
          paste0(" \\textit{Not Currently Residing at this Property} \\newline ")
        } else {
          ""
        },
        StreetNumber, " ", StreetName, " \\newline ",
        if (is_not_null_na_empty(HomePhone)) {
          paste0("Home Phone: ", HomePhone, " \\newline ")
        } else {
          ""
        },
        if (is_not_null_na_empty(HomeEmail)) {
          paste0("Home Email: ", HomeEmail, " \\newline ")
        } else {
          ""
        },
        if (is_not_null_na_empty(CellPhone1) | is_not_null_na_empty(Email1)) {
          paste0(
            FirstName1, ": ",
            if (is_not_null_na_empty(CellPhone1)) paste0(CellPhone1, ", "),
            if (is_not_null_na_empty(Email1)) Email1,
            " \\newline "
          )
        } else {
          ""
        },
        if (is_not_null_na_empty(CellPhone2) | is_not_null_na_empty(Email2)) {
          paste0(
            FirstName2, ": ",
            if (is_not_null_na_empty(CellPhone2)) paste0(CellPhone2, ", "),
            if (is_not_null_na_empty(Email2)) Email2,
            " \\newline "
          )
        } else {
          ""
        },
        if (is_not_null_na_empty(ChildName1)) {
          paste0("Children: ", ChildName1,
            if (is_not_null_na_empty(ChildYearBorn1)) paste0(" (", ChildYearBorn1, ")"))
        } else {
          ""
        },
        if (is_not_null_na_empty(ChildName2)) {
          paste0("; ", ChildName2,
            if (is_not_null_na_empty(ChildYearBorn2)) paste0(" (", ChildYearBorn2, ")"))
        } else {
          ""
        },
        if (is_not_null_na_empty(ChildName3)) {
          paste0("; ", ChildName3,
            if (is_not_null_na_empty(ChildYearBorn3)) paste0(" (", ChildYearBorn3, ")"))
        } else {
          ""
        },
        if (is_not_null_na_empty(ChildName4)) {
          paste0("; ", ChildName4,
            if (is_not_null_na_empty(ChildYearBorn4)) paste0(" (", ChildYearBorn4, ")"))
        } else {
          ""
        },
        if (is_not_null_na_empty(ChildName5)) {
          paste0("; ", ChildName5,
            if (is_not_null_na_empty(ChildYearBorn5)) paste0(" (", ChildYearBorn5, ")"))
        } else {
          ""
        },
        if (is_not_null_na_empty(ChildName6)) {
          paste0("; ", ChildName6,
            if (is_not_null_na_empty(ChildYearBorn6)) paste0(" (", ChildYearBorn6, ")"))
        } else {
          ""
        },
        if (is_not_null_na_empty(LastName3)) {
          paste0(" \\newline Also Residing: ", FirstName3, " ", LastName3)
        } else {
          ""
        },
        if (is_not_null_na_empty(LastName4)) {
          paste0(", ", FirstName4, " ", LastName4)
        } else {
          ""
        },
        if (i < n && is_not_null_na_empty(as.character(sorted_names_frame$letterStarts[i + 1]))) {
          " \\newline "
        }
      ))
    } else {
      x <- with(data_frame[sorted_names_frame$Index[i], ], paste0(
        if (is_not_null_na_empty(as.character(sorted_names_frame$letterStarts[i]))) {
          paste0(
            " \\textcolor{white}{---} \\newline \\textbf{\\uppercase{\\LARGE{",
            as.character(sorted_names_frame$letterStarts[i]),
            "}}} \\newline \\newline"
          )
        },
        " \\textbf{",
        sorted_names_frame$lastName[i], ", ",
        sorted_names_frame$firstName[i], ", see ",
        LastName1, ", ", FirstName1,
        " } ",
        if (i < n && is_not_null_na_empty(as.character(sorted_names_frame$letterStarts[i + 1]))) {
          " \\newline "
        }
      ))
    }
    directory_entries[i] <- x
  }
  directory_entries
}
