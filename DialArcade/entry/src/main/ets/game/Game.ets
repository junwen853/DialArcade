import { TouchFeel, TouchPulse } from './Feedback';
import { Ink, Stamp, ring } from '../graphics/Ink';

export enum Cue {
  Quiet,
  Laser,
  Rifle,
  Tap,
  Hit,
  Flip,
  Pocket,
  Miss,
  Win
}
const CUE_FEELS: TouchFeel[] = [TouchFeel.Silent, TouchFeel.Laser, TouchFeel.Fire, TouchFeel.Cushion,
  TouchFeel.Collision, TouchFeel.Latch, TouchFeel.Pocket, TouchFeel.Miss, TouchFeel.Win];
export class Ripple {
  x: number;
  y: number;
  time: number = 0;
  color: string;
  scale: number;
  constructor(x: number, y: number, color: string, scale: number) {
    this.x = x;
    this.y = y;
    this.color = color;
    this.scale = scale;
  }
}
export abstract class Game {
  abstract status(): string;
  abstract tip(): string;
  abstract base(c: Ink, stamp: Stamp): void;
  abstract paint(c: Ink, stamp: Stamp): void;
  abstract step(dt: number): void;
  abstract down(x: number, y: number): void;
  abstract move(x: number, y: number): void;
  abstract up(x: number, y: number): void;
  abstract cancel(): void;
  abstract awake(): boolean;
  get drawsOwnHud(): boolean { return false; }
  crown(degrees: number): void {}
  revision: number = 0;
  result: string = '';
  summary: string = '';
  record: number = 0;
  eligible: boolean = false;
  cue: Cue = Cue.Quiet;
  ripples: Ripple[] = [];
  pulse: TouchPulse = new TouchPulse();
  signal(c: Cue, strength: number = 0.72, feel: TouchFeel = TouchFeel.Silent): void {
    this.pulse.offer(feel === TouchFeel.Silent ? CUE_FEELS[c] : feel, strength);
    if (c > this.cue) {
      this.cue = c;
    }
  }
  burst(x: number, y: number, color: string, scale: number = 1): void {
    if (this.ripples.length < 12) {
      this.ripples.push(new Ripple(x, y, color, scale));
    }
  }
  tickFx(dt: number): void {
    for (let i = this.ripples.length - 1; i >= 0; i--) {
      this.ripples[i].time += dt;
      if (this.ripples[i].time > 0.38) {
        this.ripples.splice(i, 1);
      }
    }
  }
  paintFx(c: Ink): void {
    for (let i = 0; i < this.ripples.length; i++) {
      const f = this.ripples[i];
      const t = f.time / 0.38;
      c.globalAlpha = 1 - t;
      ring(c, f.x, f.y, 4 + t * 18 * f.scale, f.color, 1.8 - t);
    }
    c.globalAlpha = 1;
  }
}
