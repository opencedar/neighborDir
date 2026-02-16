test_that("resolve_section_path returns NULL for FALSE sections", {
  config <- list(sections = list(tennis = FALSE))
  result <- neighborDir:::resolve_section_path("tennis", config, ".")
  expect_null(result)
})

test_that("resolve_section_path errors on missing override file", {
  config <- list(sections = list(tennis = "nonexistent.tex"))
  expect_error(
    neighborDir:::resolve_section_path("tennis", config, "."),
    "Section override file not found"
  )
})

test_that("resolve_section_path uses package default for NULL", {
  config <- list(sections = list(tennis = NULL))
  # This only works when the package is installed, so skip in dev mode
  skip_if_not_installed("neighborDir")
  result <- neighborDir:::resolve_section_path("tennis", config, ".")
  expect_true(is.character(result))
  expect_true(grepl("tennis\\.tex$", result))
})

test_that("generate_title_page_latex includes required elements", {
  config <- list(
    directory_title = "Test Directory",
    year_range = "2025-2026",
    title_page = list(
      subtitle = "Special Edition",
      cover_image = "cover.jpg",
      footer_text = "Contact us"
    )
  )
  result <- neighborDir:::generate_title_page_latex(config)
  expect_true(grepl("Test Directory", result))
  expect_true(grepl("2025-2026", result))
  expect_true(grepl("Special Edition", result))
  expect_true(grepl("cover.jpg", result))
  expect_true(grepl("Contact us", result))
  expect_true(grepl("\\\\begin\\{titlepage\\}", result))
  expect_true(grepl("\\\\end\\{titlepage\\}", result))
})

test_that("generate_title_page_latex handles no subtitle", {
  config <- list(
    directory_title = "Test Directory",
    year_range = "2025-2026",
    title_page = list(
      subtitle = NULL,
      cover_image = NULL,
      footer_text = ""
    )
  )
  result <- neighborDir:::generate_title_page_latex(config)
  expect_false(grepl("Special Edition", result))
  expect_true(grepl("Test Directory", result))
})

test_that("generate_board_latex includes all board sections", {
  config <- list(
    org_name = "Test Park",
    year_range = "2025-2026",
    board = list(
      officers = list(
        list(title = "President", name = "Alice Smith")
      ),
      directors = list("Bob Jones"),
      members_at_large = list("Carol White"),
      committee_chairs = list(
        list(committee = "House", chair = "Dave Brown")
      ),
      caretaker_info = "Call 555-1234"
    )
  )
  result <- neighborDir:::generate_board_latex(config)
  expect_true(grepl("Test Park 2025-2026 Board", result))
  expect_true(grepl("Alice Smith", result))
  expect_true(grepl("Bob Jones", result))
  expect_true(grepl("Carol White", result))
  expect_true(grepl("Dave Brown", result))
  expect_true(grepl("Call 555-1234", result))
})
