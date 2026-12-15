box::use(
  bslib[page_fluid],
  shiny[actionButton, div, invalidateLater, moduleServer, NS, observe],
)

box::use(
  app/logic/candle[candle_dimensions, fraction_remaining],
  app/logic/theme[cam_theme],
)

#' @export
ui <- function(id) {
  ns <- NS(id)

  page_fluid(
    theme = cam_theme,
    title = "Cam's Candle",
    div(
      class = "
        d-flex
        flex-column
        align-items-center
        justify-content-center
        memorial-container
      ",
      div(
        id = "candle-container",
        class = "
          d-flex
          flex-column
          align-items-center
          memorial-candle-container
        ",
        div(
          id = "flame",
          class = "memorial-flame",
          div(
            class = "flame-inner"
          )
        ),
        div(
          id = "candle",
          class = "memorial-candle",
          div(
            id = "wick",
            class = "memorial-wick"
          )
        ),
        div(
          class = "memorial-base-container",
          div(
            id = "candle-base",
            class = "memorial-candle-base",
            actionButton(
              ns("relight"),
              "",
              class = "relight-btn"
            )
          )
        )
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
      dims <- candle_dimensions(fraction_remaining(Sys.Date()))
      session$sendCustomMessage("updateCandle", dims)
    })
  })
}
