// Distances are in dial units on a 360-unit face. Velocities are units/second.
export const STEP: number = 1 / 120;
export function limit(n: number, lo: number, hi: number): number {
  return Math.max(lo, Math.min(hi, n));
}
export function length(x: number, y: number): number {
  return Math.sqrt(x * x + y * y);
}

export class Disk {
  x: number;
  y: number;
  r: number;
  invMass: number;
  vx: number = 0;
  vy: number = 0;
  live: boolean = true;
  roll: number = 0;
  constructor(x: number, y: number, r: number, mass: number = 1) {
    this.x = x;
    this.y = y;
    this.r = r;
    this.invMass = mass > 0 ? 1 / mass : 0;
  }
  get speed(): number {
    return length(this.vx, this.vy);
  }
  place(x: number, y: number): void {
    this.x = x;
    this.y = y;
    this.vx = 0;
    this.vy = 0;
    this.live = true;
  }
  advance(dt: number): void {
    this.x += this.vx * dt;
    this.y += this.vy * dt;
    this.roll = (this.roll + ((this.vx + this.vy * 0.63) * dt) / this.r) % (Math.PI * 2);
  }
  resist(deceleration: number, drag: number, dt: number): void {
    const v = this.speed;
    if (v === 0) {
      return;
    }
    const next = Math.max(0, v - (deceleration + drag * v) * dt);
    this.vx *= next / v;
    this.vy *= next / v;
  }
  cap(maximum: number): void {
    const v = this.speed;
    if (v > maximum) {
      this.vx *= maximum / v;
      this.vy *= maximum / v;
    }
  }
}

export class Rail {
  ax: number;
  ay: number;
  bx: number;
  by: number;
  r: number;
  constructor(ax: number, ay: number, bx: number, by: number, radius: number = 0) {
    this.ax = ax;
    this.ay = ay;
    this.bx = bx;
    this.by = by;
    this.r = radius;
  }
}

// Project out initial overlap, then apply a normal impulse only to approaching bodies.
export function collide(a: Disk, b: Disk, bounce: number): number {
  const dx = b.x - a.x;
  const dy = b.y - a.y;
  const rad = a.r + b.r;
  const sq = dx * dx + dy * dy;
  const w = a.invMass + b.invMass;
  if (!a.live || !b.live || sq >= rad * rad || w === 0) {
    return 0;
  }
  const d = Math.sqrt(sq);
  const nx = d > 0.00001 ? dx / d : 1;
  const ny = d > 0.00001 ? dy / d : 0;
  const overlap = (rad - d) / w;
  a.x -= nx * overlap * a.invMass;
  a.y -= ny * overlap * a.invMass;
  b.x += nx * overlap * b.invMass;
  b.y += ny * overlap * b.invMass;
  const closing = (a.vx - b.vx) * nx + (a.vy - b.vy) * ny;
  if (closing <= 0) {
    return 0;
  }
  const impulse = ((1 + bounce) * closing) / w;
  a.vx -= impulse * nx * a.invMass;
  a.vy -= impulse * ny * a.invMass;
  b.vx += impulse * nx * b.invMass;
  b.vy += impulse * ny * b.invMass;
  return closing;
}

// A moving segment supplies its surface velocity at the closest point (flippers, cushions).
export function bank(
  ball: Disk,
  s: Rail,
  bounce: number,
  surfaceX: number = 0,
  surfaceY: number = 0
): number {
  const dx = s.bx - s.ax;
  const dy = s.by - s.ay;
  const t = limit(
    ((ball.x - s.ax) * dx + (ball.y - s.ay) * dy) / Math.max(0.00001, dx * dx + dy * dy),
    0,
    1
  );
  const px = s.ax + t * dx;
  const py = s.ay + t * dy;
  const ox = ball.x - px;
  const oy = ball.y - py;
  const radius = ball.r + s.r;
  const sq = ox * ox + oy * oy;
  if (sq >= radius * radius) {
    return 0;
  }
  const dist = Math.sqrt(sq);
  const normalLength = Math.max(0.00001, length(dx, dy));
  const nx = dist > 0.00001 ? ox / dist : -dy / normalLength;
  const ny = dist > 0.00001 ? oy / dist : dx / normalLength;
  ball.x += nx * (radius - dist);
  ball.y += ny * (radius - dist);
  const approach = (surfaceX - ball.vx) * nx + (surfaceY - ball.vy) * ny;
  if (approach <= 0) {
    return 0;
  }
  ball.vx += nx * approach * (1 + bounce);
  ball.vy += ny * approach * (1 + bounce);
  return approach;
}

export class PullShot {
  angle: number = 0;
  power: number = 0;
  active: boolean = false;
  private sx: number = 0;
  private sy: number = 0;
  private locked: boolean = false;
  private savedAngle: number = 0;
  begin(x: number, y: number, locked: boolean): void {
    this.sx = x;
    this.sy = y;
    this.locked = locked;
    this.savedAngle = this.angle;
    this.power = 0;
    this.active = true;
  }
  move(x: number, y: number): void {
    if (!this.active) {
      return;
    }
    const dx = this.sx - x;
    const dy = this.sy - y;
    const dist = length(dx, dy);
    this.power = limit((dist - 4) / 66, 0, 1);
    if (dist > 5 && !this.locked) {
      this.angle = Math.atan2(dy, dx);
    }
  }
  release(x: number, y: number, ball: Disk, speed: number): boolean {
    if (!this.active) {
      return false;
    }
    this.move(x, y);
    this.active = false;
    if (this.power < 0.065) {
      if (!this.locked && length(x - ball.x, y - ball.y) > 5) {
        this.angle = Math.atan2(y - ball.y, x - ball.x);
      }
      this.power = 0;
      return false;
    }
    const v = speed * (0.085 + this.power * 0.915);
    ball.vx = Math.cos(this.angle) * v;
    ball.vy = Math.sin(this.angle) * v;
    this.power = 0;
    return true;
  }
  cancel(): void {
    if (this.active) {
      this.angle = this.savedAngle;
    }
    this.active = false;
    this.power = 0;
  }
  crown(degrees: number): void {
    if (!this.active) {
      this.angle += degrees * 0.003;
    }
  }
}

export class Random {
  private state: number;
  constructor(seed: number) {
    this.state = seed;
  }
  next(): number {
    this.state = (this.state * 16807) % 2147483647;
    return this.state / 2147483647;
  }
}
