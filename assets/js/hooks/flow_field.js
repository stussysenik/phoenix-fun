import { createNoise2D } from "../lib/simplex_noise";
import { createSVGElement, clearChildren } from "../lib/svg_utils";

const PALETTES = [
  ["#f59e0b", "#fbbf24", "#fcd34d", "#fef3c7"],
  ["#6366f1", "#818cf8", "#a5b4fc", "#c7d2fe"],
  ["#ec4899", "#f472b6", "#f9a8d4", "#fbcfe8"],
  ["#14b8a6", "#2dd4bf", "#5eead4", "#99f6e4"],
  ["#ef4444", "#f87171", "#fca5a5", "#fecaca"],
];

const NUM_PARTICLES = 800;
const SCALE = 0.005;
const SPEED = 1.5;

const FlowField = {
  mounted() {
    this.svg = this.el.querySelector("svg");
    this.noise = createNoise2D();
    this.paletteIdx = 0;
    this.palette = PALETTES[0];
    this.time = 0;
    this.raf = null;

    // Create path group
    this.pathGroup = createSVGElement("g", { opacity: "0.6" });
    this.svg.appendChild(this.pathGroup);

    this.initParticles();
    this.animate();

    this.handleEvent("reset", () => {
      this.noise = createNoise2D();
      this.time = 0;
      clearChildren(this.pathGroup);
      this.initParticles();
    });

    this.handleEvent("change-palette", () => {
      this.paletteIdx = (this.paletteIdx + 1) % PALETTES.length;
      this.palette = PALETTES[this.paletteIdx];
    });
  },

  initParticles() {
    this.particles = [];
    for (let i = 0; i < NUM_PARTICLES; i++) {
      this.particles.push({
        x: Math.random() * 800,
        y: Math.random() * 600,
        trail: [],
        maxTrail: 30 + Math.floor(Math.random() * 40),
        color: this.palette[Math.floor(Math.random() * this.palette.length)],
        speed: SPEED * (0.5 + Math.random()),
        el: null,
      });
    }

    this.particles.forEach(p => {
      p.el = createSVGElement("path", {
        fill: "none",
        stroke: p.color,
        "stroke-width": "1",
        "stroke-linecap": "round",
      });
      this.pathGroup.appendChild(p.el);
    });
  },

  animate() {
    this.time += 0.003;

    this.particles.forEach(p => {
      const angle = this.noise(p.x * SCALE, p.y * SCALE + this.time) * Math.PI * 4;
      p.x += Math.cos(angle) * p.speed;
      p.y += Math.sin(angle) * p.speed;

      p.trail.push({ x: p.x, y: p.y });
      if (p.trail.length > p.maxTrail) p.trail.shift();

      // Wrap
      if (p.x < 0 || p.x > 800 || p.y < 0 || p.y > 600) {
        p.x = Math.random() * 800;
        p.y = Math.random() * 600;
        p.trail = [];
        p.color = this.palette[Math.floor(Math.random() * this.palette.length)];
        p.el.setAttribute("stroke", p.color);
      }

      // Build path
      if (p.trail.length > 1) {
        let d = `M ${p.trail[0].x.toFixed(1)} ${p.trail[0].y.toFixed(1)}`;
        for (let i = 1; i < p.trail.length; i++) {
          d += ` L ${p.trail[i].x.toFixed(1)} ${p.trail[i].y.toFixed(1)}`;
        }
        p.el.setAttribute("d", d);
      }
    });

    this.raf = requestAnimationFrame(() => this.animate());
  },

  destroyed() {
    if (this.raf) cancelAnimationFrame(this.raf);
  }
};

export default FlowField;
