import { Game, Cue } from './Game';
import { Disk, Rail, length, limit, collide, bank } from './Physics';
import {
  Ink,
  Stamp,
  MaterialLayer,
  Surface,
  disk,
  ring,
  line,
  poly,
  backdrop,
  sphere,
  texture
} from '../graphics/Ink';

class Flipper {
  x: number;
  side: number;
  angle: number = 0.43;
  rail: Rail;
  constructor(x: number, side: number) {
    this.x = x;
    this.side = side;
    this.rail = new Rail(x, 250, x + side * 27, 261, 3.5);
  }
  update(b: Disk, pressed: boolean, dt: number): number {
    const goal = pressed ? -0.5 : 0.43;
    const old = this.angle;
    this.angle += limit(goal - this.angle, -11.5 * dt, 7.5 * dt);
    const omega = (this.angle - old) / dt;
    this.rail.bx = this.x + this.side * 29 * Math.cos(this.angle);
    this.rail.by = 250 + 29 * Math.sin(this.angle);
    const px = b.x - this.x;
    const py = b.y - 250;
    // Mirrored pivots reverse the sign of the surface angular velocity.
    return bank(b, this.rail, 0.68, -this.side * omega * py, this.side * omega * px);
  }
}

export class Pinball extends Game {
  ball: Disk = new Disk(249, 231, 5.4);
  bumpers: Disk[] = [new Disk(150, 138, 13, 0), new Disk(204, 136, 13, 0), new Disk(179, 171, 12, 0)];
  flippers: Flipper[] = [new Flipper(144, 1), new Flipper(216, -1)];
  rails: Rail[] = [
    new Rail(105, 131, 123, 105, 3),
    new Rail(123, 105, 150, 92, 3),
    new Rail(150, 92, 202, 92, 3),
    new Rail(202, 92, 235, 105, 3),
    new Rail(235, 105, 251, 130, 3),
    new Rail(251, 130, 259, 161, 3),
    new Rail(259, 161, 259, 253, 3),
    new Rail(237, 157, 237, 249, 2),
    new Rail(237, 249, 216, 258, 2),
    new Rail(105, 131, 101, 200, 3),
    new Rail(101, 200, 114, 231, 3),
    new Rail(114, 231, 143, 249, 3),
    new Rail(232, 201, 230, 229, 2),
    new Rail(230, 229, 217, 245, 2),
    new Rail(122, 194, 132, 217, 2),
    new Rail(132, 217, 142, 220, 2),
    new Rail(224, 194, 216, 214, 2),
    new Rail(216, 214, 209, 219, 2)
  ];
  private launchGate: Rail = new Rail(239, 130, 259, 150, 2);
  score: number = 0;
  ballsLeft: number = 3;
  ready: boolean = true;
  held: boolean = false;
  private heat: number[] = [0, 0, 0];
  private delay: number = 0;
  status(): string {
    return this.score + ' 分    余球 ' + this.ballsLeft;
  }
  tip(): string {
    return this.ready ? '轻点发球' : '按住抬双挡板，松手回落';
  }
  awake(): boolean {
    return !this.ready || this.held || this.ripples.length > 0;
  }
  down(x: number, y: number): void {
    if (this.ready) {
      this.ready = false;
      this.ball.place(249, 231);
      this.ball.vx = -2;
      this.ball.vy = -360;
      this.signal(Cue.Flip);
    }
    this.held = true;
  }
  move(x: number, y: number): void {}
  up(x: number, y: number): void {
    this.held = false;
  }
  cancel(): void {
    this.held = false;
  }
  private drain(): void {
    this.ballsLeft--;
    this.signal(Cue.Miss);
    this.held = false;
    if (this.ballsLeft === 0) {
      this.result = '本台结算';
      this.summary = '三颗弹珠，共 ' + this.score + ' 分';
      this.eligible = this.score > 0;
      this.record = this.score;
      return;
    }
    this.ready = true;
    this.ball.place(249, 231);
    for (let i = 0; i < this.flippers.length; i++) {
      this.flippers[i].angle = 0.43;
      this.flippers[i].update(this.ball, false, 1 / 120);
    }
  }
  step(dt: number): void {
    if (this.result.length > 0 || this.ready) {
      return;
    }
    const b = this.ball;
    this.delay = Math.max(0, this.delay - dt);
    b.vy += 169 * dt;
    b.resist(0, 0.045, dt);
    b.cap(430);
    b.advance(dt);
    if (b.vy > 0 && b.x > 234 && b.y < 163) {
      bank(b, this.launchGate, 0.48);
    }
    for (let i = 0; i < this.rails.length; i++) {
      const impact = bank(b, this.rails[i], 0.78);
      if (impact > 62) {
        this.signal(Cue.Tap, Math.min(1, impact / 285));
      }
    }
    for (let i = 0; i < this.bumpers.length; i++) {
      this.heat[i] = Math.max(0, this.heat[i] - dt);
      const o = this.bumpers[i];
      const hit = collide(b, o, 0.97);
      if (hit > 1 && this.heat[i] === 0) {
        const d = Math.max(0.1, length(b.x - o.x, b.y - o.y));
        b.vx += ((b.x - o.x) / d) * 64;
        b.vy += ((b.y - o.y) / d) * 64;
        this.score += 50;
        this.heat[i] = 0.14;
        this.burst(o.x, o.y, '#f5c87d', 0.8);
        this.signal(Cue.Pocket, Math.min(1, 0.35 + hit / 260));
      }
    }
    for (let i = 0; i < this.flippers.length; i++) {
      if (this.flippers[i].update(b, this.held, dt) > 42 && this.delay === 0) {
        this.score += 5;
        this.delay = 0.12;
        this.signal(Cue.Flip);
      }
    }
    if (b.y > 276 || b.x < 85 || b.x > 278) {
      this.drain();
    }
  }
  base(c: Ink, stamp: Stamp): void {
    backdrop(c, '#573744', '#190f1a');
    poly(
      c,
      [
        97, 197, 101, 132, 120, 102, 147, 88, 204, 88, 237, 101, 255, 128, 263, 162, 263, 252, 238, 268,
        122, 268, 100, 239
      ],
      '#51303e',
      '#ab805e',
      2.1
    );
    stamp(
      c,
      new MaterialLayer(
        Surface.Enamel,
        98,
        89,
        164,
        179,
        0.84,
        [
          101, 196, 105, 133, 123, 105, 149, 92, 202, 92, 234, 104, 252, 130, 259, 162, 259, 250, 237,
          264, 124, 264, 104, 238
        ]
      )
    );
    texture(c, 119, 113, 118, 128, 290, 'rgba(255,222,167,0.12)');
    c.save();
    c.strokeStyle = '#947147';
    c.lineWidth = 0.9;
    for (let i = 0; i < 3; i++) {
      c.beginPath();
      c.arc(178, 161, 37 + i * 4, Math.PI * 1.07, Math.PI * 1.94);
      c.stroke();
    }
    c.restore();
    for (let i = 0; i < 3; i++) {
      const x = 158 + i * 19;
      poly(
        c,
        [x, 103, x + 2, 108, x + 7, 109, x + 2, 111, x, 116, x - 2, 111, x - 7, 109, x - 2, 108],
        '#e3c48b'
      );
    }
    for (let i = 0; i < this.rails.length; i++) {
      const s = this.rails[i];
      line(c, s.ax, s.ay, s.bx, s.by, '#36282e', s.r * 2 + 2);
      line(c, s.ax, s.ay - 1, s.bx, s.by - 1, '#b69266', s.r * 2);
      line(c, s.ax, s.ay - 2, s.bx, s.by - 2, '#e3c49a', 1);
    }
    for (let j = 0; j < 2; j++) {
      const x = 136 + j * 85;
      poly(c, [x - 6, 194, x + 7, 206, x - 1, 205, x + 2, 215, x - 8, 202, x - 2, 203], '#dc9576');
    }
    for (let k = 0; k < 6; k++) {
      line(c, 245, 245 + k * 2, 253, 244 + k * 2, '#b7a795', 1);
    }
    line(c, 239, 130, 259, 150, '#bba485', 1.5);
    disk(c, 258, 149, 2, '#ddc398');
    line(c, 168, 266, 192, 266, '#ba826a', 1);
  }
  paint(c: Ink): void {
    for (let i = 0; i < this.bumpers.length; i++) {
      const o = this.bumpers[i];
      disk(c, o.x + 1, o.y + 2, o.r + 2, '#30232c');
      disk(c, o.x, o.y, o.r + 1, '#b99256');
      disk(c, o.x, o.y - 1, o.r - 1, this.heat[i] > 0 ? '#f1ae7b' : '#ae515b');
      ring(c, o.x, o.y - 1, o.r - 3, '#df9091', 1);
      disk(c, o.x, o.y - 2, o.r - 5, '#d59576');
      ring(c, o.x, o.y - 2, o.r - 6.8, '#f1cca0', 0.9);
      disk(c, o.x - 2, o.y - 4, 1.4, '#fff2cf');
    }
    for (let j = 0; j < this.flippers.length; j++) {
      const f = this.flippers[j];
      const s = f.rail;
      line(c, s.ax, s.ay, s.bx, s.by, '#e2b482', 7);
      line(c, s.ax, s.ay - 0.6, s.bx, s.by - 0.6, '#ad4c55', 4);
      disk(c, f.x, 250, 4.8, '#c89e72');
      disk(c, f.x, 250, 2.1, '#654d48');
    }
    if (this.ball.speed > 160) {
      line(
        c,
        this.ball.x - this.ball.vx * 0.024,
        this.ball.y - this.ball.vy * 0.024,
        this.ball.x,
        this.ball.y,
        'rgba(251,223,174,0.33)',
        4
      );
    }
    sphere(c, this.ball.x, this.ball.y, this.ball.r, '#b5c2c7', '#35434d');
  }
}
