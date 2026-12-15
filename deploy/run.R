# Production entrypoint. Does what `rhino::app()` does (box path, /static
# resources, head tags), without needing rhino and its dev tooling at runtime.
#
# Run from the app root, skipping .Rprofile so renv doesn't bootstrap:
#   R_LIBS=/path/to/lib Rscript --vanilla deploy/run.R

options(
  box.path = getwd(),
  shiny.host = Sys.getenv("CANDLE_HOST", "127.0.0.1"),
  shiny.port = as.integer(Sys.getenv("CANDLE_PORT", "3838"))
)

shiny::addResourcePath("static", file.path(getwd(), "app", "static"))

box::use(app/main)

static_tag <- function(path, tag) {
  if (file.exists(file.path("app", "static", path))) tag
}

head_tags <- shiny::tags$head(
  static_tag(
    "js/app.min.js",
    shiny::tags$script(src = "static/js/app.min.js")
  ),
  static_tag(
    "css/app.min.css",
    shiny::tags$link(
      rel = "stylesheet", href = "static/css/app.min.css", type = "text/css"
    )
  ),
  static_tag(
    "favicon.ico",
    shiny::tags$link(rel = "icon", href = "static/favicon.ico", sizes = "any")
  )
)

app <- shiny::shinyApp(
  ui = function(request) shiny::tagList(head_tags, main$ui("app")),
  server = function(input, output, session) main$server("app")
)

shiny::runApp(app, launch.browser = FALSE)
