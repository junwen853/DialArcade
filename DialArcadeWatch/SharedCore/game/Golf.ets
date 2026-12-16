import { Game, Cue } from './Game';
import { Disk, Rail, PullShot, length, bank } from './Physics';
import {
  Ink,
  Stamp,
  MaterialLayer,
  Surface,
  TAU,
  GOLD,
  disk,
  line,
  plate,
  poly,
  sphere,
  texture,
  powerBar,
  backdrop
} from '../graphics/Ink';

class Hole {
  name: string;
  startX: number;
  startY: number;
  cupX: number;
  cupY: number;
  walls: Rail[];
  sandX: number;
  sandY: number;
  grade: number;
  constructor(
    name: string,
    sx: number,
    sy: number,
    cx: number,
    cy: number,
    walls: Rail[],
    sandX: number,
    sandY: number,
    grade: number
  ) {
    this.name = name;
    this.startX = sx;
    this.startY = sy;
    this.cupX = cx;
    this.cupY = cy;
    this.walls = walls;
    this.sandX = sandX;
    this.sandY = sandY;
    this.grade = grade;
  }
}
const HOLES: Hole[] = [
  new Hole('短推', 95, 207, 253, 151, [new Rail(172, 186, 184, 226, 3)], 222, 217, 0),
  new Hole('折角', 95, 145, 257, 215, [new Rail(174, 119, 174, 183, 3)], 211, 145, 0),
  new Hole(
    '侧坡',
    90,
    213,
    259,
    149,
    [new Rail(151, 172, 191, 172, 3), new Rail(218, 199, 218, 236, 3)],
    132,
    144,
    15
  ),
  new Hole(
    '回廊',
    91,
    211,
    262,
    159,
    [new Rail(144, 184, 144, 236, 3), new Rail(208, 119, 208, 183, 3)],
    178,
    216,
    -15
  )
];

export class Golf extends Game {
  index: number = 0;
  strokes: number = 0;
  holeStrokes: number = 0;
  ball: Disk = new Disk(95, 207, 5.3);
  aim: PullShot = new PullShot();
  moving: boolean = false;
  sunkTime: number = 0;
  sides: Rail[] = [
    new Rail(67, 119, 293, 119, 2),
    new Rail(293, 119, 293, 236, 2),
    new Rail(293, 236, 67, 236, 2),
    new Rail(67, 236, 67, 119, 2)
  ];
  constructor() {
    super();
    this.setHole();
  }
  private setHole(): void {
    const h = HOLES[this.index];
    this.ball.place(h.startX, h.startY);
    this.aim.angle = Math.atan2(h.cupY - h.startY, h.cupX - h.startX);
    this.holeStrokes = 0;
    this.sunkTime = 0;
    this.moving = false;
    this.revision++;
  }
  status(): string {
    return '第 ' + (this.index + 1) + '/4 洞    ' + this.strokes + ' 杆';
  }
  tip(): string {
    if (this.sunkTime > 0) {
      return '进洞！本洞 ' + this.holeStrokes + ' 杆';
    }
    if (this.aim.active) {
      return '松手推杆';
    }
    if (this.moving) {
      return this.sand() ? '沙坑减速' : '球在滚动';
    }
    return HOLES[this.index].name + ' · 反拉推杆';
  }
  awake(): boolean {
    return this.moving || this.sunkTime > 0 || this.ripples.length > 0;
  }
  down(x: number, y: number): void {
    if (!this.moving && this.sunkTime === 0) {
      this.aim.begin(x, y, y >= 278);
    }
  }
  move(x: number, y: number): void {
    this.aim.move(x, y);
  }
  up(x: number, y: number): void {
    if (this.aim.release(x, y, this.ball, 250)) {
      this.strokes++;
      this.holeStrokes++;
      this.moving = true;
      this.signal(Cue.Tap, Math.min(1, this.ball.speed / 300));
    }
  }
  cancel(): void {
    this.aim.cancel();
  }
  crown(deg: number): void {
    if (!this.moving && this.sunkTime === 0) {
      this.aim.crown(deg);
    }
  }
  private sand(): boolean {
    const h = HOLES[this.index];
    const dx = (this.ball.x - h.sandX) / 19;
    const dy = (this.ball.y - h.sandY) / 10;
    return dx * dx + dy * dy < 1;
  }
  step(dt: number): void {
    if (this.result.length > 0) {
      return;
    }
    if (this.sunkTime > 0) {
      this.sunkTime -= dt;
      if (this.sunkTime <= 0) {
        if (this.index === 3) {
          this.record = this.strokes;
          this.eligible = true;
          this.result = '四洞完赛';
          this.summary = '全程 ' + this.strokes + ' 杆';
          this.signal(Cue.Win);
        } else {
          this.index++;
          this.setHole();
        }
      }
      return;
    }
    if (!this.moving) {
      return;
    }
    const h = HOLES[this.index];
    const b = this.ball;
    if (b.x > 157 && b.x < 204 && b.speed > 2) {
      b.vy += h.grade * dt;
    }
    b.advance(dt);
    b.resist(this.sand() ? 97 : 32, this.sand() ? 1.22 : 0.18, dt);
    for (let i = 0; i < this.sides.length; i++) {
      const impact = bank(b, this.sides[i], 0.76);
      if (impact > 32) {
        this.signal(Cue.Tap, Math.min(1, impact / 285));
      }
    }
    for (let i = 0; i < h.walls.length; i++) {
      const impact = bank(b, h.walls[i], 0.72);
      if (impact > 32) {
        this.signal(Cue.Tap, Math.min(1, impact / 285));
      }
    }
    const dist = length(b.x - h.cupX, b.y - h.cupY);
    if (dist < 8.5 && b.speed < 72) {
      b.place(h.cupX, h.cupY);
      this.burst(b.x, b.y, '#ffdd98', 0.83);
      this.sunkTime = 0.8;
      this.moving = false;
      this.signal(Cue.Pocket);
      return;
    }
    if (b.speed === 0) {
      this.moving = false;
    }
  }
  base(c: Ink, stamp: Stamp): void {
    backdrop(c, '#394d34', '#101e1b');
    const h = HOLES[this.index];
    plate(c, 58, 109, 244, 137, 13, '#4e4931', '#b39867');
    plate(c, 63, 114, 234, 127, 9, '#7c9256', '#c7be86');
    c.save();
    c.beginPath();
    c.rect(67, 119, 226, 117);
    c.clip();
    for (let i = 0; i < 10; i++) {
      poly(c, [24 + i * 35, 115, 46 + i * 35, 115, 128 + i * 35, 238, 107 + i * 35, 238], '#789054');
    }
    stamp(c, new MaterialLayer(Surface.Turf, 67, 119, 226, 117, 0.64));
    texture(c, 67, 119, 226, 117, 230, 'rgba(248,240,183,0.19)');
    if (h.grade !== 0) {
      const dir = h.grade > 0 ? 1 : -1;
      for (let i = 0; i < 3; i++) {
        for (let j = 0; j < 3; j++) {
          const x = 163 + i * 15;
          const y = 142 + j * 33;
          line(c, x - 2.5, y - dir * 2, x, y + dir * 1.8, '#a7b879', 1);
          line(c, x, y + dir * 1.8, x + 2.5, y - dir * 2, '#a7b879', 1);
        }
      }
    }
    c.restore();
    c.beginPath();
    c.ellipse(h.sandX, h.sandY, 19, 10, 0, 0, TAU);
    c.fillStyle = '#c8b77e';
    c.fill();
    c.strokeStyle = '#8b8954';
    c.lineWidth = 1.2;
    c.stroke();
    for (let i = 0; i < 4; i++) {
      const y = h.sandY - 4 + i * 2.7;
      line(c, h.sandX - 10, y, h.sandX + 10, y - 1, '#b6a06b', 0.75);
    }
    for (let i = 0; i < h.walls.length; i++) {
      const s = h.walls[i];
      line(c, s.ax + 0.8, s.ay + 2, s.bx + 0.8, s.by + 2, '#526b40', 7.5);
      line(c, s.ax, s.ay, s.bx, s.by, '#b0aa7d', 6);
      line(c, s.ax, s.ay - 1.3, s.bx, s.by - 1.3, '#e7db9e', 1.6);
    }
    disk(c, h.cupX, h.cupY, 8.2, '#c4ca8a');
    disk(c, h.cupX, h.cupY, 6.9, '#334132');
    disk(c, h.cupX, h.cupY + 0.8, 5.3, '#222d25');
    line(c, h.cupX + 3, h.cupY - 1, h.cupX + 3, h.cupY - 24, '#ede3c3', 1.4);
    poly(
      c,
      [h.cupX + 3, h.cupY - 24, h.cupX + 17, h.cupY - 21, h.cupX + 3, h.cupY - 15],
      '#cf6957',
      '#9b5546',
      0.6
    );
  }
  paint(c: Ink): void {
    const b = this.ball;
    const a = this.aim.angle;
    if (this.sunkTime <= 0) {
      if (!this.moving) {
        const d = 37 + this.aim.power * 26;
        const nx = Math.cos(a);
        const ny = Math.sin(a);
        c.save();
        c.setLineDash([2, 3]);
        line(c, b.x + nx * 7, b.y + ny * 7, b.x + nx * d, b.y + ny * d, '#fcf0c1', 1.25);
        c.restore();
        c.save();
        c.translate(b.x, b.y);
        c.rotate(a);
        const pull = this.aim.power * 11;
        line(c, -8 - pull, -6, -8 - pull, 4, '#434e49', 3.4);
        line(c, -8 - pull, 3, -28 - pull, 13, '#d9cfac', 1.7);
        c.restore();
      }
      sphere(c, b.x, b.y, b.r, '#f3ead6', '#9caa8c');
      disk(c, b.x + 1, b.y - 1, 0.6, '#a7b69d');
      disk(c, b.x - 1, b.y + 1.3, 0.5, '#a7b69d');
    }
    powerBar(c, this.aim.power, this.aim.active, GOLD);
  }
}
