// Pulse timings are milliseconds. Strength and frequency use the motor's 0–100 scale.
export enum TouchFeel {
  Silent,
  Tick,
  Laser,
  Cushion,
  Collision,
  Fire,
  Confirm,
  Damage,
  Magazine,
  Latch,
  Progress,
  Stone,
  Turn,
  Pocket,
  Miss,
  Win
}
export class FeelShape {
  priority: number;
  spacing: number;
  times: number[];
  amplitudes: number[];
  frequency: number;
  constructor(
    priority: number,
    spacing: number,
    times: number[],
    amplitudes: number[],
    frequency: number
  ) {
    this.priority = priority;
    this.spacing = spacing;
    this.times = times;
    this.amplitudes = amplitudes;
    this.frequency = frequency;
  }
}
// Alternating pulse and silence. All backends share these rhythms.
export const FEELS: FeelShape[] = [
  new FeelShape(0, 0, [], [], 0),
  new FeelShape(1, 55, [10], [46], 76),
  new FeelShape(2, 132, [10], [41], 84),
  new FeelShape(3, 55, [13], [66], 69),
  new FeelShape(4, 49, [22], [89], 54),
  new FeelShape(5, 95, [22, 28, 10], [100, 46], 64),
  new FeelShape(7, 90, [13, 30, 20], [85, 99], 74),
  new FeelShape(8, 170, [49, 42, 21], [96, 72], 30),
  new FeelShape(4, 85, [12, 50, 13], [68, 61], 55),
  new FeelShape(5, 75, [22], [85], 78),
  new FeelShape(4, 100, [15], [69], 73),
  new FeelShape(4, 65, [15, 23, 6], [85, 38], 76),
  new FeelShape(4, 85, [10, 29, 16], [52, 83], 59),
  new FeelShape(7, 120, [23, 47, 15], [94, 64], 46),
  new FeelShape(9, 185, [57, 55, 22], [88, 48], 30),
  new FeelShape(10, 210, [16, 47, 21, 50, 33], [52, 77, 100], 74)
];
export class TouchPulse {
  kind: TouchFeel;
  strength: number;
  constructor(kind: TouchFeel = TouchFeel.Silent, strength: number = 0.7) {
    this.kind = kind;
    this.strength = strength;
  }
  offer(kind: TouchFeel, strength: number): void {
    const a = FEELS[kind].priority;
    const b = FEELS[this.kind].priority;
    if (a > b || (a === b && strength > this.strength)) {
      this.kind = kind;
      this.strength = strength;
    }
  }
}
export function pulseAmplitude(p: TouchPulse, level: number, segment: number): number {
  const gain = level === 0 ? 0.55 : level === 2 ? 1.24 : 1;
  const force = Math.min(1, Math.max(0, p.strength));
  return Math.max(
    1,
    Math.min(100, Math.round(FEELS[p.kind].amplitudes[segment] * (0.24 + 0.76 * force) * gain))
  );
}
export function pulseTimes(p: TouchPulse, level: number): number[] {
  const times = FEELS[p.kind].times.slice();
  for (let i = 0; i < times.length; i += 2) {
    times[i] = Math.max(5, Math.round(times[i] * (0.24 + pulseAmplitude(p, level, i / 2) * 0.012)));
  }
  return times;
}
export const FEEL_LEVELS: string[] = ['轻柔', '标准', '强劲'];
