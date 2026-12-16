import type { Harbor, DockGuard } from '../game/Harbor';
import { FOCUS, EYE, FOV_PLANE, GUARD_HEIGHT, WallHit, traceWall } from '../game/HarborMap';
import { length, limit } from '../game/Physics';
import { Ink, Stamp, MaterialLayer, Surface, disk, ring, line, plate, label, poly } from './Ink';

const WIDTH: number = 360;
const RAY_WIDTH: number = 3;
const RAYS: number = WIDTH / RAY_WIDTH;
const HORIZON: number = 164;
const LIGHT: string = '#fff9ef';
const GOLD: string = '#f4d298';
const UI: string = 'rgba(16,17,20,0.88)';

export class HarborView {
  private depth: number[] = new Array<number>(RAYS).fill(0);
  private wall: WallHit = new WallHit();
  private stripe: MaterialLayer = new MaterialLayer(Surface.DockConcrete, 0, 0, 3, 1, 1);
  private gun: MaterialLayer = new MaterialLayer(Surface.HarborGun, 0, 0, 155, 123, 1);
  private guard: MaterialLayer = new MaterialLayer(Surface.HarborGuard, 0, 0, 1, 1, 1);
  private dx: number = 0;
  private dy: number = -1;
  private horizon: number = HORIZON;
  private shade: string[] = ['rgba(18,26,30,0.08)', 'rgba(24,30,35,0.24)'];

  sky(c: Ink): void {
    const sky = c.createLinearGradient(0, 0, 0, 260);
    sky.addColorStop(0, '#63747f');
    sky.addColorStop(0.38, '#a7adaa');
    sky.addColorStop(0.72, '#d6ba99');
    sky.addColorStop(1, '#b8a88d');
    c.fillStyle = sky;
    c.fillRect(0, 0, WIDTH, WIDTH);
  }
  private skyline(c: Ink, yaw: number): void {
    // A few far-off silhouettes rotate with the camera, beyond the customs wall.
    for (let i = 0; i < 6; i++) {
      const delta = (i * Math.PI) / 3 + 0.28 - yaw;
      if (Math.cos(delta) < 0.62) {
        continue;
      }
      const x = 180 + FOCUS * Math.tan(delta);
      const y = this.horizon - 92 + (i % 3) * 8;
      const metal = '#667372';
      line(c, x, y, x, this.horizon + 8, metal, 3);
      line(c, x + 5, y + 2, x + 5, this.horizon + 8, metal, 1);
      line(c, x - 12, y + 4, x + 64, y - 5, metal, 3.1);
      line(c, x, y - 10, x + 53, y - 5, metal, 1.1);
      line(c, x, y - 10, x - 12, y + 4, metal, 1.1);
      line(c, x + 46, y - 3, x + 46, y + 15, metal, 0.8);
      plate(c, x - 3, y + 1, 12, 6, 1, '#576667');
    }
  }
  private ground(c: Ink, game: Harbor): void {
    const floor = c.createLinearGradient(0, this.horizon, 0, 350);
    floor.addColorStop(0, '#b7afa0');
    floor.addColorStop(0.22, '#878780');
    floor.addColorStop(0.67, '#666c69');
    floor.addColorStop(1, '#393e3c');
    c.fillStyle = floor;
    c.fillRect(0, this.horizon, WIDTH, WIDTH - this.horizon);
    for (let i = 0; i <= 12; i++) {
      this.floorLine(c, game, i, 0.8, i, 10.2, 'rgba(48,47,43,0.28)', 0.9);
    }
    for (let j = 1; j < 11; j++) {
      this.floorLine(c, game, 0.8, j, 12.2, j, 'rgba(51,49,44,0.24)', 0.9);
    }
    for (let k = 0; k < 8; k++) {
      const start = 1.2 + k;
      this.floorLine(c, game, 5.92, start, 5.92, start + 0.48, '#d1ad6a', 2);
    }
  }
  private floorLine(
    c: Ink,
    game: Harbor,
    ax: number,
    ay: number,
    bx: number,
    by: number,
    color: string,
    weight: number
  ): void {
    const pa = game.player;
    let da = (ax - pa.x) * this.dx + (ay - pa.y) * this.dy;
    let db = (bx - pa.x) * this.dx + (by - pa.y) * this.dy;
    if (da < 0.7 && db < 0.7) {
      return;
    }
    let la = -(ax - pa.x) * this.dy + (ay - pa.y) * this.dx;
    let lb = -(bx - pa.x) * this.dy + (by - pa.y) * this.dx;
    if (da < 0.7) {
      la += ((lb - la) * (0.7 - da)) / (db - da);
      da = 0.7;
    }
    if (db < 0.7) {
      lb += ((la - lb) * (0.7 - db)) / (da - db);
      db = 0.7;
    }
    line(
      c,
      180 + (la * FOCUS) / da,
      this.horizon + (EYE * FOCUS) / da,
      180 + (lb * FOCUS) / db,
      this.horizon + (EYE * FOCUS) / db,
      color,
      weight
    );
  }
  private walls(c: Ink, game: Harbor, stamp: Stamp): void {
    const s = this.stripe;
    const h = this.wall;
    s.sourceHeight = 256;
    s.w = RAY_WIDTH + 0.28;
    for (let i = 0; i < RAYS; i++) {
      const lateral = (((i + 0.5) / RAYS) * 2 - 1) * FOV_PLANE;
      traceWall(
        game.player.x,
        game.player.y,
        this.dx - this.dy * lateral,
        this.dy + this.dx * lateral,
        h
      );
      this.depth[i] = h.distance;
      const d = Math.max(0.12, h.distance);
      const height = h.material === 1 ? 2.8 : 1.59;
      s.surface =
        h.material === 1
          ? Surface.DockConcrete
          : h.material === 2
            ? Surface.DockBlue
            : Surface.DockRust;
      const u = h.side === 0 ? 1 - h.u : h.u;
      s.sourceWidth = limit(d * 3.6, 2, 20);
      s.sourceX = limit(u * 256 - s.sourceWidth / 2, 0, 256 - s.sourceWidth);
      s.x = i * RAY_WIDTH;
      s.y = this.horizon - ((height - EYE) * FOCUS) / d;
      s.h = (height * FOCUS) / d;
      stamp(c, s);
      c.fillStyle = this.shade[h.side];
      c.fillRect(s.x, s.y, s.w, s.h);
    }
  }
  private forward(game: Harbor, x: number, y: number): number {
    return (x - game.player.x) * this.dx + (y - game.player.y) * this.dy;
  }
  private horizontal(game: Harbor, wx: number, wy: number, d: number): number {
    return 180 + ((-(wx - game.player.x) * this.dy + (wy - game.player.y) * this.dx) * FOCUS) / d;
  }
  private objective(c: Ink, game: Harbor): void {
    const d = this.forward(game, game.siteX, game.siteY);
    if (d < 0.28) {
      return;
    }
    const x = this.horizontal(game, game.siteX, game.siteY, d);
    if (x < 0 || x >= WIDTH || this.depth[Math.floor(x / RAY_WIDTH)] < d - 0.06) {
      return;
    }
    const y = this.horizon + (EYE * FOCUS) / d;
    const w = limit((FOCUS * 0.45) / d, 7, 80);
    const h = w * 0.42;
    plate(c, x - w * 0.64, y - 1.4, w * 1.28, h * 0.46, 2, 'rgba(24,26,21,0.5)');
    plate(c, x - w / 2, y - h, w, h, 2, '#444c43', '#e2c183');
    line(c, x - w * 0.22, y - h + 1, x - w * 0.22, y - 1, '#d4b775', Math.max(1, w * 0.08));
    disk(c, x + w * 0.22, y - h * 0.53, Math.max(1.5, w * 0.056), '#f39961');
    const by = y - h - 17;
    poly(c, [x, by - 9, x + 9, by, x, by + 9, x - 9, by], '#473b26', GOLD, 1);
    label(c, game.site, x, by + 0.5, 11, GOLD, true);
  }
  private actor(c: Ink, game: Harbor, guard: DockGuard, stamp: Stamp): void {
    if (guard.hp === 0 && guard.hitFlash <= 0) {
      return;
    }
    const b = guard.body;
    const d = this.forward(game, b.x, b.y);
    if (d < 0.25) {
      return;
    }
    const x = this.horizontal(game, b.x, b.y, d);
    const row = this.guard;
    const fade = guard.hp === 0 ? limit(guard.hitFlash / 0.22, 0, 1) : 1;
    row.h = (GUARD_HEIGHT * FOCUS) / d;
    row.w = (row.h * 122) / 300;
    row.x = x - row.w / 2;
    row.y = this.horizon + (EYE * FOCUS) / d - row.h + (1 - fade) * 9;
    row.opacity = fade;
    const lo = Math.max(0, Math.floor(row.x / RAY_WIDTH));
    const hi = Math.min(RAYS - 1, Math.floor((row.x + row.w) / RAY_WIDTH));
    if (lo > hi) {
      return;
    }
    c.save();
    c.beginPath();
    let open = -1;
    let visible = false;
    for (let i = lo; i <= hi + 1; i++) {
      const clear = i <= hi && this.depth[i] > d - 0.08;
      if (clear && open < 0) {
        open = i;
      }
      if (!clear && open >= 0) {
        c.rect(open * RAY_WIDTH, 0, (i - open) * RAY_WIDTH + 0.2, WIDTH);
        open = -1;
        visible = true;
      }
    }
    if (visible) {
      c.clip();
      plate(
        c,
        x - row.w * 0.44,
        row.y + row.h - 1.2,
        row.w * 0.88,
        Math.max(2, row.w * 0.13),
        3,
        'rgba(25,28,27,0.40)'
      );
      stamp(c, row);
      if (guard.hp > 0 && guard.cooldown < 0.65 && guard.seesPlayer) {
        poly(c, [x, row.y - 9, x + 3.5, row.y - 3, x - 3.5, row.y - 3], '#f7a251');
      }
      if (guard.flash > 0) {
        disk(c, x + row.w * 0.29, row.y + row.h * 0.31, 3 + guard.flash * 21, '#ffe7a5');
        line(c, x + row.w * 0.29, row.y + row.h * 0.31, 186, 218, 'rgba(253,208,132,0.72)', 1.2);
      }
    }
    c.restore();
  }
  private weapon(c: Ink, game: Harbor, stamp: Stamp): void {
    const swing = game.player.speed * Math.sin(game.elapsed * 9);
    const dip = game.reloading > 0 ? Math.sin((Math.PI * game.reloading) / 1.05) * 36 : 0;
    const gun = this.gun;
    gun.x = 197 + swing * 0.85 + game.kicks * 0.9;
    gun.y = 202 + Math.abs(swing) + dip + game.kicks * 1.5;
    gun.w = 197;
    gun.h = 157;
    if (game.muzzle > 0) {
      const x = gun.x + 9;
      const y = gun.y + 9;
      poly(
        c,
        [
          x - 13,
          y - 12,
          x - 3,
          y - 7,
          x + 1,
          y - 17,
          x + 5,
          y - 4,
          x + 12,
          y - 3,
          x + 6,
          y + 1,
          x + 8,
          y + 8,
          x - 2,
          y + 4,
          x - 8,
          y + 7,
          x - 6,
          y + 1
        ],
        '#ffc763'
      );
      disk(c, x, y, 4.8, '#fff5d1');
    }
    stamp(c, gun);
    const gap = 4.1 + game.kicks;
    const color = game.hitMark > 0 ? '#ffce71' : '#faf6db';
    const y = HORIZON;
    for (let j = 0; j < 2; j++) {
      const thickness = j === 0 ? 3.4 : 1.4;
      const stroke = j === 0 ? '#29342e' : color;
      line(c, 180 - gap - 5, y, 180 - gap, y, stroke, thickness);
      line(c, 180 + gap, y, 180 + gap + 5, y, stroke, thickness);
      line(c, 180, y - gap - 5, 180, y - gap, stroke, thickness);
      line(c, 180, y + gap, 180, y + gap + 5, stroke, thickness);
    }
    if (game.hitMark > 0) {
      for (let i = 0; i < 4; i++) {
        const ax = i % 2 === 0 ? -1 : 1;
        const ay = i < 2 ? -1 : 1;
        line(c, 180 + ax * 5, y + ay * 5, 180 + ax * 9, y + ay * 9, '#ffce71', 1.9);
      }
    }
    if (game.damageGlow > 0) {
      ring(c, 180, 180, 166, 'rgba(236,113,77,0.66)', game.damageGlow * 19 + 1);
    }
  }
  private controls(c: Ink, game: Harbor): void {
    plate(c, 53, 185, 58, 44, 22, game.autoWalk ? GOLD : UI);
    label(c, game.autoWalk ? '停步' : '前进', 82, 207, 15, game.autoWalk ? '#171410' : LIGHT, true);
    disk(c, 83, 257, 25, 'rgba(20,29,32,0.64)');
    ring(c, 83, 257, 24, '#a2b0ad', 1);
    for (let i = 0; i < 4; i++) {
      const a = (Math.PI / 2) * i;
      line(
        c,
        83 + Math.cos(a) * 16,
        257 + Math.sin(a) * 16,
        83 + Math.cos(a) * 20,
        257 + Math.sin(a) * 20,
        '#d7d7c9',
        1.3
      );
    }
    disk(
      c,
      83 + game.movingX * 11,
      257 - game.movingY * 11,
      9,
      game.walking ? '#e8c78c' : '#b0b6a9'
    );
    plate(c, 104, 296, 152, 37, 18, UI);
    line(c, 121, 314, 129, 314, '#a7d6ba', 2.3);
    line(c, 125, 310, 125, 318, '#a7d6ba', 2.3);
    label(c, String(game.health), 147, 315, 15, LIGHT, true);
    line(c, 166, 306, 166, 322, '#6a756c', 0.8);
    for (let i = 0; i < 3; i++) {
      line(c, 177 + i * 3, 312, 177 + i * 3, 318, '#e2c789', 1.6);
    }
    label(c, game.reloading > 0 ? '换弹中' : game.ammo + ' / 12', 215, 315, 15, GOLD, true);
    if (game.canUse && game.between <= 0) {
      plate(c, 128, 226, 104, 40, 20, UI, GOLD);
      label(c, game.useRatio > 0 ? '正在拆包' : '按住拆包', 180, 245, 15, LIGHT, true);
      if (game.useRatio > 0) {
        line(c, 140, 257, 140 + 80 * game.useRatio, 257, GOLD, 2.5);
      }
    }
  }
  private hud(c: Ink, game: Harbor): void {
    plate(c, 116, 24, 110, 34, 17, UI);
    label(c, String(game.wins), 133, 41, 17, '#b0d4cb', true);
    label(c, String(game.losses), 210, 41, 17, '#efb181', true);
    const secs = Math.ceil(game.remaining);
    label(
      c,
      '0:' + (secs < 10 ? '0' : '') + secs,
      171,
      41,
      18,
      secs <= 10 ? '#ff9e78' : LIGHT,
      true
    );
    this.controls(c, game);
  }
  private direction(c: Ink, game: Harbor, showControls: boolean): void {
    const vx = game.siteX - game.player.x;
    const vy = game.siteY - game.player.y;
    const turn = Math.atan2(-vx * this.dy + vy * this.dx, vx * this.dx + vy * this.dy);
    const angle = limit(turn, -Math.PI * 0.8, Math.PI * 0.8);
    c.save();
    if (!showControls) {
      c.translate(12, 47);
      c.scale(1.4, 1.4);
      c.translate(-141, -63);
    }
    plate(c, 141, 63, 78, 23, 11.5, UI);
    const arrowX = 155;
    const arrowY = 75;
    c.save();
    c.translate(arrowX, arrowY);
    c.rotate(angle);
    poly(c, [0, -5, 4.2, 4, 0, 2.3, -4.2, 4], GOLD);
    c.restore();
    label(c, game.site + ' 包点', 186, 75, 13, LIGHT, true);
    c.restore();
    if (game.between > 0) {
      plate(c, 73, 141, 214, 54, 10, 'rgba(20,27,27,0.94)', '#b29e76');
      label(c, game.verdict, 180, 168, 21, LIGHT, true);
    }
  }
  draw(c: Ink, game: Harbor, stamp: Stamp, showControls: boolean = true): void {
    this.dx = Math.cos(game.yaw);
    this.dy = Math.sin(game.yaw);
    this.horizon = HORIZON + game.pitch;
    this.skyline(c, game.yaw);
    this.ground(c, game);
    this.walls(c, game, stamp);
    this.objective(c, game);
    const ordered = game.guards
      .slice()
      .sort(
        (a: DockGuard, b: DockGuard): number =>
          this.forward(game, b.body.x, b.body.y) - this.forward(game, a.body.x, a.body.y)
      );
    for (const guard of ordered) {
      this.actor(c, game, guard, stamp);
    }
    this.weapon(c, game, stamp);
    if (showControls) { this.hud(c, game); }
    this.direction(c, game, showControls);
  }
}
