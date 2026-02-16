test_that("unique_last handles single last name households", {
  df <- data.frame(
    LastName1 = c("Smith", "Jones"),
    FirstName1 = c("John", "Jane"),
    LastName2 = c("Smith", ""),
    FirstName2 = c("Mary", ""),
    LastName3 = c("", ""),
    FirstName3 = c("", ""),
    LastName4 = c("", ""),
    FirstName4 = c("", ""),
    stringsAsFactors = FALSE
  )
  result <- neighborDir:::unique_last(
    df,
    c("LastName1", "LastName2", "LastName3", "LastName4"),
    c("FirstName1", "FirstName2", "FirstName3", "FirstName4")
  )
  expect_equal(nrow(result), 2)
  expect_true(all(result$Full))
  expect_false(any(result$useInIndex))
  # Should be sorted alphabetically
  expect_equal(result$lastName[1], "Jones")
  expect_equal(result$lastName[2], "Smith")
})

test_that("unique_last handles multi-surname households", {
  df <- data.frame(
    LastName1 = "Smith",
    FirstName1 = "John",
    LastName2 = "Doe",
    FirstName2 = "Jane",
    LastName3 = "",
    FirstName3 = "",
    LastName4 = "",
    FirstName4 = "",
    stringsAsFactors = FALSE
  )
  result <- neighborDir:::unique_last(
    df,
    c("LastName1", "LastName2", "LastName3", "LastName4"),
    c("FirstName1", "FirstName2", "FirstName3", "FirstName4")
  )
  # Should produce 2 rows: one Full (Smith) and one cross-ref (Doe)
  expect_equal(nrow(result), 2)
  expect_true(any(result$Full))
  expect_true(any(result$useInIndex))
})

test_that("full_vectors filters correctly", {
  df <- data.frame(
    lastName = c("A", "B", "C"),
    firstName = c("X", "Y", "Z"),
    Index = 1:3,
    Full = c(TRUE, FALSE, TRUE),
    useInIndex = c(FALSE, TRUE, FALSE),
    stringsAsFactors = FALSE
  )
  result <- neighborDir:::full_vectors(df)
  expect_equal(nrow(result), 2)
  expect_true(all(result$Full))
})
