import { createSVGElement, clearChildren, getSVGPoint } from "../lib/svg_utils";

const SharedWorld = {
  mounted() {
    this.svg = this.el.querySelector("svg");
    this.bodiesGroup = this.svg.querySelector("#world-bodies");
    this.bodies = {};
    this.targetBodies = {};
    this.raf = null;

    // Click to spawn
    this.svg.addEventListener("click", (e) => {
      const pt = getSVGPoint(this.svg, e.clientX, e.clientY);
      this.pushEvent("add-body", {
        x: Math.round(pt.x),
        y: Math.round(pt.y),
      });
    });

    this.handleEvent("world-update", ({ bodies }) => {
      this.targetBodies = {};
      bodies.forEach(b => { this.targetBodies[b.id] = b; });
    });

    this.animate();
  },

  animate() {
    // Interpolate toward server state
    for (const id in this.targetBodies) {
      const target = this.targetBodies[id];
      if (!this.bodies[id]) {
        this.bodies[id] = { ...target };
      } else {
        const b = this.bodies[id];
        b.x += (target.x - b.x) * 0.3;
        b.y += (target.y - b.y) * 0.3;
        b.radius = target.radius;
        b.color = target.color;
        b.shape = target.shape;
      }
    }

    // Remove bodies no longer in server state
    for (const id in this.bodies) {
      if (!this.targetBodies[id]) delete this.bodies[id];
    }

    // Render
    clearChildren(this.bodiesGroup);
    for (const id in this.bodies) {
      const b = this.bodies[id];
      let el;

      switch (b.shape) {
        case "square":
          el = createSVGElement("rect", {
            x: b.x - b.radius, y: b.y - b.radius,
            width: b.radius * 2, height: b.radius * 2,
            fill: b.color, rx: "3",
          });
          break;
        case "triangle": {
          const pts = [];
          for (let i = 0; i < 3; i++) {
            const a = (i / 3) * Math.PI * 2 - Math.PI / 2;
            pts.push(`${b.x + Math.cos(a) * b.radius},${b.y + Math.sin(a) * b.radius}`);
          }
          el = createSVGElement("polygon", {
            points: pts.join(" "),
            fill: b.color,
          });
          break;
        }
        default:
          el = createSVGElement("circle", {
            cx: b.x, cy: b.y, r: b.radius,
            fill: b.color,
          });
      }

      this.bodiesGroup.appendChild(el);
    }

    this.raf = requestAnimationFrame(() => this.animate());
  },

  destroyed() {
    if (this.raf) cancelAnimationFrame(this.raf);
  }
};

export default SharedWorld;
