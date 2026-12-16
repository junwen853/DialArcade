import { Game, Cue } from './Game';
import { Disk, Rail, bank, limit } from './Physics';
import {
  Ink,
  Stamp,
  MaterialLayer,
  Surface,
  backdrop,
  plate,
  sphere,
  line,
  disk
} from '../graphics/Ink';

const X0: number = 65;
const X1: number = 295;
const TOP: number = 92;
const BAT_Y: number = 258;
const COLORS: string[] = ['#a9514d', '#d59c50', '#488e88', '#637fa1', '#ba7955'];
class Brick {
  x: number;
  y: number;
  row: number;
  live: boolean = true;
  constructor(x: number, y: number, row: number) {
    this.x = x;
    this.y = y;
    this.row = row;
  }
}
export class Breakout extends Game {
  level: number = 1;
  lives: number = 3;
  score: number = 0;
  ready: boolean = true;
  paddle: number = 180;
  ball: Disk = new Disk(180, 248, 4.4);
  bricks: Brick[] = [];
  private remaining: number = 0;
  private target: number = 180;
  private speedX: number = 0;
  private anchor: number = 0;
  private origin: number = 0;
  private dragged: boolean = false;
  private holding: boolean = false;
  private delay: number = 0;
  private walls: Rail[] = [
    new Rail(X0, TOP, X0, 278),
    new Rail(X1, 278, X1, TOP),
    new Rail(X1, TOP, X0, TOP)
  ];
  private bat: Rail = new Rail(0, BAT_Y, 1, BAT_Y, 3.1);
  private enamel: MaterialLayer = new MaterialLayer(Surface.Metal, 65, 92, 230, 183, 0.16);
  constructor() {
    super();
    this.layout();
  }
  private layout(): void {
    this.bricks = [];
    const rows = this.level === 1 ? 3 : this.level === 2 ? 4 : 5;
    for (let row = 0; row < rows; row++) {
      for (let col = 0; col < 7; col++) {
        if (this.level === 2 && (row + col) % 5 === 0) {
          continue;
        }
        if (this.level === 3 && Math.abs(3 - col) + row > 6) {
          continue;
        }
        this.bricks.push(new Brick(72 + col * 31.2, 106 + row * 14.5, row));
      }
    }
    this.remaining = this.bricks.length;
    this.serve();
  }
  private serve(): void {
    this.ready = true;
    this.ball.place(this.paddle, BAT_Y - 9);
  }
  status(): string {
    return '第 ' + this.level + ' 关    ' + this.score + ' 分    余球 ' + this.lives;
  }
  tip(): string {
    return this.delay > 0 ? '砖阵已清空' : this.ready ? '轻点发球，左右拖动接球' : '左右拖动托板';
  }
  awake(): boolean {
    return (
      this.result.length === 0 &&
      (!this.ready ||
        this.holding ||
        this.delay > 0 ||
        Math.abs(this.target - this.paddle) > 0.15 ||
        this.ripples.length > 0)
    );
  }
  down(x: number, y: number): void {
    this.anchor = x;
    this.origin = this.paddle;
    this.dragged = false;
    this.holding = true;
  }
  move(x: number, y: number): void {
    if (!this.holding) {
      return;
    }
    if (Math.abs(x - this.anchor) > 4) {
      this.dragged = true;
    }
    this.target = limit(this.origin + (x - this.anchor) * 1.23, X0 + 22, X1 - 22);
  }
  up(x: number, y: number): void {
    if (!this.holding) {
      return;
    }
    this.move(x, y);
    this.holding = false;
    if (!this.dragged && this.ready && this.delay === 0) {
      this.ready = false;
      this.ball.vx = this.paddle > 180 ? -63 : 63;
      this.ball.vy = -(166 + this.level * 9);
      this.signal(Cue.Flip, 0.66);
    }
  }
  cancel(): void {
    this.holding = false;
    this.target = this.paddle;
  }
  crown(degrees: number): void {
    this.target = limit(this.target + degrees * 0.88, X0 + 22, X1 - 22);
  }
  private hitBrick(b: Brick): boolean {
    const ball = this.ball;
    const dx = ball.x - limit(ball.x, b.x, b.x + 28),
      dy = ball.y - limit(ball.y, b.y, b.y + 11);
    const dd = dx * dx + dy * dy;
    if (dd >= ball.r * ball.r) {
      return false;
    }
    const d = Math.sqrt(dd);
    let nx = 0,
      ny = 0;
    if (d > 0.0001) {
      nx = dx / d;
      ny = dy / d;
    } else if (Math.abs(ball.vx) > Math.abs(ball.vy)) {
      nx = ball.vx > 0 ? -1 : 1;
    } else {
      ny = ball.vy > 0 ? -1 : 1;
    }
    const normal = ball.vx * nx + ball.vy * ny;
    if (normal >= 0) {
      return false;
    }
    ball.x += nx * (ball.r - d);
    ball.y += ny * (ball.r - d);
    ball.vx -= 2 * normal * nx;
    ball.vy -= 2 * normal * ny;
    b.live = false;
    this.remaining--;
    this.score += 10 * this.level;
    this.burst(b.x + 14, b.y + 5, COLORS[b.row], 0.65);
    this.signal(Cue.Hit, Math.min(1, -normal / 235));
    const speed = ball.speed;
    const next = Math.min(273, speed + 2.3);
    ball.vx *= next / speed;
    ball.vy *= next / speed;
    if (Math.abs(ball.vy) < 42) {
      ball.vy = ball.vy >= 0 ? 42 : -42;
    }
    return true;
  }
  private finish(won: boolean): void {
    this.result = won ? '三阵全破' : '本台结算';
    this.summary = '第 ' + this.level + ' 关  ·  ' + this.score + ' 分';
    this.record = this.score;
    this.eligible = this.score > 0;
    this.signal(won ? Cue.Win : Cue.Miss);
  }
  step(dt: number): void {
    if (this.result.length > 0) {
      return;
    }
    this.speedX = limit((this.target - this.paddle) * 25, -480, 480);
    this.paddle += this.speedX * dt;
    if (Math.abs(this.target - this.paddle) < 0.15) {
      this.paddle = this.target;
    }
    if (this.delay > 0) {
      this.delay = Math.max(0, this.delay - dt);
      if (this.delay === 0) {
        this.level++;
        this.layout();
      }
      return;
    }
    const ball = this.ball;
    if (this.ready) {
      ball.place(this.paddle, BAT_Y - 9);
      return;
    }
    ball.advance(dt);
    for (const w of this.walls) {
      const hit = bank(ball, w, 1);
      if (hit > 15) {
        this.signal(Cue.Tap, Math.min(1, hit / 270));
      }
    }
    this.bat.ax = this.paddle - 19;
    this.bat.bx = this.paddle + 19;
    if (ball.vy > 0 && ball.y <= BAT_Y + 1) {
      const speed = ball.speed;
      const hit = bank(ball, this.bat, 1, this.speedX, 0);
      if (hit > 0) {
        const angle = limit((ball.x - this.paddle) / 23 + this.speedX / 1800, -1, 1) * 1.1;
        ball.vx = speed * Math.sin(angle);
        ball.vy = -Math.abs(speed * Math.cos(angle));
        this.signal(Cue.Flip, Math.min(1, hit / 260));
      }
    }
    for (const brick of this.bricks) {
      if (brick.live && this.hitBrick(brick)) {
        break;
      }
    }
    if (this.remaining === 0) {
      if (this.level === 3) {
        this.finish(true);
      } else {
        this.delay = 0.76;
        this.serve();
        this.signal(Cue.Pocket);
      }
    } else if (ball.y > 278) {
      this.lives--;
      if (this.lives === 0) {
        this.finish(false);
      } else {
        this.serve();
        this.signal(Cue.Miss);
      }
    }
  }
  base(c: Ink, stamp: Stamp): void {
    backdrop(c, '#293944', '#11191f');
    plate(c, 59, 85, 242, 195, 13, '#413b36', '#b7a180');
    plate(c, 63, 89, 234, 187, 10, '#132935', '#66574b');
    stamp(c, this.enamel);
    for (let i = 0; i < 9; i++) {
      const x = 78 + i * 25;
      line(c, x, 268, x + 10, 268, '#526268', 0.8);
    }
    for (const x of [62, 298]) {
      disk(c, x, 179, 2.15, '#d5bf8e');
      line(c, x - 1, 179, x + 1, 179, '#5f5243', 0.6);
    }
  }
  paint(c: Ink, stamp: Stamp): void {
    for (const b of this.bricks) {
      if (!b.live) {
        continue;
      }
      plate(c, b.x, b.y + 1.5, 28, 11, 3, '#111b20');
      plate(c, b.x, b.y, 28, 10, 2.8, COLORS[b.row], '#c7bd9c');
      line(c, b.x + 3, b.y + 2, b.x + 24, b.y + 2, 'rgba(254,239,210,0.69)', 1.3);
      line(c, b.x + 3, b.y + 8, b.x + 25, b.y + 8, 'rgba(22,28,29,0.47)', 1.2);
    }
    plate(c, this.paddle - 22, BAT_Y - 3, 44, 8, 4, '#bb945f', '#f1d6a4');
    line(c, this.paddle - 17, BAT_Y - 1.2, this.paddle + 16, BAT_Y - 1.2, '#ffe5b5', 1.2);
    if (this.delay === 0) {
      sphere(c, this.ball.x, this.ball.y, this.ball.r, '#c3d5d7', '#394754');
    }
  }
}
