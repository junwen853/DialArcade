// Native adaptation of Gabriele Cirulli's 2048 (2014), distributed under MIT.
// The full upstream notice ships in resources/rawfile/licenses/2048-MIT.txt.
import { Game, Cue } from './Game';
import { Disk, limit } from './Physics';
import { Ink, Stamp, MaterialLayer, Surface, backdrop, label, line, plate } from '../graphics/Ink';

const SIDE: number = 4;
const STRIDE: number = 46;
const CERAMIC: string[] = [
  '#e9d8b6',
  '#ecd19d',
  '#dfaa73',
  '#c88158',
  '#b85f48',
  '#a34237',
  '#b28a36',
  '#896b32',
  '#77602a',
  '#547263',
  '#346459'
];

class Stone {
  value: number;
  cell: number;
  body: Disk;
  scale: number = 1;
  scaleVelocity: number = 0;
  targetX(): number {
    return 111 + (this.cell % SIDE) * STRIDE;
  }
  targetY(): number {
    return 114 + Math.floor(this.cell / SIDE) * STRIDE;
  }
  constructor(value: number, cell: number) {
    this.value = value;
    this.cell = cell;
    this.body = new Disk(this.targetX(), this.targetY(), 20);
  }
  step(dt: number): void {
    const b = this.body;
    b.vx += ((this.targetX() - b.x) * 780 - 48 * b.vx) * dt;
    b.vy += ((this.targetY() - b.y) * 780 - 48 * b.vy) * dt;
    b.advance(dt);
    this.scaleVelocity += ((1 - this.scale) * 470 - 23 * this.scaleVelocity) * dt;
    this.scale += this.scaleVelocity * dt;
  }
  settle(): void {
    this.body.place(this.targetX(), this.targetY());
    this.scale = 1;
    this.scaleVelocity = 0;
  }
}

export enum TileDirection {
  Up,
  Right,
  Down,
  Left
}

export class Tiles extends Game {
  stones: Stone[] = [];
  score: number = 0;
  turns: number = 0;
  peak: number = 2;
  private ghosts: Stone[] = [];
  private changed: Stone[] = [];
  private elapsed: number = 0;
  private animating: boolean = false;
  private impacted: boolean = false;
  private won: boolean = false;
  private blocked: boolean = false;
  private pending: number = -1;
  private pressed: boolean = false;
  private startX: number = 0;
  private startY: number = 0;
  constructor() {
    super();
    this.spawn(false);
    this.spawn(false);
  }
  status(): string {
    return this.score + ' 分    最大 ' + this.peak;
  }
  tip(): string {
    return '上下左右滑动合并';
  }
  awake(): boolean {
    return this.animating;
  }
  private spawn(animated: boolean): void {
    const empty: number[] = [];
    const occupied: boolean[] = new Array<boolean>(16).fill(false);
    for (const stone of this.stones) {
      occupied[stone.cell] = true;
    }
    for (let cell = 0; cell < occupied.length; cell++) {
      if (!occupied[cell]) {
        empty.push(cell);
      }
    }
    if (empty.length === 0) {
      return;
    }
    const value = Math.random() < 0.9 ? 2 : 4;
    const stone = new Stone(value, empty[Math.floor(Math.random() * empty.length)]);
    if (animated) {
      stone.scale = 0.3;
    }
    this.stones.push(stone);
    this.peak = Math.max(this.peak, value);
  }
  private noMoves(): boolean {
    if (this.stones.length < SIDE * SIDE) {
      return false;
    }
    const values: number[] = new Array<number>(16).fill(0);
    for (const stone of this.stones) {
      values[stone.cell] = stone.value;
    }
    for (let i = 0; i < values.length; i++) {
      if (i % SIDE < SIDE - 1 && values[i] === values[i + 1]) {
        return false;
      }
      if (i < 12 && values[i] === values[i + SIDE]) {
        return false;
      }
    }
    return true;
  }
  private cellAt(track: number, distance: number, dir: TileDirection): number {
    switch (dir) {
      case TileDirection.Up:
        return distance * SIDE + track;
      case TileDirection.Right:
        return track * SIDE + SIDE - 1 - distance;
      case TileDirection.Down:
        return (SIDE - 1 - distance) * SIDE + track;
      default:
        return track * SIDE + distance;
    }
  }
  slide(dir: TileDirection): void {
    if (this.result.length > 0 || this.won || this.blocked) {
      return;
    }
    if (this.animating) {
      this.pending = dir;
      return;
    }
    const source: (Stone | undefined)[] = new Array<Stone | undefined>(16);
    for (const stone of this.stones) {
      source[stone.cell] = stone;
    }
    const kept: Stone[] = [];
    let moved = false;
    for (let track = 0; track < SIDE; track++) {
      let previous: Stone | undefined = undefined;
      let next = 0;
      for (let i = 0; i < SIDE; i++) {
        const cell = this.cellAt(track, i, dir);
        const stone = source[cell];
        if (stone === undefined) {
          continue;
        }
        if (previous !== undefined && previous.value === stone.value) {
          stone.cell = previous.cell;
          this.ghosts.push(stone);
          this.changed.push(previous);
          previous.value *= 2;
          this.score += previous.value;
          this.peak = Math.max(this.peak, previous.value);
          previous = undefined;
          moved = true;
        } else {
          stone.cell = this.cellAt(track, next++, dir);
          moved = moved || stone.cell !== cell;
          kept.push(stone);
          previous = stone;
        }
      }
    }
    if (!moved) {
      return;
    }
    this.stones = kept;
    this.spawn(true);
    this.turns++;
    this.won = this.peak >= 2048;
    this.blocked = this.noMoves();
    this.elapsed = 0;
    this.impacted = false;
    this.animating = true;
    this.signal(Cue.Tap);
  }
  down(x: number, y: number): void {
    this.pressed = true;
    this.startX = x;
    this.startY = y;
  }
  move(x: number, y: number): void {}
  up(x: number, y: number): void {
    if (!this.pressed) {
      return;
    }
    this.pressed = false;
    const dx = x - this.startX;
    const dy = y - this.startY;
    if (Math.max(Math.abs(dx), Math.abs(dy)) < 15) {
      return;
    }
    if (Math.abs(dx) > Math.abs(dy)) {
      this.slide(dx > 0 ? TileDirection.Right : TileDirection.Left);
    } else {
      this.slide(dy > 0 ? TileDirection.Down : TileDirection.Up);
    }
  }
  cancel(): void {
    this.pressed = false;
    this.pending = -1;
  }
  step(dt: number): void {
    if (!this.animating) {
      return;
    }
    this.elapsed += dt;
    for (const stone of this.stones) {
      stone.step(dt);
    }
    for (const stone of this.ghosts) {
      stone.step(dt);
    }
    if (!this.impacted && this.elapsed >= 0.11) {
      this.impacted = true;
      for (const stone of this.changed) {
        stone.scaleVelocity = 4.2;
      }
      if (this.changed.length > 0) {
        this.signal(Cue.Hit, Math.min(1, 0.42 + 0.14 * this.changed.length));
      }
      this.ghosts = [];
    }
    if (this.elapsed < 0.24) {
      return;
    }
    for (const stone of this.stones) {
      stone.settle();
    }
    this.animating = false;
    this.changed = [];
    if (this.won || this.blocked) {
      this.result = this.won ? '合成 2048' : '棋盘已满';
      this.summary = this.score + ' 分 · 最大 ' + this.peak;
      this.record = this.score;
      this.eligible = this.score > 0;
      this.signal(this.won ? Cue.Win : Cue.Miss);
    } else if (this.pending >= 0) {
      const direction = this.pending as TileDirection;
      this.pending = -1;
      this.slide(direction);
    }
  }
  base(c: Ink, stamp: Stamp): void {
    backdrop(c, '#443c2f', '#161d19');
    plate(c, 82, 86, 196, 197, 11, '#534331', '#bf9f6e');
    c.save();
    stamp(
      c,
      new MaterialLayer(
        Surface.Walnut,
        85,
        89,
        190,
        191,
        0.63,
        [90, 89, 270, 89, 275, 94, 275, 275, 270, 280, 90, 280, 85, 275, 85, 94]
      )
    );
    c.restore();
    for (let i = 0; i < 16; i++) {
      const x = 111 + (i % SIDE) * STRIDE;
      const y = 114 + Math.floor(i / SIDE) * STRIDE;
      plate(c, x - 21, y - 21, 42, 42, 5, 'rgba(32,25,19,0.76)', '#806a4e');
      line(c, x - 15, y + 19, x + 15, y + 19, '#63513e', 0.8);
    }
  }
  private paintStone(c: Ink, stone: Stone, value: number): void {
    const i = limit(Math.round(Math.log2(value)) - 1, 0, CERAMIC.length - 1);
    const half = 20 * stone.scale;
    const x = stone.body.x;
    const y = stone.body.y;
    plate(c, x - half + 0.5, y - half + 2.5, half * 2, half * 2, 5, '#30281f');
    plate(c, x - half, y - half, half * 2, half * 2, 5, CERAMIC[i], '#be986b');
    line(c, x - half + 5, y - half + 2, x + half - 5, y - half + 2, 'rgba(255,246,215,0.54)', 1);
    const size = value < 100 ? 23 : value < 1000 ? 18 : 14;
    label(
      c,
      String(value),
      x,
      y + 0.6,
      size * stone.scale,
      value < 16 ? '#382e24' : '#fff4d8',
      true
    );
  }
  paint(c: Ink): void {
    for (const stone of this.stones) {
      const beforeMerge = !this.impacted && this.changed.indexOf(stone) >= 0;
      this.paintStone(c, stone, beforeMerge ? stone.value / 2 : stone.value);
    }
    for (const stone of this.ghosts) {
      this.paintStone(c, stone, stone.value);
    }
  }
}
