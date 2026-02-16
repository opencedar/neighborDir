test_that("validate_config requires mandatory fields", {
  expect_error(
    neighborDir:::validate_config(list()),
    "Missing required config fields"
  )
  expect_error(
    neighborDir:::validate_config(list(google_sheet_url = "x")),
    "Missing required config fields"
  )
})

test_that("validate_config applies defaults", {
  config <- neighborDir:::validate_config(list(
    google_sheet_url = "https://example.com",
    year_range = "2025-2026",
    org_name = "Test Community"
  ))

  expect_equal(config$directory_title, "Test Community Community Directory")
  expect_equal(config$contact_email, "")
  expect_equal(config$columns$last_names, c("LastName1", "LastName2", "LastName3", "LastName4"))
  expect_equal(config$columns$first_names, c("FirstName1", "FirstName2", "FirstName3", "FirstName4"))
  expect_equal(config$output$filename, "Directory_2025.pdf")
  expect_false(config$output$keep_tex)
})

test_that("validate_config preserves user values", {
  config <- neighborDir:::validate_config(list(
    google_sheet_url = "https://example.com",
    year_range = "2025-2026",
    org_name = "Test Community",
    directory_title = "My Custom Title",
    contact_email = "test@example.com"
  ))

  expect_equal(config$directory_title, "My Custom Title")
  expect_equal(config$contact_email, "test@example.com")
})

test_that("read_config errors on missing file", {
  expect_error(
    read_config("/nonexistent/path/config.yml"),
    "Config file not found"
  )
})
