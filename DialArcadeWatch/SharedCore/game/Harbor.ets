import { TouchFeel } from './Feedback';
import { Game, Cue } from './Game';
import { Disk, length, limit } from './Physics';
import { EYE, FOCUS, GUARD_HEIGHT, WallHit, fits, moveBody, traceWall, visible } from './HarborMap';
import { HarborView } from '../graphics/HarborView';
import { Ink, Stamp } from '../graphics/Ink';

export class DockGuard {
  body: Disk;
  origin: number;
  homeY: number;
  phase: number;
  hp: number = 2;
  cooldown: number;
  flash: number = 0;
  hitFlash: number = 0;
  seesPlayer: boolean = false;
  constructor(x: number, y: number, phase: number, delay: number) {
    this.body = new Disk(x, y, 0.23);
    this.origin = x;
    this.homeY = y;
    this.phase = phase;
    this.cooldown = delay;
  }
}

const MAGAZINE: number = 12;
const USE_TIME: number = 1.5;
enum Gesture {
  Idle,
  Walk,
  Look,
  Use
}

export class Harbor extends Game {
  player: Disk = new Disk(6.5, 9.25, 0.22);
  yaw: number = -Math.PI / 2;
  pitch: number = 0;
  guards: DockGuard[] = [];
  site: string = 'A';
  autoWalk: boolean = false;
  wins: number = 0;
  losses: number = 0;
  kills: number = 0;
  health: number = 100;
  ammo: number = MAGAZINE;
  reloading: number = 0;
  kicks: number = 0;
  roundsFired: number = 0;
  hitMark: number = 0;
  damageGlow: number = 0;
  muzzle: number = 0;
  elapsed: number = 0;
  remaining: number = 55;
  useProgress: number = 0;
  between: number = 0;
  verdict: string = '';
  movingX: number = 0;
  movingY: number = 0;
  private mode: Gesture = Gesture.Idle;
  private startX: number = 0;
  private startY: number = 0;
  private lastX: number = 0;
  private lastY: number = 0;
  private held: number = 0;
  private dragAim: boolean = false;
  private fireWait: number = 0;
  private kickSpeed: number = 0;
  private scratch: WallHit = new WallHit();
  private view: HarborView = new HarborView();

  constructor() {
    super();
    this.resetRound();
  }
  get drawsOwnHud(): boolean {
    return true;
  }
  get siteX(): number {
    return this.site === 'A' ? 6.55 : 10.45;
  }
  get siteY(): number {
    return this.site === 'A' ? 3.55 : 7.53;
  }
  get canUse(): boolean {
    return (
      length(this.player.x - this.siteX, this.player.y - this.siteY) <= 0.98 &&
      visible(this.player.x, this.player.y, this.siteX, this.siteY, this.scratch)
    );
  }
  get useRatio(): number {
    return this.useProgress / USE_TIME;
  }
  get walking(): boolean {
    return this.mode === Gesture.Walk;
  }
  status(): string {
    return (
      '比分 ' +
      this.wins +
      ' 比 ' +
      this.losses +
      '，' +
      this.site +
      ' 点，' +
      Math.ceil(this.remaining) +
      ' 秒，生命 ' +
      this.health +
      '，余弹 ' +
      this.ammo
    );
  }
  tip(): string {
    return '左侧移动，右侧转向开火';
  }
  awake(): boolean {
    return this.result.length === 0;
  }
  base(c: Ink, stamp: Stamp): void {
    this.view.sky(c);
  }
  paint(c: Ink, stamp: Stamp): void {
    this.view.draw(c, this, stamp);
  }

  private resetRound(): void {
    this.cancel();
    this.site = (this.wins + this.losses) % 2 === 0 ? 'A' : 'B';
    this.player.place(6.5, 9.25);
    this.yaw = -Math.PI / 2;
    this.pitch = 0;
    this.health = 100;
    this.ammo = MAGAZINE;
    this.reloading = 0;
    this.fireWait = 0;
    this.kicks = 0;
    this.kickSpeed = 0;
    this.muzzle = 0;
    this.hitMark = 0;
    this.damageGlow = 0;
    this.elapsed = 0;
    this.remaining = 55;
    this.verdict = '';
    this.guards = [
      new DockGuard(6.50, 6.38, 0.78, 2.7),
      new DockGuard(this.site === 'A' ? 7.4 : 9.3, this.site === 'A' ? 4.44 : 7.5, 2.55, 4.0)
    ];
    if (this.wins + this.losses > 0) {
      this.guards.push(new DockGuard(3.5, 7.45, 4.2, 4.5));
    }
  }
  private endRound(won: boolean, message: string): void {
    this.cancel();
    this.player.vx = 0;
    this.player.vy = 0;
    this.between = 1.65;
    this.verdict = message;
    if (won) {
      this.wins++;
    } else {
      this.losses++;
    }
    this.signal(won ? Cue.Win : Cue.Miss);
  }
  reload(): void {
    if (this.between <= 0 && this.reloading <= 0 && this.ammo < MAGAZINE) {
      this.reloading = 1.05;
      this.signal(Cue.Tap, 0.75, TouchFeel.Magazine);
    }
  }
  private shoot(): void {
    if (this.reloading > 0 || this.fireWait > 0 || this.ammo === 0) {
      return;
    }
    this.ammo--;
    this.roundsFired++;
    this.fireWait = 0.185;
    this.kickSpeed = Math.min(80, this.kickSpeed + 54);
    this.muzzle = 0.075;
    this.signal(Cue.Rifle);
    const dx = Math.cos(this.yaw);
    const dy = Math.sin(this.yaw);
    traceWall(this.player.x, this.player.y, dx, dy, this.scratch);
    let nearest = this.scratch.distance;
    let picked: DockGuard | undefined = undefined;
    for (const guard of this.guards) {
      if (guard.hp <= 0) {
        continue;
      }
      const gx = guard.body.x - this.player.x;
      const gy = guard.body.y - this.player.y;
      const forward = gx * dx + gy * dy;
      const side = -gx * dy + gy * dx;
      const height = EYE + (this.pitch * forward) / FOCUS;
      if (
        forward > 0 &&
        forward < nearest &&
        Math.abs(side) < guard.body.r + 0.04 &&
        height > 0.03 &&
        height < GUARD_HEIGHT
      ) {
        nearest = forward;
        picked = guard;
      }
    }
    if (picked !== undefined) {
      picked.hp--;
      picked.hitFlash = 0.22;
      picked.cooldown = Math.max(picked.cooldown, 0.55);
      this.hitMark = 0.22;
      this.pulse.offer(TouchFeel.Confirm, 0.86);
      if (picked.hp === 0) {
        this.kills++;
      }
    }
    if (this.ammo === 0) {
      this.reload();
    }
  }
  down(x: number, y: number): void {
    if (this.between > 0 || this.result.length > 0) {
      return;
    }
    this.startX = this.lastX = x;
    this.startY = this.lastY = y;
    this.held = 0;
    this.dragAim = false;
    if (this.canUse && Math.abs(x - 180) < 53 && Math.abs(y - 246) < 25) {
      this.autoWalk = false;
      this.player.vx = 0;
      this.player.vy = 0;
      this.mode = Gesture.Use;
      return;
    }
    if (Math.abs(x - 200) < 42 && Math.abs(y - 314) < 23) {
      this.reload();
      return;
    }
    if (Math.abs(x - 82) <= 30 && Math.abs(y - 207) <= 23) {
      this.autoWalk = !this.autoWalk;
      this.player.vx = 0;
      this.player.vy = 0;
      this.signal(Cue.Tap, 0.56, TouchFeel.Tick);
      return;
    }
    if (x < 128 && y > 198) {
      this.autoWalk = false;
      this.mode = Gesture.Walk;
      return;
    }
    this.mode = Gesture.Look;
  }
  move(x: number, y: number): void {
    if (this.mode === Gesture.Walk) {
      const dx = (x - this.startX) / 27;
      const dy = (this.startY - y) / 27;
      const mag = Math.max(1, length(dx, dy));
      this.movingX = dx / mag;
      this.movingY = dy / mag;
    } else if (this.mode === Gesture.Look) {
      if (this.held < 0.17 && length(x - this.startX, y - this.startY) >= 8) { this.dragAim = true; }
      this.turn((x - this.lastX) * 0.0102);
      this.pitch = limit(this.pitch + (this.lastY - y) * 0.36, -40, 40);
    } else if (this.mode === Gesture.Use && (Math.abs(x - 180) > 62 || Math.abs(y - 246) > 35)) {
      this.cancel();
    }
    this.lastX = x;
    this.lastY = y;
  }
  up(x: number, y: number): void {
    if (this.mode === Gesture.Look) {
      this.move(x, y);
      if (!this.dragAim && this.held < 0.17 && length(x - this.startX, y - this.startY) < 11) {
        this.shoot();
      }
    }
    this.releaseTouch();
  }
  cancel(): void {
    this.autoWalk = false;
    this.releaseTouch();
  }
  private releaseTouch(): void {
    this.mode = Gesture.Idle;
    this.movingX = 0;
    this.movingY = 0;
    this.useProgress = 0;
    this.held = 0;
    if (!this.autoWalk) { this.player.vx = 0; this.player.vy = 0; }
  }
  private turn(by: number): void {
    this.yaw = Math.atan2(Math.sin(this.yaw + by), Math.cos(this.yaw + by));
  }
  crown(degrees: number): void {
    if (this.between <= 0) {
      this.turn(degrees * 0.0055);
    }
  }
  private separateGuard(b: Disk): void {
    const p = this.player;
    const dx = p.x - b.x;
    const dy = p.y - b.y;
    const distance = length(dx, dy);
    const gap = p.r + b.r - distance;
    if (gap <= 0) { return; }
    const nx = distance > 0.0001 ? dx / distance : -Math.cos(this.yaw);
    const ny = distance > 0.0001 ? dy / distance : -Math.sin(this.yaw);
    if (fits(p.x + nx * gap, p.y + ny * gap, p.r)) {
      p.x += nx * gap; p.y += ny * gap;
    } else if (fits(b.x - nx * gap, b.y - ny * gap, b.r)) {
      b.x -= nx * gap; b.y -= ny * gap;
    }
  }
  private updateGuards(dt: number): void {
    for (const guard of this.guards) {
      guard.hitFlash = Math.max(0, guard.hitFlash - dt);
      guard.flash = Math.max(0, guard.flash - dt);
      if (guard.hp === 0) {
        continue;
      }
      const b = guard.body;
      const destX = guard.origin + Math.sin(this.elapsed * 0.83 + guard.phase) * 0.48;
      const destY = guard.homeY + Math.cos(this.elapsed * 0.61 + guard.phase) * 0.2;
      b.vx += ((destX - b.x) * 10 - b.vx * 5) * dt;
      b.vy += ((destY - b.y) * 10 - b.vy * 5) * dt;
      moveBody(b, dt);
      this.separateGuard(b);
      guard.seesPlayer = visible(b.x, b.y, this.player.x, this.player.y, this.scratch);
      if (!guard.seesPlayer) {
        guard.cooldown = Math.max(guard.cooldown, 0.9);
        continue;
      }
      guard.cooldown -= dt;
      if (guard.cooldown <= 0) {
        guard.cooldown = 2.35 + guard.phase * 0.1;
        guard.flash = 0.18;
        this.damageGlow = 0.34;
        this.health = Math.max(0, this.health - 12);
        this.signal(Cue.Hit, 0.9, TouchFeel.Damage);
      }
    }
  }
  step(dt: number): void {
    if (this.result.length > 0) {
      return;
    }
    if (this.between > 0) {
      this.between = Math.max(0, this.between - dt);
      if (this.between === 0) {
        if (this.wins === 2 || this.losses === 2) {
          this.result = this.wins === 2 ? '灰港告捷' : '行动结束';
          this.record = this.wins * 500 + this.kills * 100;
          this.eligible = this.record > 0;
          this.summary = this.wins + ' 比 ' + this.losses + ' · ' + this.kills + ' 次击破';
        } else {
          this.resetRound();
        }
      }
      return;
    }
    this.elapsed += dt;
    this.remaining = Math.max(0, this.remaining - dt);
    this.fireWait = Math.max(0, this.fireWait - dt);
    this.hitMark = Math.max(0, this.hitMark - dt);
    this.muzzle = Math.max(0, this.muzzle - dt);
    this.damageGlow = Math.max(0, this.damageGlow - dt);
    this.kickSpeed += (-this.kicks * 310 - this.kickSpeed * 23) * dt;
    this.kicks += this.kickSpeed * dt;
    if (this.reloading > 0) {
      this.reloading = Math.max(0, this.reloading - dt);
      if (this.reloading === 0) {
        this.ammo = MAGAZINE;
        this.signal(Cue.Flip, 0.82, TouchFeel.Latch);
      }
    }
    if (this.mode === Gesture.Look) {
      this.held += dt;
      if (!this.dragAim && this.held >= 0.17) {
        this.shoot();
      }
    }
    const dx = Math.cos(this.yaw);
    const dy = Math.sin(this.yaw);
    const speed = 2.15;
    const forward = this.autoWalk ? 1 : this.movingY;
    this.player.vx += ((dx * forward - dy * this.movingX) * speed - this.player.vx) * 14 * dt;
    this.player.vy += ((dy * forward + dx * this.movingX) * speed - this.player.vy) * 14 * dt;
    const prevX = this.player.x;
    const prevY = this.player.y;
    moveBody(this.player, dt);
    if (this.autoWalk && length(this.player.x - prevX, this.player.y - prevY) < dt * 0.06) {
      this.autoWalk = false;
      this.signal(Cue.Tap, 0.5, TouchFeel.Cushion);
    }
    this.updateGuards(dt);
    if (this.health <= 0) {
      this.endRound(false, '守卫控制了港区');
      return;
    }
    if (this.remaining <= 0) {
      this.endRound(false, '倒计时结束');
      return;
    }
    if (this.mode === Gesture.Use && this.canUse) {
      const beat = Math.floor(this.useProgress / 0.5);
      this.useProgress += dt;
      if (Math.floor(this.useProgress / 0.5) > beat) { this.pulse.offer(TouchFeel.Progress, 0.48 + beat * 0.16); }
      if (this.useProgress >= USE_TIME) {
        this.endRound(true, '成功拆包');
      }
    }
  }
}
