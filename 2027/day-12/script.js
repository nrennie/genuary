function chart() {
  const width = 600;
  const height = 600;
  const ratio = 2;
  const runnerCount = 10;
  const rainRate = 45;
  const fadeInterval = 0.4;
  const fadeAmount = 0.04;

  function createCanvas(w, h) {
    const canvas = document.createElement("canvas");
    canvas.width = w;
    canvas.height = h;
    return canvas;
  }

  const canvas = createCanvas(width * ratio, height * ratio);
  d3.select("#chart").append(() => canvas);
  const context = canvas.getContext("2d");

  const water = createCanvas(width * ratio, height * ratio);
  const wet = water.getContext("2d");
  wet.scale(ratio, ratio);

  function createBackground() {
    const layer = createCanvas(width * ratio, height * ratio);
    const ctx = layer.getContext("2d");
    const sky = ctx.createLinearGradient(0, 0, 0, layer.height);
    [
      [0, "#d4d5d9"],
      [0.25, "#b9babd"],
      [0.45, "#77797a"],
      [1, "#5c5f60"],
    ].forEach(([stop, colour]) => sky.addColorStop(stop, colour));
    ctx.fillStyle = sky;
    ctx.fillRect(0, 0, layer.width, layer.height);
    return layer;
  }

  function createSprite() {
    const size = 128;
    const sprite = createCanvas(size, size);
    const ctx = sprite.getContext("2d");
    const image = ctx.createImageData(size, size);
    const waves = [2, 3, 5].map((k) => ({
      k,
      amplitude: d3.randomUniform(0.02, 0.2 / k)(),
      phase: Math.random() * 2 * Math.PI,
    }));
    const clamp = (v) => Math.max(0, Math.min(1, v));
    const smooth = (a, b, v) => {
      const t = clamp((v - a) / (b - a));
      return t * t * (3 - 2 * t);
    };
    const mix = (a, b, t) => a + (b - a) * t;

    for (let py = 0; py < size; py++) {
      for (let px = 0; px < size; px++) {
        const x = (px / size) * 2.6 - 1.3;
        const y = (py / size) * 2.6 - 1.3;
        const angle = Math.atan2(y, x);
        const edge =
          1 + d3.sum(waves, (w) => w.amplitude * Math.sin(w.k * angle + w.phase));
        const q = Math.hypot(x, y) / edge;
        if (q >= 1) continue;
        const crescent =
          smooth(-0.15, 0.45, y - 0.25 * x * x) *
          smooth(0.3, 0.6, q) *
          (1 - smooth(0.82, 0.95, q));
        const cap = smooth(0.35, -0.55, y);
        const rim = smooth(0.75, 0.98, q);
        let shade = mix(105, 22, cap);
        shade = mix(shade, 244, crescent);
        shade = mix(shade, 35, rim);
        let alpha = Math.max(0.3, cap * 0.92, crescent, rim * 0.8);
        alpha *= 1 - smooth(0.94, 1, q);
        const i = (py * size + px) * 4;
        image.data[i] = shade;
        image.data[i + 1] = shade + 2;
        image.data[i + 2] = shade + 5;
        image.data[i + 3] = alpha * 255;
      }
    }
    ctx.putImageData(image, 0, 0);
    return sprite;
  }

  const background = createBackground();
  const sprites = d3.range(24).map(createSprite);
  const randomSprite = () => sprites[d3.randomInt(sprites.length)()];

  function stamp(ctx, sprite, x, y, rx, ry) {
    ctx.drawImage(sprite, x - rx * 1.3, y - ry * 1.3, rx * 2.6, ry * 2.6);
  }

  function addDrop(x, y, r) {
    stamp(wet, randomSprite(), x, y, r, r * d3.randomUniform(0.85, 1.35)());
  }

  function rainDrop() {
    addDrop(
      Math.random() * width,
      Math.random() * height,
      0.6 + Math.pow(Math.random(), 5) * 5
    );
  }

  function bigDrop() {
    addDrop(
      Math.random() * width,
      Math.random() * height,
      d3.randomUniform(7, 16)()
    );
  }

  d3.range(600).forEach(rainDrop);
  d3.range(18).forEach(bigDrop);

  function createRunner(y) {
    const x = Math.random() * width;
    return {
      x,
      y,
      lastX: x,
      lastY: y,
      r: d3.randomUniform(3.5, 7)(),
      speed: 0,
      target: 0,
      drift: 0,
      wait: Math.random() * 3,
      sprite: randomSprite(),
    };
  }

  let runners = d3.range(runnerCount).map(() => createRunner(Math.random() * height));

  function line(d, offset, lineWidth, colour) {
    wet.beginPath();
    wet.moveTo(d.lastX + offset, d.lastY);
    wet.lineTo(d.x + offset, d.y);
    wet.lineWidth = lineWidth;
    wet.strokeStyle = colour;
    wet.stroke();
  }

  function drawTrack(d) {
    const w = d.r * (0.55 + 0.25 * Math.sin(d.y / 7) + Math.random() * 0.15);

    wet.save();
    wet.globalCompositeOperation = "destination-out";
    line(d, 0, d.r * 1.5, "#000");
    wet.restore();

    wet.lineCap = "round";
    line(d, 0, w, "rgba(70, 74, 80, 0.22)");
    line(d, -w / 2, 0.9, "rgba(30, 33, 38, 0.55)");
    if (Math.random() < 0.85) {
      line(d, w * 0.3, Math.max(w * 0.3, 0.7), "rgba(244, 246, 250, 0.8)");
    }
    if (Math.random() < 0.08) {
      addDrop(
        d.x + d3.randomUniform(-w, w)(),
        d.y,
        d3.randomUniform(1, d.r * 0.6)()
      );
    }
  }

  function updateRunner(d, dt) {
    d.wait -= dt;
    if (d.wait <= 0) {
      const paused = Math.random() < 0.35;
      d.target = paused ? 0 : d3.randomUniform(30, 130)();
      d.drift = d3.randomNormal(0, 0.18)();
      d.wait = d3.randomUniform(0.15, paused ? 1.5 : 0.7)();
    }
    d.speed += (d.target - d.speed) * Math.min(dt * 6, 1);
    d.y += d.speed * dt;
    d.x += d.speed * dt * (d.drift + d3.randomNormal(0, 0.35)());

    if (Math.hypot(d.x - d.lastX, d.y - d.lastY) > 2.5) {
      drawTrack(d);
      d.lastX = d.x;
      d.lastY = d.y;
    }
  }

  let previous = 0;
  let rainDue = 0;
  let fadeDue = 0;

  d3.timer((elapsed) => {
    const dt = Math.min((elapsed - previous) / 1000, 0.05);
    previous = elapsed;

    fadeDue += dt;
    if (fadeDue >= fadeInterval) {
      fadeDue = 0;
      wet.save();
      wet.globalCompositeOperation = "destination-out";
      wet.fillStyle = `rgba(0, 0, 0, ${fadeAmount})`;
      wet.fillRect(0, 0, width, height);
      wet.restore();
    }

    rainDue += dt * rainRate;
    while (rainDue >= 1) {
      rainDrop();
      rainDue -= 1;
    }
    if (Math.random() < dt * 0.8) bigDrop();

    runners.forEach((d) => updateRunner(d, dt));
    runners = runners.map((d) =>
      d.y - d.r * 2 > height ? createRunner(-20) : d
    );

    context.drawImage(background, 0, 0);
    context.drawImage(water, 0, 0);
    context.save();
    context.scale(ratio, ratio);
    runners.forEach((d) =>
      stamp(context, d.sprite, d.x, d.y, d.r, d.r * (1.3 + d.speed / 300))
    );
    context.restore();
  });
}

document.addEventListener("DOMContentLoaded", () => chart());