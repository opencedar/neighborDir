test_that("is_not_null_na_empty works correctly", {
  expect_true(neighborDir:::is_not_null_na_empty("hello"))
  expect_true(neighborDir:::is_not_null_na_empty("a"))
  expect_true(neighborDir:::is_not_null_na_empty("123"))

  expect_false(neighborDir:::is_not_null_na_empty(NULL))
  expect_false(neighborDir:::is_not_null_na_empty(NA))
  expect_false(neighborDir:::is_not_null_na_empty(""))
  expect_false(neighborDir:::is_not_null_na_empty(NA_character_))
})
