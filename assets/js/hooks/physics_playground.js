import { VerletPoint, VerletStick, Ball } from "../lib/physics_engine";
import { createSVGElement, clearChildren, getSVGPoint } from "../lib/svg_utils";

const COLS = 20;
const ROWS = 14;
const SPACING = 30;
const ITERATIONS = 5;

const PhysicsPlayground = {
  mounted() {
    this.svg = this.el.querySelector("svg");
    this.gravity = 0.5;
    this.points = [];
    this.sticks = [];
    this.balls = [];
    this.dragging = null;
    this.raf = null;

    this.clothGroup = createSVGElement("g");
    this.ballGroup = createSVGElement("g");
    this.svg.appendChild(this.clothGroup);
    this.svg.appendChild(this.ballGroup);

    this.initCloth();
    this.setupMouse();
    this.animate();

    this.handleEvent("reset", () => {
      this.points = [];
      this.sticks = [];
      this.balls = [];
      clearChildren(this.clothGroup);
      clearChildren(this.ballGroup);
      this.initCloth();
    });

    this.handleEvent("toggle-gravity", () => {
      this.gravity = this.gravity === 0 ? 0.5 : 0;
    });

    this.handleEvent("add-ball", () => {
      const colors = ["#6366f1", "#ec4899", "#14b8a6", "#f59e0b", "#8b5cf6"];
      this.balls.push(new Ball(
        200 + Math.random() * 400,
        50,
        12 + Math.random() * 10,
        colors[Math.floor(Math.random() * colors.length)]
      ));
    });
  },

  initCloth() {
    const startX = 400 - (COLS * SPACING) / 2;
    const startY = 40;

    for (let y = 0; y < ROWS; y++) {
      for (let x = 0; x < COLS; x++) {
        const pinned = y === 0 && x % 3 === 0;
        this.points.push(new VerletPoint(startX + x * SPACING, startY + y * SPACING, pinned));
      }
    }

    for (let y = 0; y < ROWS; y++) {
      for (let x = 0; x < COLS; x++) {
        const i = y * COLS + x;
        if (x < COLS - 1) this.sticks.push(new VerletStick(this.points[i], this.points[i + 1]));
        if (y < ROWS - 1) this.sticks.push(new VerletStick(this.points[i], this.points[i + COLS]));
      }
    }
  },

  setupMouse() {
    this.svg.addEventListener("mousedown", (e) => {
      const pt = getSVGPoint(this.svg, e.clientX, e.clientY);
      let closest = null, minDist = 30;
      this.points.forEach(p => {
        const d = Math.sqrt((p.x - pt.x) ** 2 + (p.y - pt.y) ** 2);
        if (d < minDist) { minDist = d; closest = p; }
      });
      if (closest) this.dragging = closest;
    });

    this.svg.addEventListener("mousemove", (e) => {
      if (this.dragging) {
        const pt = getSVGPoint(this.svg, e.clientX, e.clientY);
        this.dragging.x = pt.x;
        this.dragging.y = pt.y;
      }
    });

    const release = () => { this.dragging = null; };
    this.svg.addEventListener("mouseup", release);
    this.svg.addEventListener("mouseleave", release);
  },

  animate() {
    // Physics step
    this.points.forEach(p => p.update(this.gravity));
    for (let i = 0; i < ITERATIONS; i++) {
      this.sticks.forEach(s => s.update());
    }
    this.points.forEach(p => p.constrain(800, 600));
    this.balls.forEach(b => b.update(this.gravity));

    // Render cloth
    clearChildren(this.clothGroup);

    // Draw sticks as lines
    this.sticks.forEach(s => {
      const line = createSVGElement("line", {
        x1: s.p1.x, y1: s.p1.y,
        x2: s.p2.x, y2: s.p2.y,
        stroke: "oklch(0.6 0.15 220)",
        "stroke-width": "1",
        opacity: "0.6",
      });
      this.clothGroup.appendChild(line);
    });

    // Draw points
    this.points.forEach(p => {
      const circle = createSVGElement("circle", {
        cx: p.x, cy: p.y,
        r: p.pinned ? 4 : 2,
        fill: p.pinned ? "oklch(0.8 0.2 50)" : "oklch(0.7 0.15 220)",
      });
      this.clothGroup.appendChild(circle);
    });

    // Render balls
    clearChildren(this.ballGroup);
    this.balls.forEach(b => {
      const circle = createSVGElement("circle", {
        cx: b.x, cy: b.y, r: b.radius,
        fill: b.color, opacity: "0.85",
      });
      this.ballGroup.appendChild(circle);
    });

    this.raf = requestAnimationFrame(() => this.animate());
  },

  destroyed() {
    if (this.raf) cancelAnimationFrame(this.raf);
  }
};

export default PhysicsPlayground;
