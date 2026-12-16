import { Game, Cue } from './Game';
import { Disk, Rail, limit, length, collide, bank } from './Physics';
import {
  Ink,
  Stamp,
  MaterialLayer,
  Surface,
  TAU,
  disk,
  ring,
  line,
  plate,
  backdrop,
  sphere
} from '../graphics/Ink';

const GOAL_L: number = 155;
const GOAL_R: number = 205;
export class Hockey extends Game {
  puck: Disk = new Disk(180, 200, 6.4, 0.8);
  player: Disk = new Disk(180, 239, 12, 0);
  ai: Disk = new Disk(180, 124, 12, 0);
  leftScore: number = 0;
  rightScore: number = 0;
  started: boolean = false;
  held: boolean = false;
  tx: number = 180;
  ty: number = 239;
  private fx: number = 0;
  private fy: number = 0;
  private px: number = 180;
  private py: number = 239;
  private delay: number = 0;
  private clock: number = 0;
  private lastPlayer: boolean = false;
  rails: Rail[] = [
    new Rail(94, 98, 94, 260, 2),
    new Rail(266, 98, 266, 260, 2),
    new Rail(94, 98, GOAL_L, 98, 2),
    new Rail(GOAL_R, 98, 266, 98, 2),
    new Rail(94, 260, GOAL_L, 260, 2),
    new Rail(GOAL_R, 260, 266, 260, 2)
  ];
  status(): string {
    return '你  ' + this.leftScore + '   ∶   ' + this.rightScore + '  对手';
  }
  tip(): string {
    if (!this.started) {
      return '按住拖动，先得 5 分';
    }
    if (this.delay > 0) {
      return this.lastPlayer ? '得分！准备开球' : '对手得分 · 准备开球';
    }
    return '拖动球槌，攻入上方球门';
  }
  awake(): boolean {
    return this.started && this.result.length === 0;
  }
  down(x: number, y: number): void {
    this.started = true;
    this.held = true;
    this.fx = x;
    this.fy = y;
    this.px = this.player.x;
    this.py = this.player.y;
    this.tx = this.px;
    this.ty = this.py;
  }
  move(x: number, y: number): void {
    if (!this.held) {
      return;
    }
    this.tx = limit(this.px + (x - this.fx) * 1.45, 109, 251);
    this.ty = limit(this.py + (y - this.fy) * 1.25, 180, 246);
  }
  up(x: number, y: number): void {
    this.cancel();
  }
  cancel(): void {
    this.held = false;
    this.tx = this.player.x;
    this.ty = this.player.y;
  }
  private glide(b: Disk, x: number, y: number, speed: number, gain: number, dt: number): void {
    b.vx = (x - b.x) * gain;
    b.vy = (y - b.y) * gain;
    b.cap(speed);
    b.advance(dt);
  }
  private goal(player: boolean): void {
    this.lastPlayer = player;
    if (player) {
      this.leftScore++;
    } else {
      this.rightScore++;
    }
    this.signal(player ? Cue.Pocket : Cue.Miss);
    if (this.leftScore === 5 || this.rightScore === 5) {
      this.result = player ? '拿下本场' : '比赛结束';
      this.summary = '你 ' + this.leftScore + ' 比 ' + this.rightScore + ' 对手';
      this.record = this.leftScore - this.rightScore;
      this.eligible = player;
      this.signal(player ? Cue.Win : Cue.Miss);
      return;
    }
    this.held = false;
    this.player.place(180, 239);
    this.ai.place(180, 122);
    this.tx = 180;
    this.ty = 239;
    this.puck.place(180, player ? 147 : 207);
    this.delay = 0.86;
  }
  step(dt: number): void {
    if (!this.started || this.result.length > 0) {
      return;
    }
    if (this.delay > 0) {
      this.delay -= dt;
      return;
    }
    this.clock += dt;
    const b = this.puck;
    this.glide(this.player, this.tx, this.ty, 445, 24, dt);
    let ax = limit(180 + (b.x - 180) * 0.68, 112, 248);
    let ay = 122;
    if (b.y < 184) {
      ax = b.x + Math.sin(this.clock * 1.7) * 5;
      ay = b.y - 1;
    }
    this.glide(this.ai, limit(ax, 109, 251), limit(ay, 112, 177), 128, 5.1, dt);
    b.advance(dt);
    b.resist(6, 0.26, dt);
    const playerHit = collide(b, this.player, 0.89);
    const opponentHit = collide(b, this.ai, 0.88);
    const impact = Math.max(playerHit, opponentHit);
    if (impact > 30) {
      this.signal(Cue.Hit, Math.min(1, impact / 285));
    }
    b.cap(420);
    for (let i = 0; i < this.rails.length; i++) {
      const impact = bank(b, this.rails[i], 0.91);
      if (impact > 42) {
        this.signal(Cue.Tap, Math.min(1, impact / 285));
      }
    }
    if (b.y <= 91 || b.y >= 267) {
      this.goal(b.y <= 91);
      return;
    }
    // A puck stranded away from both strikers receives a slow, visible return to play.
    if (!this.held && b.speed < 3 && b.y > 185 && b.y < 196) {
      b.vy = 7;
    }
  }
  base(c: Ink, stamp: Stamp): void {
    backdrop(c, '#344951', '#101c23');
    plate(c, 84, 89, 192, 181, 18, '#3b5059', '#9db8bf');
    plate(c, 88, 93, 184, 173, 14, '#91aab2', '#e5e9de');
    plate(c, 94, 98, 172, 162, 9, '#c7dce0', '#7d9ca9');
    stamp(c, new MaterialLayer(Surface.Metal, 96, 100, 168, 158, 0.62));
    c.fillStyle = '#9cb7c3';
    for (let y = 104; y < 256; y += 6) {
      for (let x = 101; x < 261; x += 6) {
        c.fillRect(x + (y % 12 === 2 ? 1.5 : 0), y, 1, 1);
      }
    }
    line(c, 96, 179, 264, 179, '#b76b67', 1.7);
    ring(c, 180, 179, 23, '#b76b67', 1.3);
    disk(c, 180, 179, 2.3, '#b76b67');
    c.beginPath();
    c.arc(180, 98, 30, 0, Math.PI);
    c.strokeStyle = '#7594a4';
    c.lineWidth = 1.15;
    c.stroke();
    c.beginPath();
    c.arc(180, 260, 30, Math.PI, TAU);
    c.stroke();
    for (let i = 0; i < this.rails.length; i++) {
      const s = this.rails[i];
      line(c, s.ax, s.ay, s.bx, s.by, '#547b8a', 3);
    }
    plate(c, GOAL_L, 92, GOAL_R - GOAL_L, 7, 3, '#34556c', '#d7e1df');
    plate(c, GOAL_L, 259, GOAL_R - GOAL_L, 7, 3, '#984d49', '#dfc5ab');
    for (let j = 0; j < 2; j++) {
      for (let k = 0; k < 2; k++) {
        disk(c, 91 + j * 178, 97 + k * 163, 1.5, '#d0dbd7');
      }
    }
  }
  private mallet(c: Ink, b: Disk, main: string, dark: string): void {
    disk(c, b.x + 1.3, b.y + 2, b.r + 1, 'rgba(21,40,43,0.37)');
    disk(c, b.x, b.y, b.r, dark);
    disk(c, b.x, b.y - 1, b.r - 1.1, main);
    ring(c, b.x, b.y - 1, b.r - 3.2, 'rgba(255,248,228,0.45)', 0.7);
    sphere(c, b.x - 0.3, b.y - 2.6, 5.6, main, dark);
  }
  paint(c: Ink): void {
    this.mallet(c, this.ai, '#477c9a', '#223c55');
    this.mallet(c, this.player, '#ca6153', '#77392f');
    const b = this.puck;
    if (b.speed > 85) {
      line(c, b.x - b.vx * 0.032, b.y - b.vy * 0.032, b.x, b.y, 'rgba(63,90,101,0.28)', b.r * 1.2);
    }
    disk(c, b.x + 1, b.y + 1.5, b.r, 'rgba(45,68,73,0.42)');
    disk(c, b.x, b.y, b.r, '#263135');
    ring(c, b.x, b.y - 0.5, b.r - 1.4, '#677270', 1);
  }
}
