$(document).ready(() => {
  document.getElementById('candle-base').title = 'Click to relight the candle';

  // The wick and flame are positioned by CSS on top of the wax column.
  Shiny.addCustomMessageHandler('updateCandle', (data) => {
    document.getElementById('candle').style.setProperty('--wax', `${data.candle_height}px`);
    document.getElementById('candle-year').textContent = data.year;
  });
});
