box::use(
  testthat[expect_equal, expect_gt, expect_lt, test_that],
)
box::use(
  app/logic/candle[
    candle_dimensions, candle_year, fraction_remaining, next_anniversary
  ],
)

test_that("next anniversary is Dec 30 on or after today", {
  expect_equal(next_anniversary(as.Date("2026-06-01")), as.Date("2026-12-30"))
  expect_equal(next_anniversary(as.Date("2026-12-30")), as.Date("2026-12-30"))
  expect_equal(next_anniversary(as.Date("2026-12-31")), as.Date("2027-12-30"))
})

test_that("candle is full right after the anniversary and gone on it", {
  expect_equal(fraction_remaining(as.Date("2026-12-31")), 1)
  expect_equal(fraction_remaining(as.Date("2026-12-30")), 0)
})

test_that("candle burns down over the year, every year", {
  # Regression: the start date used to be fixed at 2024-12-30, which made the
  # candle roughly half as tall as it should be from the second year on.
  expect_equal(fraction_remaining(as.Date("2026-07-01")), 182 / 365)
  expect_equal(fraction_remaining(as.Date("2027-07-01")), 182 / 365)
  expect_gt(fraction_remaining(as.Date("2026-12-15")), 0)
  expect_lt(fraction_remaining(as.Date("2026-12-15")), 0.05)
})

test_that("dimensions scale with the fraction remaining", {
  expect_equal(candle_dimensions(1)$candle_height, 260)
  expect_equal(candle_dimensions(0.5)$candle_height, 130)
  expect_equal(candle_dimensions(0)$candle_height, 0)
})

test_that("the candle year moves on when it is relit on Dec 31", {
  expect_equal(candle_year(as.Date("2026-06-01")), 2026)
  expect_equal(candle_year(as.Date("2026-12-30")), 2026)
  expect_equal(candle_year(as.Date("2026-12-31")), 2027)
})
