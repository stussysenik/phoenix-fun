import { getSVGPoint } from "../lib/svg_utils";

const CollaborativeGarden = {
  mounted() {
    this.svg = this.el.querySelector("svg");
    this.throttleTimer = null;

    // Override phx-mousemove to use SVG coordinates
    this.svg.addEventListener("mousemove", (e) => {
      if (this.throttleTimer) return;
      this.throttleTimer = setTimeout(() => { this.throttleTimer = null; }, 100); // 10Hz

      const pt = getSVGPoint(this.svg, e.clientX, e.clientY);
      this.pushEvent("cursor-move", {
        x: Math.round(pt.x),
        y: Math.round(pt.y),
      });
    });

    this.svg.addEventListener("click", (e) => {
      const pt = getSVGPoint(this.svg, e.clientX, e.clientY);
      this.pushEvent("plant-flower", {
        x: Math.round(pt.x),
        y: Math.round(pt.y),
      });
    });

    // Prevent default phx-mousemove/click from firing with wrong coords
    this.svg.removeAttribute("phx-mousemove");
    this.svg.removeAttribute("phx-click");
  },

  destroyed() {
    if (this.throttleTimer) clearTimeout(this.throttleTimer);
  }
};

export default CollaborativeGarden;
