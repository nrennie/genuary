function chart() {
  const width = 600;
  const height = 600;
  const windowX = 20;
  const windowWidth = width - 2 * windowX;
  const windowHeight = (windowWidth * height) / width;
  const windowY = (height - windowHeight) / 2;
  const barHeight = 40;

  const prompt = "> ";
  const tokens = [
    { text: "print", type: "function" },
    { text: "(", type: "punctuation" },
    { text: '"Goodbye, world!"', type: "string" },
    { text: ")", type: "punctuation" },
  ];
  const command = tokens.map((d) => d.text).join("");

  const svg = d3
    .select("#chart")
    .append("svg")
    .attr("viewBox", `0 0 ${width} ${height}`)
    .attr("preserveAspectRatio", "xMidYMid meet")
    .attr("role", "img")
    .attr("aria-label", `${command} prints "Goodbye, world!", then warns that the world has ended`)
    .attr("class", "terminal");

  svg
    .append("rect")
    .attr("class", "terminal-window")
    .attr("x", windowX)
    .attr("y", windowY)
    .attr("width", windowWidth)
    .attr("height", windowHeight)
    .attr("rx", 12);

  svg
    .append("path")
    .attr("class", "terminal-bar")
    .attr(
      "d",
      `M${windowX},${windowY + barHeight}
       v${12 - barHeight}
       a12,12 0 0 1 12,-12
       h${windowWidth - 24}
       a12,12 0 0 1 12,12
       v${barHeight - 12}
       z`
    );

  svg
    .selectAll(".terminal-button")
    .data(["close", "minimise", "maximise"])
    .join("circle")
    .attr("class", (d) => `terminal-button ${d}`)
    .attr("cx", (d, i) => windowX + 22 + i * 22)
    .attr("cy", windowY + barHeight / 2)
    .attr("r", 7);

  const addLine = (row) =>
    svg
      .append("text")
      .attr("class", "terminal-text")
      .attr("x", windowX + 24)
      .attr("y", windowY + barHeight + 55 + row * 46)
      .attr("xml:space", "preserve");

  const line = addLine(0);

  line.append("tspan").attr("class", "terminal-prompt").text(prompt);

  const typed = tokens.map((d) =>
    line.append("tspan").attr("class", `terminal-${d.type}`)
  );

  const cursor = line.append("tspan").attr("class", "terminal-cursor").text("█");

  function show(n) {
    let remaining = n;
    tokens.forEach((d, i) => {
      typed[i].text(d.text.slice(0, Math.max(remaining, 0)));
      remaining -= d.text.length;
    });
  }

  function warn() {
    addLine(2)
      .attr("class", "terminal-text terminal-warning")
      .text("Warning: world has ended");

    const nextLine = addLine(3);
    nextLine.append("tspan").attr("class", "terminal-prompt").text(prompt);
    nextLine.append("tspan").attr("class", "terminal-cursor").text("█");
  }

  function execute() {
    cursor.remove();

    const output = addLine(1);
    output.append("tspan").text("[1] ");
    output.append("tspan").attr("class", "terminal-string").text('"Goodbye, world!"');
  }

  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
    show(command.length);
    execute();
    warn();
    return;
  }

  function type(i) {
    cursor.classed("typing", i > 0 && i < command.length);
    show(i);

    if (i < command.length) {
      const delay = i === 0 ? 1200 : 70 + Math.random() * 160;
      d3.timeout(() => type(i + 1), delay);
    } else {
      d3.timeout(() => {
        execute();
        d3.timeout(warn, 700);
      }, 900);
    }
  }

  type(0);
}

document.addEventListener("DOMContentLoaded", () => chart());