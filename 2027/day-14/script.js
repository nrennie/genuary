function chart() {
  // Set the dimensions of the chart
  const width = 600;
  const height = 600;
  const marginTop = 110;
  const marginRight = 20;
  const marginLeft = 20;
  const marginBottom = 70;
  const n_lines = 10;
  const line_drop = 25;
  const wheel_radius = 20;
  const roll_acceleration = 300;
  const gravity = 900;
  const pause_duration = 600;

  // Select the chart container
  const chartContainer = d3.select("#chart");

  // Axes
  const x = d3
    .scaleLinear()
    .domain([0.5, 10.5])
    .range([marginLeft, width - marginRight]);

  const y = d3
    .scaleLinear()
    .domain([0.5, 10.5])
    .range([height - marginBottom, marginTop]);

  // Create the SVG container
  const svg = chartContainer
    .append("svg")
    .attr("viewBox", `0 0 ${width} ${height}`)
    .attr("preserveAspectRatio", "xMidYMid meet")
    .style("width", "100%")
    .style("height", "auto")
    .append("g");

  // Plot goes here
  const side = d3.min([
    width - marginLeft - marginRight,
    height - marginTop - marginBottom,
  ]);
  const left = (width - side) / 2;
  const right = left + side;
  const top = marginTop;
  const bottom = top + side;
  const gap = 3 * wheel_radius;
  const run = side - gap;
  const slope = line_drop / run;
  const angle = Math.atan(slope);
  const top_offset = 2.5 * wheel_radius;
  const spacing = (side - top_offset - line_drop) / n_lines;

  const lines = d3.range(n_lines).map((i) => {
    const direction = i % 2 === 0 ? 1 : -1;
    const start_x = direction === 1 ? left : right;
    const start_y = top + top_offset + i * spacing;
    return {
      direction,
      start_x,
      start_y,
      end_x: start_x + direction * run,
      end_y: start_y + line_drop,
    };
  });

  svg
    .selectAll(".ramp")
    .data(lines)
    .join("line")
    .attr("class", "ramp")
    .attr("x1", (d) => d.start_x)
    .attr("y1", (d) => d.start_y)
    .attr("x2", (d) => d.end_x)
    .attr("y2", (d) => d.end_y);

  const wheel = svg.append("g");

  wheel.append("circle").attr("class", "wheel").attr("r", wheel_radius);

  wheel
    .selectAll(".spoke")
    .data([0, 45, 90, 135])
    .join("line")
    .attr("class", "spoke")
    .attr("x1", -wheel_radius)
    .attr("x2", wheel_radius)
    .attr("transform", (d) => `rotate(${d})`);

  const centre_y = (line, distance) =>
    line.start_y + slope * distance - wheel_radius / Math.cos(angle);

  const to_degrees = (distance) => (distance / wheel_radius) * (180 / Math.PI);

  const segments = [];
  let current_x = left + wheel_radius;
  let rotation = 0;

  lines.forEach((line, i) => {
    const u_start = (current_x - line.start_x) * line.direction;
    const u_end = run + wheel_radius * Math.sin(angle);
    const roll_distance = (u_end - u_start) / Math.cos(angle);
    const roll_rotation = rotation;

    segments.push({
      duration: Math.sqrt((2 * roll_distance) / roll_acceleration) * 1000,
      at: (p) => {
        const progress = d3.easeQuadIn(p);
        const u = u_start + (u_end - u_start) * progress;
        return {
          x: line.start_x + line.direction * u,
          y: centre_y(line, u),
          rotation:
            roll_rotation + line.direction * to_degrees(roll_distance * progress),
        };
      },
    });

    rotation += line.direction * to_degrees(roll_distance);

    const from_x = line.start_x + line.direction * u_end;
    const from_y = centre_y(line, u_end);
    const to_x = from_x + line.direction * wheel_radius;
    const next_line = lines[i + 1];
    const to_y = next_line
      ? centre_y(next_line, (to_x - next_line.start_x) * next_line.direction)
      : bottom - wheel_radius;
    const fall_rotation = rotation;

    segments.push({
      duration: Math.sqrt((2 * (to_y - from_y)) / gravity) * 1000,
      at: (p) => ({
        x: from_x + (to_x - from_x) * d3.easeQuadOut(p),
        y: from_y + (to_y - from_y) * d3.easeQuadIn(p),
        rotation: fall_rotation + line.direction * to_degrees(wheel_radius * p),
      }),
    });

    rotation += line.direction * to_degrees(wheel_radius);
    current_x = to_x;
  });

  const final_state = segments[segments.length - 1].at(1);
  segments.push({ duration: pause_duration, at: () => final_state });

  const total_duration = d3.sum(segments, (d) => d.duration);

  d3.timer((elapsed) => {
    let time = elapsed % total_duration;
    const segment =
      segments.find((d) => {
        if (time < d.duration) return true;
        time -= d.duration;
        return false;
      }) || segments[segments.length - 1];
    const state = segment.at(time / segment.duration);
    wheel.attr(
      "transform",
      `translate(${state.x}, ${state.y}) rotate(${state.rotation})`
    );
  });

}

document.addEventListener("DOMContentLoaded", () => chart());