export class VerletPoint {
  constructor(x, y, pinned = false) {
    this.x = x;
    this.y = y;
    this.oldX = x;
    this.oldY = y;
    this.pinned = pinned;
  }

  update(gravity = 0.5, damping = 0.99) {
    if (this.pinned) return;
    const vx = (this.x - this.oldX) * damping;
    const vy = (this.y - this.oldY) * damping;
    this.oldX = this.x;
    this.oldY = this.y;
    this.x += vx;
    this.y += vy + gravity;
  }

  constrain(width, height) {
    if (this.pinned) return;
    if (this.x < 0) { this.x = 0; this.oldX = 0; }
    if (this.x > width) { this.x = width; this.oldX = width; }
    if (this.y < 0) { this.y = 0; this.oldY = 0; }
    if (this.y > height) { this.y = height; this.oldY = height; }
  }
}

export class VerletStick {
  constructor(p1, p2, length = null) {
    this.p1 = p1;
    this.p2 = p2;
    this.length = length || Math.sqrt((p2.x - p1.x) ** 2 + (p2.y - p1.y) ** 2);
  }

  update() {
    const dx = this.p2.x - this.p1.x;
    const dy = this.p2.y - this.p1.y;
    const dist = Math.sqrt(dx * dx + dy * dy);
    const diff = (this.length - dist) / dist / 2;

    if (!this.p1.pinned) {
      this.p1.x -= dx * diff;
      this.p1.y -= dy * diff;
    }
    if (!this.p2.pinned) {
      this.p2.x += dx * diff;
      this.p2.y += dy * diff;
    }
  }
}

export class Ball {
  constructor(x, y, radius = 15, color = "#6366f1") {
    this.x = x;
    this.y = y;
    this.vx = (Math.random() - 0.5) * 4;
    this.vy = 0;
    this.radius = radius;
    this.color = color;
  }

  update(gravity = 0.5, width = 800, height = 600) {
    this.vy += gravity;
    this.x += this.vx;
    this.y += this.vy;

    // Bounce
    if (this.x - this.radius < 0) { this.x = this.radius; this.vx *= -0.8; }
    if (this.x + this.radius > width) { this.x = width - this.radius; this.vx *= -0.8; }
    if (this.y + this.radius > height) { this.y = height - this.radius; this.vy *= -0.8; }

    this.vx *= 0.999;
  }
}
