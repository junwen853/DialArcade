import { Game, Cue } from './Game';
import { TouchFeel } from './Feedback';
import { limit } from './Physics';
import { captures, choices, fiveLine, chooseWhite } from './BoardRules';
import {
  Ink,
  Stamp,
  Surface,
  MaterialLayer,
  backdrop,
  plate,
  line,
  disk,
  ring,
  label,
  TAU,
  IVORY
} from '../graphics/Ink';

const TOP: number = 78;
const SIDE: number = 204;
const LEFT: number = 78;
class Position {
  cells: number[];
  last: number;
  hands: number;
  constructor(cells: number[], last: number, hands: number) {
    this.cells = cells.slice();
    this.last = last;
    this.hands = hands;
  }
}
export class StoneTable extends Game {
  reversi: boolean;
  n: number;
  cells: number[];
  legal: number[] = [];
  selected: number = -1;
  last: number = -1;
  hands: number = 0;
  player: number = 1;
  private history: Position[] = [];
  private winning: number[] = [];
  private pendingEnd: number = -1;
  private wait: number = 0;
  private motion: number = 1;
  private velocity: number = 0;
  private flipped: number[] = [];
  private gesture: number = 0;
  private fingerX: number = 0;
  private fingerY: number = 0;
  private anchorX: number = 0;
  private anchorY: number = 0;
  private crownDelta: number = 0;
  private pass: boolean = false;
  private black: number = 0;
  private white: number = 0;
  private timber: MaterialLayer = new MaterialLayer(Surface.Maple, 67, 67, 226, 226, 0.89);
  private felt: MaterialLayer = new MaterialLayer(Surface.Felt, 74, 74, 212, 212, 0.43);
  constructor(reversi: boolean) {
    super();
    this.reversi = reversi;
    this.n = reversi ? 8 : 11;
    this.cells = new Array<number>(this.n * this.n).fill(0);
    if (reversi) {
      this.cells[27] = 2;
      this.cells[28] = 1;
      this.cells[35] = 1;
      this.cells[36] = 2;
    }
    this.refreshLegal();
  }
  get drawsOwnHud(): boolean {
    return true;
  }
  private get spacing(): number {
    return SIDE / (this.reversi ? this.n : this.n - 1);
  }
  private center(i: number, horizontal: boolean): number {
    return (
      (horizontal ? LEFT : TOP) +
      ((horizontal ? i % this.n : Math.floor(i / this.n)) + (this.reversi ? 0.5 : 0)) * this.spacing
    );
  }
  private name(i: number): string {
    return String.fromCharCode(65 + (i % this.n)) + (Math.floor(i / this.n) + 1);
  }
  private refreshLegal(): void {
    this.legal = choices(this.cells, this.n, this.player, this.reversi);
    this.crownDelta = 0;
    this.black = this.cells.filter((p: number): boolean => p === 1).length;
    this.white = this.cells.filter((p: number): boolean => p === 2).length;
  }
  status(): string {
    if (this.pendingEnd >= 0) {
      return this.pendingEnd === 0 ? '和棋' : this.pendingEnd === 1 ? '黑方获胜' : '白方获胜';
    }
    if (this.pass) {
      return this.player === 1 ? '白方无棋，你继续' : '黑方无棋，白方继续';
    }
    if (this.player === 2) {
      return '白方思考中';
    }
    if (this.selected >= 0) {
      return '黑方预选 ' + this.name(this.selected);
    }
    return this.reversi ? '黑 ' + this.black + '   白 ' + this.white : '点选或慢拖微调';
  }
  tip(): string {
    return '松手只预选，点落子确认';
  }
  awake(): boolean {
    return !this.result && (this.wait > 0 || this.motion !== 1 || this.velocity !== 0);
  }
  private selectAt(x: number, y: number): void {
    const offset = this.reversi ? 0.5 : 0;
    const col = Math.round((x - LEFT) / this.spacing - offset),
      row = Math.round((y - TOP) / this.spacing - offset);
    if (col < 0 || row < 0 || col >= this.n || row >= this.n) {
      return;
    }
    const cell = row * this.n + col;
    if (this.selected === cell) {
      return;
    }
    this.selected = cell;
    this.pulse.offer(TouchFeel.Tick, this.legal.indexOf(cell) >= 0 ? 0.5 : 0.25);
  }
  down(x: number, y: number): void {
    this.gesture = 0;
    if (this.pendingEnd >= 0) {
      return;
    }
    if (y >= 292 && y <= 338) {
      if (x > 75 && x < 158) { this.gesture = 2; }
      if (x >= 162 && x < 272) { this.gesture = 3; }
      return;
    }
    if (this.player === 1 && x >= 65 && x <= 295 && y >= 65 && y <= 291) {
      this.gesture = 1;
      this.selectAt(x, y);
      this.fingerX = x;
      this.fingerY = y;
      this.anchorX = this.selected >= 0 ? this.center(this.selected, true) : x;
      this.anchorY = this.selected >= 0 ? this.center(this.selected, false) : y;
    }
  }
  move(x: number, y: number): void {
    if (this.gesture === 1) {
      // Relative slow movement makes a cell wider than the finger's precision.
      this.selectAt(
        limit(this.anchorX + (x - this.fingerX) * 0.46, LEFT, LEFT + SIDE),
        limit(this.anchorY + (y - this.fingerY) * 0.46, TOP, TOP + SIDE)
      );
    }
  }
  up(x: number, y: number): void {
    const g = this.gesture;
    if (g === 1) {
      this.move(x, y);
      this.gesture = 0;
      return;
    }
    this.gesture = 0;
    if (y < 292 || y > 338) {
      return;
    }
    if (g === 2 && x > 75 && x < 158) {
      this.undo();
    }
    if (
      g === 3 &&
      x >= 162 &&
      x < 272 &&
      this.player === 1 &&
      this.legal.indexOf(this.selected) >= 0
    ) {
      this.history.push(new Position(this.cells, this.last, this.hands));
      this.place(this.selected);
    }
  }
  cancel(): void {
    this.gesture = 0;
    this.crownDelta = 0;
  }
  crown(degrees: number): void {
    if (this.player !== 1 || this.pendingEnd >= 0 || this.legal.length === 0) {
      return;
    }
    this.crownDelta += degrees;
    const steps = Math.trunc(this.crownDelta / 8);
    if (!steps) {
      return;
    }
    this.crownDelta -= steps * 8;
    let ix = this.legal.indexOf(this.selected);
    if (ix < 0) {
      ix = this.legal.indexOf(this.reversi ? this.legal[0] : Math.floor(this.cells.length / 2));
      if (ix < 0) {
        ix = 0;
      }
    } else {
      ix = (((ix + steps) % this.legal.length) + this.legal.length) % this.legal.length;
    }
    this.selected = this.legal[ix];
    this.pulse.offer(TouchFeel.Tick, 0.5);
  }
  private undo(): void {
    const old = this.history.pop();
    if (old === undefined) {
      return;
    }
    this.cells = old.cells;
    this.last = old.last;
    this.hands = old.hands;
    this.player = 1;
    this.selected = -1;
    this.wait = 0;
    this.motion = 1;
    this.velocity = 0;
    this.flipped = [];
    this.pass = false;
    this.refreshLegal();
    this.signal(Cue.Tap, 0.54, TouchFeel.Turn);
  }
  private place(at: number): void {
    const who = this.player;
    this.pass = false;
    this.flipped = this.reversi ? captures(this.cells, this.n, at, who) : [];
    this.cells[at] = who;
    for (const i of this.flipped) {
      this.cells[i] = who;
    }
    this.last = at;
    this.selected = -1;
    this.motion = 0;
    this.velocity = 0;
    if (who === 1) {
      this.hands++;
    }
    this.signal(
      this.reversi ? Cue.Flip : Cue.Tap,
      who === 1 ? 0.86 : 0.53,
      this.reversi ? TouchFeel.Turn : TouchFeel.Stone
    );
    this.winning = this.reversi ? [] : fiveLine(this.cells, this.n, at, who);
    this.player = 3 - who;
    this.refreshLegal();
    if (this.winning.length > 0) {
      this.pendingEnd = who;
    } else if (this.legal.length === 0) {
      if (this.reversi) {
        this.player = who;
        this.refreshLegal();
        this.pass = this.legal.length > 0;
      }
      if (this.legal.length === 0) {
        this.pendingEnd = this.reversi
          ? this.black === this.white
            ? 0
            : this.black > this.white
              ? 1
              : 2
          : 0;
      }
    }
    this.wait = this.pendingEnd >= 0 ? 1.0 : this.player === 2 ? 0.52 : 0;
  }
  step(dt: number): void {
    if (this.result.length > 0) {
      return;
    }
    if (this.motion !== 1 || this.velocity !== 0) {
      this.velocity += ((1 - this.motion) * 315 - this.velocity * 25) * dt;
      this.motion += this.velocity * dt;
      if (Math.abs(this.motion - 1) < 0.002 && Math.abs(this.velocity) < 0.06) {
        this.motion = 1;
        this.velocity = 0;
      }
    }
    if (this.wait <= 0) {
      return;
    }
    this.wait = Math.max(0, this.wait - dt);
    if (this.wait > 0) {
      return;
    }
    if (this.pendingEnd >= 0) {
      this.result = this.pendingEnd === 1 ? '你赢了' : this.pendingEnd === 2 ? '白方获胜' : '和棋';
      this.summary = this.reversi
        ? '黑 ' + this.black + ' 子  ·  白 ' + this.white + ' 子'
        : '你共落下 ' + this.hands + ' 手';
      this.eligible = this.pendingEnd === 1;
      this.record = this.reversi ? this.black : this.hands;
      this.signal(this.pendingEnd === 1 ? Cue.Win : this.pendingEnd === 2 ? Cue.Miss : Cue.Pocket);
    } else if (this.player === 2) {
      const at = chooseWhite(this.cells, this.n, this.legal, this.reversi);
      if (at >= 0) {
        this.place(at);
      }
    }
  }
  base(c: Ink, stamp: Stamp): void {
    backdrop(c, this.reversi ? '#253d39' : '#42372d', '#090a0c');
    plate(
      c,
      63,
      64,
      234,
      233,
      11,
      this.reversi ? '#1d2826' : '#493320',
      this.reversi ? '#889990' : '#cba974'
    );
    plate(c, 67, 67, 226, 226, 7, this.reversi ? '#31615a' : '#d4a568');
    stamp(c, this.reversi ? this.felt : this.timber);
    if (this.reversi) {
      for (let y = 0; y < 8; y++) {
        for (let x = 0; x < 8; x++) {
          if ((x + y) % 2 === 0) {
            c.fillStyle = 'rgba(156,199,172,0.10)';
            c.fillRect(LEFT + x * this.spacing, TOP + y * this.spacing, this.spacing, this.spacing);
          }
        }
      }
    }
    const n = this.reversi ? this.n + 1 : this.n;
    for (let i = 0; i < n; i++) {
      const pos = i * this.spacing;
      const ink = this.reversi ? '#142d2b' : '#655137';
      line(c, LEFT + pos, TOP, LEFT + pos, TOP + SIDE, ink, i === 0 || i === n - 1 ? 1.4 : 0.85);
      line(c, LEFT, TOP + pos, LEFT + SIDE, TOP + pos, ink, i === 0 || i === n - 1 ? 1.4 : 0.85);
    }
    if (!this.reversi) {
      for (const cell of [36, 40, 60, 80, 84]) {
        disk(c, this.center(cell, true), this.center(cell, false), 2.05, '#5b422a');
      }
    }
  }
  private piece(
    c: Ink,
    x: number,
    y: number,
    r: number,
    who: number,
    squash: number,
    elevation: number
  ): void {
    c.save();
    c.translate(x, y);
    c.scale(1, 0.76);
    disk(c, 1.1, 2.8, r * 0.99, 'rgba(12,18,16,0.40)');
    c.restore();
    c.save();
    c.translate(x, y - elevation);
    c.scale(1, Math.max(0.1, squash));
    disk(c, 0, 1.2, r, who === 1 ? '#161a1a' : '#a6a28c');
    const light = c.createRadialGradient(-r * 0.3, -r * 0.46, 0.08, 0, 0, r * 1.12);
    light.addColorStop(0, who === 1 ? '#69716f' : '#fffcef');
    light.addColorStop(0.38, who === 1 ? '#333b3b' : '#f2eddb');
    light.addColorStop(1, who === 1 ? '#101415' : '#c9c3ac');
    c.fillStyle = light;
    c.beginPath();
    c.arc(0, 0, r, 0, TAU);
    c.fill();
    c.restore();
  }
  private selectionLens(c: Ink): void {
    if (this.gesture !== 1 || this.selected < 0) {
      return;
    }
    const col = this.selected % this.n;
    const row = Math.floor(this.selected / this.n);
    const x = limit(this.fingerX, 117, 243);
    const y = this.fingerY > 160 ? Math.max(119, this.fingerY - 89) : Math.min(244, this.fingerY + 92);
    plate(c, x - 56, y - 53, 112, 103, 16, '#191a1e', '#f4d298');
    label(c, this.name(this.selected) + (this.legal.indexOf(this.selected) >= 0 ? '  可落子' : '  换个位置'), x, y - 39, 12, IVORY, true);
    for (let dy = -1; dy <= 1; dy++) {
      for (let dx = -1; dx <= 1; dx++) {
        const px = x + dx * 27;
        const py = y + 3 + dy * 25;
        const cx = col + dx;
        const cy = row + dy;
        if (cx < 0 || cy < 0 || cx >= this.n || cy >= this.n) { continue; }
        line(c, px - 12, py, px + 12, py, '#968978', 0.9);
        line(c, px, py - 11, px, py + 11, '#968978', 0.9);
        const who = this.cells[cy * this.n + cx];
        if (who) { this.piece(c, px, py, 10.1, who, 0.92, 0); }
      }
    }
    ring(c, x, y + 3, 12, this.legal.indexOf(this.selected) >= 0 ? '#ffe4a0' : '#f49877', 2.4);
  }
  paint(c: Ink, stamp: Stamp, showLens: boolean = true): void {
    label(
      c,
      this.reversi ? '翻面黑白棋' : '枫木五子棋',
      169,
      27,
      16,
      '#fff9ef',
      true
    );
    label(c, this.status(), 167, 49, 13, '#f4d298', true);
    const valid = this.player === 1 && this.pendingEnd < 0 && this.legal.indexOf(this.selected) >= 0;
    if (this.reversi && this.player === 1 && this.pendingEnd < 0) {
      for (const cell of this.legal) {
        disk(c, this.center(cell, true), this.center(cell, false), 2.7, '#b7d7b2');
      }
    }
    for (let i = 0; i < this.cells.length; i++) {
      if (!this.cells[i]) {
        continue;
      }
      let who = this.cells[i];
      let squash = this.reversi ? 0.92 : 0.84;
      let lift = 0;
      if (i === this.last) {
        lift = (1 - this.motion) * 8;
      } else if (this.motion !== 1 && this.flipped.indexOf(i) >= 0) {
        const angle = Math.PI * limit(this.motion, 0, 1);
        squash *= Math.abs(Math.cos(angle));
        if (angle < Math.PI / 2) {
          who = 3 - who;
        }
      }
      const x = this.center(i, true),
        y = this.center(i, false);
      this.piece(c, x, y, this.spacing * (this.reversi ? 0.424 : 0.437), who, squash, lift);
      if (i === this.last) {
        ring(c, x, y - lift, 2.8, who === 1 ? '#dfbd86' : '#97683e', 1.1);
      }
    }
    if (this.winning.length > 0) {
      const a = this.winning[0],
        b = this.winning[this.winning.length - 1];
      line(
        c,
        this.center(a, true),
        this.center(a, false),
        this.center(b, true),
        this.center(b, false),
        '#e3a448',
        2.2
      );
    }
    if (this.selected >= 0 && this.pendingEnd < 0) {
      const x = this.center(this.selected, true),
        y = this.center(this.selected, false);
      if (valid) {
        c.save();
        c.globalAlpha = 0.51;
        this.piece(c, x, y, this.spacing * 0.42, 1, 0.86, 0);
        c.restore();
      }
      ring(c, x, y, this.spacing * 0.49, valid ? '#fff5bb' : '#d56844', 2);
    }
    plate(c, 86, 294, 70, 44, 22, this.gesture === 2 ? '#404146' : '#28292d');
    label(c, '悔棋', 121, 316, 15, this.history.length ? '#fff9ef' : '#a09e9b');
    plate(c, 162, 294, 108, 44, 22, valid ? (this.gesture === 3 ? '#d3ac6f' : '#f4d298') : '#303135');
    label(
      c,
      this.player === 2
        ? '白方回合'
        : this.selected >= 0
          ? valid
            ? '落子  ' + this.name(this.selected)
            : '请重新选点'
          : '先选棋位',
      215,
      316,
      15,
      valid ? '#171410' : '#d2ccc2',
      true
    );
    if (showLens) { this.selectionLens(c); }
  }
}
