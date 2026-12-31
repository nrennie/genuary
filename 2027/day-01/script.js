function drawPlot(data) {
  const config = {
    "settings": {
      "width": 600,
      "height": 600
    },
    "style": {
      "padding": 10,
      "bgCol": "#000000",
      "colPalette": ["#D90368", "#31BFC4", "#F4E409", "#04A777", "#F75C03", "#870C97"]
    }
  }

  const width = config.settings.width;
  const height = config.settings.height;
  const padding = config.style.padding;



  // Scales
  const x = d3.scaleLinear().range([0, width]).domain([0, 366]);

  const y = d3.scaleLinear().range([0, height]).domain([0.5, 6.5]);

  const alphaScale = d3.scaleLinear().domain([0, 720]).range([0.1, 0.9]);

  const colour = d3
    .scaleOrdinal()
    .domain(["2021", "2022", "2023", "2024", "2025", "2026"])
    .range(config.style.colPalette);

  // Plot set up
  const chartContainer = d3
    .select("#chart")
    .style("background-color", config.style.bgCol)
    .style("padding", padding + "px")
    .style("width", width + padding * 2 + "px");

  const svg = chartContainer
    .append("svg")
    .attr("viewBox", `0 0 ${width} ${height}`)
    .attr("preserveAspectRatio", "xMidYMid meet")
    .style("width", "100%")
    .style("height", "auto")
    .append("g");

  // Plot
  svg
    .selectAll("rect")
    .data(data)
    .enter()
    .append("rect")
    .attr("class", "tooltipText")
    .attr("x", (d) => x(d.start_day))
    .attr("y", (d) => y(d.y_start - 0.45))
    .attr("width", (d) => x(d.width))
    .attr("height", y(1.4))
    .attr("fill", (d) => colour(d.col_start_year))
    .attr("fill-opacity", (d) => alphaScale(d.pages))
    .style("stroke", '#000000');

}

d3.csv("data/data.csv", (d) => ({
  start_day: +d.start_day,
  days_to_read: +d.days_to_read,
  y_start: +d.y_start,
  col_start_year: d.col_start_year,
  pages: +d.pages,
  width: +d.width,
})).then((data) => {
  drawPlot(data);
});
