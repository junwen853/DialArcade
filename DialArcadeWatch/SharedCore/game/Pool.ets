import { Game, Cue } from './Game';
import { Disk, Rail, PullShot, collide, bank, length } from './Physics';
import {
  Ink,
  Stamp,
  MaterialLayer,
  Surface,
  GOLD,
  backdrop,
  disk,
  ring,
  line,
  plate,
  poly,
  sphere,
  label,
  texture,
  powerBar
} from '../graphics/Ink';

const PAINT: string[] = ['#f5e9cc', '#e6a333', '#4083af', '#c34846', '#8861a1', '#e17a38', '#43836b'];
const SHADE: string[] = ['#8d927c', '#8d531c', '#173957', '#6e2927', '#46334e', '#884621', '#224b40'];
const HOLES: number[] = [41, 111, 180, 109, 319, 111, 41, 249, 180, 251, 319, 249];
const BALL_R: number = 6.8;

export class Pool extends Game {
  balls: Disk[] = [];
  rails: Rail[] = [
    new Rail(54, 112, 167, 112, 1),
    new Rail(193, 112, 306, 112, 1),
    new Rail(54, 248, 167, 248, 1),
    new Rail(193, 248, 306, 248, 1),
    new Rail(42, 126, 42, 234, 1),
    new Rail(318, 126, 318, 234, 1)
  ];
  aim: PullShot = new PullShot();
  shots: number = 0;
  sunk: number = 0;
  moving: boolean = false;
  scratch: boolean = false;
  constructor() {
    super();
    this.balls.push(new Disk(109, 180, BALL_R));
    for (let col = 0; col < 3; col++) {
      for (let row = 0; row <= col; row++) {
        this.balls.push(new Disk(221 + col * 11.94, 180 + (row - col / 2) * 13.8, BALL_R));
      }
    }
  }
  status(): string {
    return '进袋 ' + this.sunk + '/6    ' + this.shots + ' 杆';
  }
  tip(): string {
    if (this.scratch) {
      return '白球落袋，加罚一杆';
    }
    if (this.moving) {
      return '球停稳后继续';
    }
    if (this.aim.active) {
      return '松手出杆';
    }
    return '反拉出杆 · 表冠微调';
  }
  awake(): boolean {
    return this.moving || this.ripples.length > 0;
  }
  down(x: number, y: number): void {
    if (!this.moving) {
      this.aim.begin(x, y, y >= 278);
    }
  }
  move(x: number, y: number): void {
    this.aim.move(x, y);
  }
  up(x: number, y: number): void {
    if (!this.moving && this.aim.release(x, y, this.balls[0], 372)) {
      this.shots++;
      this.moving = true;
      this.scratch = false;
      this.signal(Cue.Tap, Math.min(1, this.balls[0].speed / 372));
    }
  }
  cancel(): void {
    this.aim.cancel();
  }
  crown(deg: number): void {
    if (!this.moving) {
      this.aim.crown(deg);
    }
  }
  private pocket(b: Disk, i: number, px: number, py: number): void {
    b.live = false;
    b.vx = 0;
    b.vy = 0;
    this.burst(px, py, i === 0 ? '#f07868' : '#f5d694', 0.75);
    if (i === 0) {
      this.scratch = true;
      this.shots++;
      this.signal(Cue.Miss);
    } else {
      this.sunk++;
      this.signal(Cue.Pocket);
    }
  }
  private spotWhite(): void {
    for (let i = 0; i < 120; i++) {
      const x = 109 + (i % 11) * 16;
      const y = 180 + (i === 0 ? 0 : ((Math.floor(i / 11) % 7) - 3) * 17);
      let free = true;
      for (let j = 1; j < this.balls.length; j++) {
        const b = this.balls[j];
        if (b.live && length(b.x - x, b.y - y) < 2 * BALL_R + 1) {
          free = false;
          break;
        }
      }
      if (free) {
        this.balls[0].place(x, y);
        return;
      }
    }
  }
  step(dt: number): void {
    if (!this.moving || this.result.length > 0) {
      return;
    }
    for (let i = 0; i < this.balls.length; i++) {
      const b = this.balls[i];
      if (!b.live) {
        continue;
      }
      b.advance(dt);
      let nearest = 0;
      let distance = 1000;
      for (let p = 0; p < HOLES.length; p += 2) {
        const d = length(b.x - HOLES[p], b.y - HOLES[p + 1]);
        if (d < distance) {
          distance = d;
          nearest = p;
        }
      }
      if (distance < 10.4 || b.x < 34 || b.x > 326 || b.y < 102 || b.y > 258) {
        this.pocket(b, i, HOLES[nearest], HOLES[nearest + 1]);
        continue;
      }
      for (let j = 0; j < this.rails.length; j++) {
        const impact = bank(b, this.rails[j], 0.82);
        if (impact > 48) {
          this.signal(Cue.Tap, Math.min(1, impact / 285));
        }
      }
      b.resist(37, 0.22, dt);
    }
    let active = false;
    for (let i = 0; i < this.balls.length; i++) {
      const a = this.balls[i];
      if (!a.live) {
        continue;
      }
      for (let j = i + 1; j < this.balls.length; j++) {
        const impact = collide(a, this.balls[j], 0.96);
        if (impact > 45) {
          this.signal(Cue.Hit, Math.min(1, impact / 285));
        }
      }
      if (a.speed > 0) {
        active = true;
      }
    }
    if (!active) {
      this.moving = false;
      if (this.sunk === 6) {
        this.record = this.shots;
        this.eligible = true;
        this.result = '漂亮的清台';
        this.summary = '6 球入袋，共 ' + this.shots + ' 杆';
        this.signal(Cue.Win);
      } else if (this.scratch) {
        this.spotWhite();
        this.scratch = false;
      }
    }
  }
  base(c: Ink, stamp: Stamp): void {
    backdrop(c, '#203d36', '#071614');
    plate(c, 29, 99, 302, 162, 14, '#111913', '#5e5943');
    plate(c, 31, 100, 298, 158, 12, '#6f4e38', '#b19568');
    stamp(
      c,
      new MaterialLayer(
        Surface.Walnut,
        32,
        101,
        296,
        156,
        0.72,
        [36, 102, 324, 102, 328, 107, 328, 251, 323, 256, 37, 256, 32, 251, 32, 107]
      )
    );
    plate(c, 34, 103, 292, 151, 9, '#58432f', '#947853');
    plate(c, 38, 107, 284, 146, 7, '#24746b', '#aba079');
    const cloth = c.createLinearGradient(44, 115, 313, 250);
    cloth.addColorStop(0, '#387f73');
    cloth.addColorStop(0.55, '#256f65');
    cloth.addColorStop(1, '#19584f');
    c.fillStyle = cloth;
    c.fillRect(42, 112, 276, 136);
    stamp(c, new MaterialLayer(Surface.Felt, 42, 112, 276, 136, 0.58));
    texture(c, 42, 112, 276, 136, 190, 'rgba(238,248,198,0.12)');
    for (let i = 0; i < 6; i++) {
      const s = this.rails[i];
      line(c, s.ax, s.ay, s.bx, s.by, '#123f35', 5.4);
      line(c, s.ax, s.ay - 0.7, s.bx, s.by - 0.7, '#4d9280', 1.8);
    }
    for (let p = 0; p < HOLES.length; p += 2) {
      const x = HOLES[p];
      const y = HOLES[p + 1];
      disk(c, x, y, 10.3, '#a98b56');
      disk(c, x, y, 8.7, '#272923');
      disk(c, x, y + 0.8, 7.2, '#101813');
    }
    for (let i = 1; i < 8; i++) {
      if (i === 4) {
        continue;
      }
      const x = 42 + i * 34.5;
      poly(c, [x - 2.5, 104.5, x, 103.1, x + 2.5, 104.5, x, 105.9], '#e3cf9f');
      poly(c, [x - 2.5, 255, x, 253.6, x + 2.5, 255, x, 256.4], '#e3cf9f');
    }
    for (let k = 0; k < 2; k++) {
      const x = 35 + k * 290;
      for (let j = 1; j <= 3; j++) {
        disk(c, x, 112 + j * 34, 1.2, '#d6bf91');
      }
    }
    ring(c, 109, 180, 1.3, '#abc6a3', 0.7);
    disk(c, 221, 180, 1.1, '#a4bba1');
  }
  private guide(c: Ink): void {
    const b = this.balls[0];
    const a = this.aim.angle;
    const nx = Math.cos(a);
    const ny = Math.sin(a);
    let t = 310;
    let hit = -1;
    if (nx > 0.001) {
      t = Math.min(t, (318 - BALL_R - b.x) / nx);
    } else if (nx < -0.001) {
      t = Math.min(t, (42 + BALL_R - b.x) / nx);
    }
    if (ny > 0.001) {
      t = Math.min(t, (248 - BALL_R - b.y) / ny);
    } else if (ny < -0.001) {
      t = Math.min(t, (112 + BALL_R - b.y) / ny);
    }
    for (let i = 1; i < this.balls.length; i++) {
      const o = this.balls[i];
      if (!o.live) {
        continue;
      }
      const dx = o.x - b.x;
      const dy = o.y - b.y;
      const along = dx * nx + dy * ny;
      const cross = dx * ny - dy * nx;
      const d = 4 * BALL_R * BALL_R - cross * cross;
      if (d < 0 || along <= 0) {
        continue;
      }
      const impact = along - Math.sqrt(d);
      if (impact > 0 && impact < t) {
        t = impact;
        hit = i;
      }
    }
    t = Math.max(0, t);
    const ex = b.x + t * nx;
    const ey = b.y + t * ny;
    c.save();
    c.setLineDash([3, 4]);
    line(c, b.x + nx * 8, b.y + ny * 8, ex, ey, 'rgba(248,242,204,0.7)', 1);
    c.restore();
    ring(c, ex, ey, BALL_R, 'rgba(255,239,192,0.64)', 0.85);
    if (hit > 0) {
      const o = this.balls[hit];
      const d = Math.max(0.1, length(o.x - ex, o.y - ey));
      line(c, o.x, o.y, o.x + ((o.x - ex) / d) * 26, o.y + ((o.y - ey) / d) * 26, '#f6d79c', 1.3);
    }
    const gap = 9 + this.aim.power * 15;
    c.save();
    c.translate(b.x, b.y);
    c.rotate(a);
    poly(c, [-gap, -1.15, -gap - 56, -2.5, -gap - 56, 2.5, -gap, 1.15], '#c49a62', '#6a513c', 0.6);
    line(c, -gap - 3, -0.55, -gap - 50, -1.15, '#f1d2a1', 1.1);
    line(c, -gap, 0, -gap - 2.5, 0, '#92c9c9', 2.6);
    c.restore();
  }
  paint(c: Ink): void {
    if (this.balls[0].live && !this.moving) {
      this.guide(c);
    }
    for (let i = 0; i < this.balls.length; i++) {
      const b = this.balls[i];
      if (!b.live) {
        continue;
      }
      sphere(c, b.x, b.y, BALL_R, PAINT[i], SHADE[i]);
      if (i > 0) {
        const ox = Math.sin(b.roll) * 1.65;
        const oy = Math.cos(b.roll) * 0.78;
        disk(c, b.x + ox, b.y + oy, 3.15, '#f4e5c5');
        label(c, String(i), b.x + ox, b.y + oy + 0.3, 5.7, '#2b352c', true);
      }
    }
    powerBar(c, this.aim.power, this.aim.active, GOLD);
  }
}
