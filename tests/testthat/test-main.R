box::use(
  htmltools[renderTags],
  shiny[testServer],
  testthat[expect_match, expect_no_error, test_that],
)
box::use(
  app/main[server, ui],
)

test_that("ui renders the candle and its title", {
  rendered <- renderTags(ui("app"))
  expect_match(as.character(rendered$head), "Cam's Candle", fixed = TRUE)
  html <- as.character(rendered$html)
  expect_match(html, "id=\"candle\"", fixed = TRUE)
  expect_match(html, "id=\"flame\"", fixed = TRUE)
})

test_that("server runs without error", {
  expect_no_error(testServer(server, session$flushReact()))
})
