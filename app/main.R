box::use(
  bslib[page_fluid],
  shiny[actionButton, div, invalidateLater, moduleServer, NS, observe],
)

box::use(
  app/logic/candle[candle_dimensions, candle_year, fraction_remaining],
  app/logic/theme[cam_theme],
)

#' @export
ui <- function(id) {
  ns <- NS(id)

  page_fluid(
    theme = cam_theme,
    title = "Cam's Candle",
    div(
      class = "d-flex flex-column align-items-center justify-content-center
        memorial-container",
      div(
        id = "candle-container",
        class = "memorial-candle-container",
        # The wick and flame live inside the wax column, so they always sit on
        # top of it as it burns down; only the column's height changes.
        div(
          id = "candle",
          class = "memorial-candle",
          div(id = "wick", class = "memorial-wick"),
          div(
            id = "flame",
            class = "memorial-flame",
            div(class = "flame-inner")
          )
        ),
        # Brass chamberstick: socket cup, dish and ring handle.
        div(
          id = "candle-base",
          class = "memorial-holder",
          div(class = "holder-handle"),
          div(class = "holder-dish"),
          div(class = "holder-socket"),
          actionButton(ns("relight"), "", class = "relight-btn")
        )
      ),
      div(
        class = "memorial-inscription",
        div(class = "inscription-name", "Cam"),
        div(class = "inscription-line", "always our girl"),
        div(id = "candle-year", class = "inscription-year")
      )
    )
  )
}

#' @export
server <- function(id) {
  moduleServer(id, function(input, output, session) {
    observe({
      # A kiosk keeps one session open for months, so recompute hourly. This
      # also corrects the candle once the clock syncs after an offline boot.
      invalidateLater(60 * 60 * 1000)
      today <- Sys.Date()
      message <- candle_dimensions(fraction_remaining(today))
      message$year <- candle_year(today)
      session$sendCustomMessage("updateCandle", message)
    })
  })
}
