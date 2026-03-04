import { createSVGElement, clearChildren, getSVGPoint, dist } from "../lib/svg_utils";

const NUM_PARTICLES = 120;
const CONNECTION_DIST = 100;
const MOUSE_RADIUS = 150;

const ParticleConstellation = {
  mounted() {
    this.svg = this.el.querySelector("svg");
    this.particles = [];
    this.mouse = { x: 400, y: 300 };
    this.raf = null;

    // Create particle and line groups
    this.lineGroup = createSVGElement("g");
    this.particleGroup = createSVGElement("g");
    this.svg.appendChild(this.lineGroup);
    this.svg.appendChild(this.particleGroup);

    // Initialize particles
    for (let i = 0; i < NUM_PARTICLES; i++) {
      this.particles.push({
        x: Math.random() * 800,
        y: Math.random() * 600,
        vx: (Math.random() - 0.5) * 0.8,
        vy: (Math.random() - 0.5) * 0.8,
        radius: 1.5 + Math.random() * 2,
        hue: 200 + Math.random() * 80,
        el: null,
      });
    }

    // Create SVG elements
    this.particles.forEach(p => {
      p.el = createSVGElement("circle", {
        r: p.radius,
        fill: `oklch(0.75 0.15 ${p.hue})`,
      });
      this.particleGroup.appendChild(p.el);
    });

    // Mouse tracking
    this.svg.addEventListener("mousemove", (e) => {
      const pt = getSVGPoint(this.svg, e.clientX, e.clientY);
      this.mouse.x = pt.x;
      this.mouse.y = pt.y;
    });

    this.svg.addEventListener("mouseleave", () => {
      this.mouse.x = -1000;
      this.mouse.y = -1000;
    });

    this.animate();
  },

  animate() {
    // Update particles
    this.particles.forEach(p => {
      // Mouse attraction
      const d = dist(p.x, p.y, this.mouse.x, this.mouse.y);
      if (d < MOUSE_RADIUS && d > 0) {
        const force = (MOUSE_RADIUS - d) / MOUSE_RADIUS * 0.02;
        p.vx += (this.mouse.x - p.x) / d * force;
        p.vy += (this.mouse.y - p.y) / d * force;
      }

      p.x += p.vx;
      p.y += p.vy;

      // Wrap around
      if (p.x < -10) p.x = 810;
      if (p.x > 810) p.x = -10;
      if (p.y < -10) p.y = 610;
      if (p.y > 610) p.y = -10;

      // Damping
      p.vx *= 0.99;
      p.vy *= 0.99;

      // Random drift
      p.vx += (Math.random() - 0.5) * 0.05;
      p.vy += (Math.random() - 0.5) * 0.05;

      p.el.setAttribute("cx", p.x);
      p.el.setAttribute("cy", p.y);
    });

    // Draw connections
    clearChildren(this.lineGroup);
    for (let i = 0; i < this.particles.length; i++) {
      for (let j = i + 1; j < this.particles.length; j++) {
        const d = dist(
          this.particles[i].x, this.particles[i].y,
          this.particles[j].x, this.particles[j].y
        );
        if (d < CONNECTION_DIST) {
          const opacity = (1 - d / CONNECTION_DIST) * 0.4;
          const line = createSVGElement("line", {
            x1: this.particles[i].x,
            y1: this.particles[i].y,
            x2: this.particles[j].x,
            y2: this.particles[j].y,
            stroke: `oklch(0.7 0.12 240)`,
            "stroke-width": "0.5",
            opacity: opacity,
          });
          this.lineGroup.appendChild(line);
        }
      }
    }

    // Mouse connections
    this.particles.forEach(p => {
      const d = dist(p.x, p.y, this.mouse.x, this.mouse.y);
      if (d < MOUSE_RADIUS) {
        const opacity = (1 - d / MOUSE_RADIUS) * 0.6;
        const line = createSVGElement("line", {
          x1: p.x, y1: p.y,
          x2: this.mouse.x, y2: this.mouse.y,
          stroke: "oklch(0.8 0.2 280)",
          "stroke-width": "0.8",
          opacity: opacity,
        });
        this.lineGroup.appendChild(line);
      }
    });

    this.raf = requestAnimationFrame(() => this.animate());
  },

  destroyed() {
    if (this.raf) cancelAnimationFrame(this.raf);
  }
};

export default ParticleConstellation;
