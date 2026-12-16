import { Game, Cue } from './Game';
import { Disk, Random, length, limit, collide } from './Physics';
import {
  Ink,
  Stamp,
  MaterialLayer,
  Surface,
  TAU,
  disk,
  ring,
  line,
  poly,
  backdrop
} from '../graphics/Ink';

class Rock extends Disk {
  angle: number;
  spin: number;
  points: number[] = [];
  cracked: boolean;
  constructor(x: number, y: number, r: number, random: Random) {
    super(x, y, r, (r * r) / 65);
    this.angle = random.next() * TAU;
    this.spin = (random.next() - 0.5) * 1.9;
    this.cracked = r > 14;
    for (let j = 0; j < 9; j++) {
      this.points.push(0.76 + 0.24 * random.next());
    }
  }
}
class Bolt extends Disk {
  remaining: number = 1;
  constructor(x: number, y: number, vx: number) {
    super(x, y, 2.1);
    this.vx = vx;
    this.vy = -330;
  }
}
export class Space extends Game {
  ship: Disk = new Disk(180, 245, 9, 1.4);
  rocks: Rock[] = [];
  bolts: Bolt[] = [];
  random: Random = new Random(93229);
  wave: number = 1;
  score: number = 0;
  hull: number = 3;
  held: boolean = false;
  started: boolean = false;
  tx: number = 180;
  ty: number = 245;
  private fx: number = 0;
  private fy: number = 0;
  private anchorX: number = 180;
  private anchorY: number = 245;
  private invincible: number = 1.2;
  private shotClock: number = 0;
  private waveWait: number = 0;
  private time: number = 0;
  constructor() {
    super();
    this.spawnWave();
  }
  private spawnWave(): void {
    const count = this.wave + 2;
    for (let i = 0; i < count; i++) {
      const r = 14.9 + this.random.next() * 4.8;
      const b = new Rock(64 + i * (232 / (count - 1)), 90 + (i % 2) * 26, r, this.random);
      b.vx = (this.random.next() - 0.5) * (24 + this.wave * 6);
      b.vy = 22 + this.wave * 3 + this.random.next() * 10;
      this.rocks.push(b);
    }
    this.waveWait = 0;
  }
  status(): string {
    return '航段 ' + this.wave + '/3    护盾 ' + this.hull + '    ' + this.score + ' 分';
  }
  tip(): string {
    return this.held ? '拖动闪避 · 持续开火' : '按住开火，拖动飞船';
  }
  awake(): boolean {
    return this.started && this.result.length === 0;
  }
  down(x: number, y: number): void {
    this.held = true;
    this.started = true;
    this.fx = x;
    this.fy = y;
    this.anchorX = this.ship.x;
    this.anchorY = this.ship.y;
    this.tx = this.ship.x;
    this.ty = this.ship.y;
  }
  move(x: number, y: number): void {
    if (!this.held) {
      return;
    }
    this.tx = limit(this.anchorX + (x - this.fx) * 1.27, 49, 311);
    this.ty = limit(this.anchorY + (y - this.fy) * 1.13, 105, 275);
  }
  up(x: number, y: number): void {
    this.cancel();
  }
  cancel(): void {
    this.held = false;
    this.tx = this.ship.x;
    this.ty = this.ship.y;
  }
  private destroy(rock: Rock): void {
    rock.live = false;
    this.score += rock.cracked ? 35 : 65;
    this.burst(rock.x, rock.y, '#ffcd8c', rock.cracked ? 1.3 : 0.8);
    this.signal(Cue.Hit);
    if (rock.cracked) {
      for (let side = -1; side <= 1; side += 2) {
        const shard = new Rock(rock.x + side * 7, rock.y, 8.8, this.random);
        shard.vx = rock.vx * 0.6 + side * (28 + this.random.next() * 12);
        shard.vy = rock.vy * 0.8 + 12;
        this.rocks.push(shard);
      }
    }
  }
  private finish(won: boolean): void {
    this.result = won ? '航线已打通' : '护盾耗尽';
    if (won) {
      this.score += this.hull * 100;
    }
    this.summary = '抵达第 ' + this.wave + ' 航段，得 ' + this.score + ' 分';
    this.eligible = this.score > 0;
    this.record = this.score;
    this.signal(won ? Cue.Win : Cue.Miss);
    this.held = false;
  }
  step(dt: number): void {
    if (!this.started || this.result.length > 0) {
      return;
    }
    this.time += dt;
    this.invincible = Math.max(0, this.invincible - dt);
    const s = this.ship;
    s.vx += ((this.tx - s.x) * 85 - s.vx * 14) * dt;
    s.vy += ((this.ty - s.y) * 85 - s.vy * 14) * dt;
    s.cap(360);
    s.advance(dt);
    s.y = limit(s.y, 96, 278);
    const extent = Math.min(136, Math.sqrt(Math.max(0, 151 * 151 - (s.y - 180) * (s.y - 180))));
    s.x = limit(s.x, 180 - extent, 180 + extent);
    this.shotClock = Math.max(0, this.shotClock - dt);
    if (this.held && this.shotClock <= 0) {
      this.bolts.push(new Bolt(s.x, s.y - 12, s.vx * 0.21));
      this.shotClock = 0.22;
      this.signal(Cue.Laser);
    }
    for (let i = 0; i < this.rocks.length; i++) {
      const b = this.rocks[i];
      if (!b.live) {
        continue;
      }
      b.advance(dt);
      b.angle += b.spin * dt;
      if (b.x < 45 + b.r) {
        b.x = 45 + b.r;
        b.vx = Math.abs(b.vx);
      }
      if (b.x > 315 - b.r) {
        b.x = 315 - b.r;
        b.vx = -Math.abs(b.vx);
      }
      if (b.y > 292 + b.r) {
        b.y = 80 - b.r;
        b.x = 65 + this.random.next() * 230;
        b.vy = Math.max(26, Math.abs(b.vy));
      }
      if (b.y < 60 - b.r) {
        b.y = 60 - b.r;
        b.vy = Math.abs(b.vy);
      }
      for (let j = 0; j < i; j++) {
        collide(b, this.rocks[j], 0.83);
      }
      if (this.invincible <= 0 && length(b.x - s.x, b.y - s.y) < b.r + s.r) {
        collide(s, b, 0.76);
        this.hull--;
        this.invincible = 1.8;
        this.burst(s.x, s.y, '#f4ac9d', 1.5);
        this.signal(Cue.Miss);
        if (this.hull <= 0) {
          this.finish(false);
          return;
        }
      }
    }
    for (let i = this.bolts.length - 1; i >= 0; i--) {
      const bolt = this.bolts[i];
      bolt.advance(dt);
      bolt.remaining -= dt;
      for (let j = 0; j < this.rocks.length; j++) {
        const r = this.rocks[j];
        if (!r.live) {
          continue;
        }
        if (length(r.x - bolt.x, r.y - bolt.y) < r.r + bolt.r) {
          this.destroy(r);
          bolt.live = false;
          break;
        }
      }
      if (!bolt.live || bolt.y < 61 || bolt.remaining <= 0) {
        this.bolts.splice(i, 1);
      }
    }
    for (let i = this.rocks.length - 1; i >= 0; i--) {
      if (!this.rocks[i].live) {
        this.rocks.splice(i, 1);
      }
    }
    if (this.rocks.length === 0) {
      this.waveWait += dt;
      if (this.waveWait >= 0.65) {
        if (this.wave === 3) {
          this.finish(true);
        } else {
          this.wave++;
          this.invincible = 1.1;
          this.spawnWave();
        }
      }
    }
  }
  base(c: Ink, stamp: Stamp): void {
    backdrop(c, '#23364e', '#0b1225');
    stamp(c, new MaterialLayer(Surface.Night, 0, 0, 360, 360, 0.78));
    const gen = new Random(16417);
    for (let i = 0; i < 49; i++) {
      const x = gen.next() * 360;
      const y = gen.next() * 360;
      const rad = 0.35 + gen.next() * 0.9;
      disk(c, x, y, rad, i % 4 === 0 ? '#f7dcc1' : '#879bac');
      if (i % 23 === 0) {
        line(c, x - 3, y, x + 3, y, '#c3d5d6', 0.7);
        line(c, x, y - 3, x, y + 3, '#c3d5d6', 0.7);
      }
    }
    c.save();
    c.translate(272, 139);
    c.rotate(-0.42);
    c.strokeStyle = '#4d6078';
    c.lineWidth = 0.7;
    c.beginPath();
    c.ellipse(0, 0, 30, 6, 0, 0, TAU);
    c.stroke();
    disk(c, 0, 0, 14, '#354761');
    c.beginPath();
    c.arc(0, 0, 13.5, 3.37, 5.4);
    c.strokeStyle = '#8993a2';
    c.stroke();
    c.restore();
  }
  private rock(c: Ink, b: Rock): void {
    c.save();
    c.translate(b.x, b.y);
    c.rotate(b.angle);
    c.beginPath();
    for (let i = 0; i < 9; i++) {
      const a = (i * TAU) / 9;
      const r = b.r * b.points[i];
      const x = Math.cos(a) * r;
      const y = Math.sin(a) * r;
      if (i === 0) {
        c.moveTo(x, y);
      } else {
        c.lineTo(x, y);
      }
    }
    c.closePath();
    const g = c.createLinearGradient(-b.r, -b.r, b.r, b.r);
    g.addColorStop(0, '#c3bdad');
    g.addColorStop(0.48, '#778696');
    g.addColorStop(1, '#303f53');
    c.fillStyle = g;
    c.fill();
    c.strokeStyle = '#8897a4';
    c.lineWidth = 0.85;
    c.stroke();
    poly(
      c,
      [-b.r * 0.7, 0, -b.r * 0.12, -b.r * 0.47, b.r * 0.34, -b.r * 0.19, -b.r * 0.17, 0.1 * b.r],
      'rgba(225,225,206,0.28)'
    );
    disk(c, b.r * 0.18, b.r * 0.22, b.r * 0.21, '#455464');
    c.restore();
  }
  paint(c: Ink): void {
    for (let i = 0; i < this.rocks.length; i++) {
      this.rock(c, this.rocks[i]);
    }
    for (let i = 0; i < this.bolts.length; i++) {
      const b = this.bolts[i];
      line(c, b.x, b.y + 7, b.x, b.y, '#d66b48', 3.4);
      line(c, b.x, b.y + 4, b.x, b.y, '#fff0ac', 1.7);
    }
    const s = this.ship;
    c.save();
    c.translate(s.x, s.y);
    c.rotate(limit(s.vx / 700, -0.3, 0.3));
    const flame = 9 + Math.sin(this.time * 38) * 3 + (this.held ? 4 : 0);
    poly(c, [-3.6, 9, 0, 9 + flame, 3.6, 9], '#ec7542');
    poly(c, [-2, 9, 0, 12 + flame * 0.4, 2, 9], '#fce4a0');
    poly(
      c,
      [0, -16, 4, -5, 13, 8, 12, 11, 4, 7, 3, 11, -3, 11, -4, 7, -12, 11, -13, 8, -4, -5],
      '#d9d5c5',
      '#465362',
      1
    );
    poly(c, [-11, 7, -5, 2, -5, 6, -11, 10], '#c44e39');
    poly(c, [11, 7, 5, 2, 5, 6, 11, 10], '#c44e39');
    poly(c, [0, -10, 2.8, -4, 2, 2, -2, 2, -2.8, -4], '#5fa2b0', '#243f51', 0.8);
    if (this.invincible > 0 && this.started) {
      ring(c, 0, 0, 18, 'rgba(144,213,227,0.61)', 1.1);
    }
    c.restore();
  }
}
