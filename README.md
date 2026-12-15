# Cam's Candle

A Shiny app featuring an animated memorial candle that gently burns down over time, with the option to rekindle its flame each year in remembrance of Cam.

## Features
- Animated candle and flame
- Gradual diminishing effect throughout the year
- Ability to relight the candle annually

## Development
A [Rhino](https://appsilon.github.io/rhino/) app. `renv::restore()`, then `shiny::runApp()`.
Tests and linters: `rhino::test_r()`, `rhino::lint_r()`, `rhino::lint_sass()`, `rhino::lint_js()`.
After editing `app/styles` or `app/js`, rebuild with `rhino::build_sass()` / `rhino::build_js()`.

## Running on a Raspberry Pi
Pushing a `v*` tag builds an arm64 bundle in CI and publishes it as a GitHub Release,
which a Pi Zero 2 W picture frame installs and keeps up to date.
See [deploy/pi/README.md](deploy/pi/README.md).

## Cam’s Story
> Cam was more than a dog—she was a companion, a source of joy, and a reminder to find warmth even in small moments. This project is a way to honor her spirit, letting her light shine on.

## Acknowledgments
Created in loving memory of Cam 💕
