box::use(
  bslib[bs_theme],
)

#' Plain Bootstrap 5, which bslib ships precompiled: no Sass is compiled at
#' runtime (important on the Pi). The app's colors are set as Bootstrap CSS
#' variables in `app/styles/main.scss`, which Rhino builds into `app.min.css`.
#' @export
cam_theme <- bs_theme(version = 5)
