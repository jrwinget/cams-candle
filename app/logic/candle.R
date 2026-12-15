box::use(
  lubridate[make_date, year],
)

#' Date of the anniversary (Dec 30) in a given year.
anniversary_in <- function(yr) {
  make_date(yr, 12, 30)
}

#' Next anniversary on or after `today`.
#' @export
next_anniversary <- function(today = Sys.Date()) {
  this_year <- anniversary_in(year(today))
  if (today > this_year) anniversary_in(year(today) + 1) else this_year
}

#' The year this candle burns for: relit each Dec 31, it carries the year
#' until the next anniversary.
#' @export
candle_year <- function(today = Sys.Date()) {
  year(next_anniversary(today))
}

#' Fraction of the candle left, from 1 (the day after the anniversary, freshly
#' relit) down to 0 (on the anniversary itself).
#' @export
fraction_remaining <- function(today = Sys.Date()) {
  end_date <- next_anniversary(today)
  start_date <- anniversary_in(year(end_date) - 1)
  total_days <- as.numeric(end_date - start_date)
  days_remaining <- as.numeric(end_date - today)

  if (days_remaining >= total_days - 1) {
    return(1)
  }
  max(0, days_remaining / total_days)
}

#' Pixel dimensions sent to the browser for a given fraction remaining. The
#' wick and flame are positioned by CSS on top of the wax column.
#' @export
candle_dimensions <- function(fraction, max_height = 260) {
  list(candle_height = max_height * fraction)
}
