import { interpolate } from "flubber";

const SHAPES = {
  circle: () => {
    const pts = [];
    for (let i = 0; i < 64; i++) {
      const a = (i / 64) * Math.PI * 2;
      pts.push([Math.cos(a) * 150, Math.sin(a) * 150]);
    }
    return toPath(pts);
  },
  star: () => {
    const pts = [];
    for (let i = 0; i < 10; i++) {
      const a = (i / 10) * Math.PI * 2 - Math.PI / 2;
      const r = i % 2 === 0 ? 160 : 70;
      pts.push([Math.cos(a) * r, Math.sin(a) * r]);
    }
    return toPath(pts);
  },
  heart: () => {
    const pts = [];
    for (let i = 0; i < 64; i++) {
      const t = (i / 64) * Math.PI * 2;
      const x = 16 * Math.pow(Math.sin(t), 3);
      const y = -(13 * Math.cos(t) - 5 * Math.cos(2*t) - 2 * Math.cos(3*t) - Math.cos(4*t));
      pts.push([x * 10, y * 10]);
    }
    return toPath(pts);
  },
  hexagon: () => {
    const pts = [];
    for (let i = 0; i < 6; i++) {
      const a = (i / 6) * Math.PI * 2 - Math.PI / 2;
      pts.push([Math.cos(a) * 160, Math.sin(a) * 160]);
    }
    return toPath(pts);
  },
  spiral: () => {
    const pts = [];
    for (let i = 0; i < 80; i++) {
      const t = (i / 80) * Math.PI * 6;
      const r = 20 + i * 1.8;
      pts.push([Math.cos(t) * r, Math.sin(t) * r]);
    }
    return toPath(pts);
  }
};

function toPath(points) {
  return "M " + points.map(p => p.join(",")).join(" L ") + " Z";
}

const COLORS = [
  "oklch(0.7 0.2 280)",
  "oklch(0.7 0.2 330)",
  "oklch(0.65 0.2 200)",
  "oklch(0.7 0.2 50)",
  "oklch(0.65 0.25 140)"
];
const COLOR_MAP = { circle: 0, star: 1, heart: 2, hexagon: 3, spiral: 4 };

const MorphGallery = {
  mounted() {
    this.path = this.el.querySelector("#morph-path");
    this.currentShape = "circle";
    this.animating = false;

    // Set initial shape
    this.path.setAttribute("d", SHAPES.circle());

    // Auto-rotate through shapes
    this.autoTimer = setInterval(() => {
      if (!this.animating) {
        const names = Object.keys(SHAPES);
        const idx = (names.indexOf(this.currentShape) + 1) % names.length;
        this.morphTo(names[idx]);
      }
    }, 4000);

    this.handleEvent("morph-to", ({ shape }) => {
      this.morphTo(shape);
    });
  },

  morphTo(shape) {
    if (this.animating || shape === this.currentShape) return;
    this.animating = true;

    const fromPath = SHAPES[this.currentShape]();
    const toPath = SHAPES[shape]();
    const interp = interpolate(fromPath, toPath, { maxSegmentLength: 10 });

    const fromColor = COLORS[COLOR_MAP[this.currentShape]];
    const toColor = COLORS[COLOR_MAP[shape]];

    const duration = 800;
    const start = performance.now();

    const animate = (now) => {
      const t = Math.min((now - start) / duration, 1);
      const ease = t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;

      this.path.setAttribute("d", interp(ease));

      if (t < 1) {
        requestAnimationFrame(animate);
      } else {
        this.currentShape = shape;
        this.animating = false;
      }
    };
    requestAnimationFrame(animate);
  },

  destroyed() {
    clearInterval(this.autoTimer);
  }
};

export default MorphGallery;
