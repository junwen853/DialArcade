import { Disk, length, limit } from './Physics';

// Original arena. Each character is one game-space cell.
export const DOCK: string[] = [
  '1111111111111',
  '1000000000001',
  '1022000003301',
  '1022000003301',
  '1000000000001',
  '1000330002201',
  '1000330002201',
  '1000000000001',
  '1022000022001',
  '1000000000001',
  '1111111111111'
];
export const FOCUS: number = 224;
export const EYE: number = 0.74;
export const GUARD_HEIGHT: number = 1.48;
export const FOV_PLANE: number = 180 / FOCUS;

export function cellAt(x: number, y: number): number {
  const row = Math.floor(y);
  const col = Math.floor(x);
  if (row < 0 || row >= DOCK.length || col < 0 || col >= DOCK[0].length) {
    return 1;
  }
  return DOCK[row].charCodeAt(col) - 48;
}

export function fits(x: number, y: number, radius: number): boolean {
  for (let row = Math.floor(y - radius); row <= Math.floor(y + radius); row++) {
    for (let col = Math.floor(x - radius); col <= Math.floor(x + radius); col++) {
      if (cellAt(col, row) === 0) {
        continue;
      }
      const dx = x - limit(x, col, col + 1);
      const dy = y - limit(y, row, row + 1);
      if (dx * dx + dy * dy < radius * radius) {
        return false;
      }
    }
  }
  return true;
}

export function moveBody(body: Disk, dt: number): void {
  const nx = body.x + body.vx * dt;
  if (fits(nx, body.y, body.r)) {
    body.x = nx;
  } else {
    body.vx = 0;
  }
  const ny = body.y + body.vy * dt;
  if (fits(body.x, ny, body.r)) {
    body.y = ny;
  } else {
    body.vy = 0;
  }
}

export class WallHit {
  distance: number = 24;
  material: number = 1;
  side: number = 0;
  u: number = 0;
}

// Grid traversal serves rendering, projectile occlusion and enemy sight.
export function traceWall(x: number, y: number, dx: number, dy: number, hit: WallHit): void {
  let col = Math.floor(x);
  let row = Math.floor(y);
  const stepX = dx < 0 ? -1 : 1;
  const stepY = dy < 0 ? -1 : 1;
  const spanX = Math.abs(dx) < 0.000001 ? 1000000 : Math.abs(1 / dx);
  const spanY = Math.abs(dy) < 0.000001 ? 1000000 : Math.abs(1 / dy);
  let toX = (dx < 0 ? x - col : col + 1 - x) * spanX;
  let toY = (dy < 0 ? y - row : row + 1 - y) * spanY;
  for (let i = 0; i < 40; i++) {
    if (toX < toY) {
      col += stepX;
      hit.distance = toX;
      hit.side = 0;
      toX += spanX;
    } else {
      row += stepY;
      hit.distance = toY;
      hit.side = 1;
      toY += spanY;
    }
    hit.material = cellAt(col, row);
    if (hit.material !== 0) {
      const along = hit.side === 0 ? y + hit.distance * dy : x + hit.distance * dx;
      hit.u = along - Math.floor(along);
      return;
    }
  }
}

export function visible(ax: number, ay: number, bx: number, by: number, hit: WallHit): boolean {
  const dx = bx - ax;
  const dy = by - ay;
  const distance = length(dx, dy);
  if (distance < 0.001) {
    return true;
  }
  traceWall(ax, ay, dx / distance, dy / distance, hit);
  return hit.distance + 0.012 >= distance;
}
