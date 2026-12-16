import { vibrator } from '@kit.SensorServiceKit';
import { TouchFeel, TouchPulse, FEELS, pulseAmplitude, pulseTimes } from '../game/Feedback';

export class WatchHaptics {
  private supported: boolean = false;
  private hd: boolean = false;
  private lastAt: number = -1000;
  private lastPriority: number = 0;
  private until: number = 0;
  private generation: number = 0;
  private pending: number[] = [];
  constructor() {
    this.supported = canIUse('SystemCapability.Sensors.MiscDevice');
    if (this.supported) {
      try {
        this.hd = vibrator.isHdHapticSupported();
      } catch {
        this.hd = false;
      }
    }
  }
  private clearTimers(): void {
    this.generation++;
    for (const timer of this.pending) {
      clearTimeout(timer);
    }
    this.pending = [];
  }
  stop(): void {
    this.clearTimers();
    if (this.supported && Date.now() < this.until) {
      try {
        vibrator.stopVibration().catch(() => {});
      } catch {
        /* Motor already unavailable. */
      }
    }
    this.lastAt = -1000;
    this.until = 0;
    this.lastPriority = 0;
  }
  private timed(times: number[], generation: number): void {
    let offset = 0;
    for (let i = 0; i < times.length; i += 2) {
      const duration = times[i];
      const pulse = (): void => {
        if (generation === this.generation) {
          try {
            vibrator
              .startVibration({ type: 'time', duration: duration }, { usage: 'touch' })
              .catch(() => {});
          } catch {
            /* Keep the visual feedback active. */
          }
        }
      };
      if (offset === 0) {
        pulse();
      } else {
        this.pending.push(setTimeout(pulse, offset));
      }
      offset += duration + (i + 1 < times.length ? times[i + 1] : 0);
    }
  }
  play(p: TouchPulse, level: number): void {
    if (!this.supported || p.kind === TouchFeel.Silent) {
      return;
    }
    const shape = FEELS[p.kind];
    const now = Date.now();
    if (
      shape.priority <= this.lastPriority &&
      (now - this.lastAt < shape.spacing || now < this.until)
    ) {
      return;
    }
    this.clearTimers();
    this.lastAt = now;
    this.lastPriority = shape.priority;
    const times = pulseTimes(p, level);
    this.until =
      now +
      Math.max(
        times.reduce((a: number, b: number): number => a + b, 0),
        shape.times.reduce((a: number, b: number): number => a + b, 0)
      );
    const ticket = this.generation;
    if (this.hd) {
      try {
        const builder = new vibrator.VibratorPatternBuilder();
        let offset = 0;
        for (let i = 0; i < shape.times.length; i += 2) {
          builder.addContinuousEvent(offset, shape.times[i], {
            intensity: pulseAmplitude(p, level, i / 2),
            frequency: shape.frequency
          });
          offset += shape.times[i] + (i + 1 < shape.times.length ? shape.times[i + 1] : 0);
        }
        vibrator
          .startVibration({ type: 'pattern', pattern: builder.build() }, { usage: 'touch' })
          .catch(() => {
            if (ticket === this.generation) {
              this.hd = false;
              this.timed(times, ticket);
            }
          });
        return;
      } catch {
        this.hd = false;
      }
    }
    this.timed(times, ticket);
  }
}
