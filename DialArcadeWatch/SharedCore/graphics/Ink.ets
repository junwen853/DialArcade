export type Ink = CanvasRenderer;
export enum Surface {
  Felt,
  Walnut,
  Night,
  Metal,
  Enamel,
  Turf,
  HarborGun,
  HarborGuard,
  DockConcrete,
  DockBlue,
  DockRust,
  Maple,
  PoolCover,
  SpaceCover,
  HockeyCover,
  PinCover,
  GolfCover,
  TilesCover,
  HarborCover,
  GomokuCover,
  ReversiCover,
  BreakoutCover
}
export class MaterialLayer {
  surface: Surface;
  x: number;
  y: number;
  w: number;
  h: number;
  opacity: number;
  clip: number[];
  sourceX: number = 0;
  sourceWidth: number = 0;
  sourceHeight: number = 0;
  constructor(
    surface: Surface,
    x: number,
    y: number,
    w: number,
    h: number,
    opacity: number,
    clip: number[] = []
  ) {
    this.surface = surface;
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.opacity = opacity;
    this.clip = clip;
  }
}
export type Stamp = (c: Ink, item: MaterialLayer) => void;
export const TAU: number = Math.PI * 2;
export const IVORY: string = '#fff2d6';
export const SUBTLE: string = '#c3c7b7';
export const GOLD: string = '#eac787';

export function disk(c: Ink, x: number, y: number, r: number, color: string): void {
  c.beginPath();
  c.arc(x, y, r, 0, TAU);
  c.fillStyle = color;
  c.fill();
}
export function ring(c: Ink, x: number, y: number, r: number, color: string, width: number = 1): void {
  c.beginPath();
  c.arc(x, y, r, 0, TAU);
  c.lineWidth = width;
  c.strokeStyle = color;
  c.stroke();
}
export function line(
  c: Ink,
  x: number,
  y: number,
  ex: number,
  ey: number,
  color: string,
  w: number
): void {
  c.beginPath();
  c.moveTo(x, y);
  c.lineTo(ex, ey);
  c.strokeStyle = color;
  c.lineWidth = w;
  c.stroke();
}
export function pathRound(c: Ink, x: number, y: number, w: number, h: number, r: number): void {
  const k = Math.min(r, w / 2, h / 2);
  c.beginPath();
  c.moveTo(x + k, y);
  c.lineTo(x + w - k, y);
  c.quadraticCurveTo(x + w, y, x + w, y + k);
  c.lineTo(x + w, y + h - k);
  c.quadraticCurveTo(x + w, y + h, x + w - k, y + h);
  c.lineTo(x + k, y + h);
  c.quadraticCurveTo(x, y + h, x, y + h - k);
  c.lineTo(x, y + k);
  c.quadraticCurveTo(x, y, x + k, y);
  c.closePath();
}
export function plate(
  c: Ink,
  x: number,
  y: number,
  w: number,
  h: number,
  r: number,
  color: string,
  edge: string = ''
): void {
  pathRound(c, x, y, w, h, r);
  c.fillStyle = color;
  c.fill();
  if (edge.length > 0) {
    c.strokeStyle = edge;
    c.lineWidth = 1;
    c.stroke();
  }
}
export function poly(c: Ink, pts: number[], color: string, edge: string = '', w: number = 1): void {
  if (pts.length < 4) {
    return;
  }
  c.beginPath();
  c.moveTo(pts[0], pts[1]);
  for (let i = 2; i + 1 < pts.length; i += 2) {
    c.lineTo(pts[i], pts[i + 1]);
  }
  c.closePath();
  c.fillStyle = color;
  c.fill();
  if (edge.length > 0) {
    c.strokeStyle = edge;
    c.lineWidth = w;
    c.stroke();
  }
}
export function label(
  c: Ink,
  s: string,
  x: number,
  y: number,
  size: number,
  color: string,
  bold: boolean = false
): void {
  c.font = (bold ? 'bold ' : '') + size + 'px sans-serif';
  c.textAlign = 'center';
  c.textBaseline = 'middle';
  c.fillStyle = color;
  c.fillText(s, x, y);
}
export function sphere(c: Ink, x: number, y: number, r: number, body: string, dark: string): void {
  disk(c, x + 1.4, y + 2.4, r + 0.3, 'rgba(0,0,0,0.34)');
  const g = c.createRadialGradient(
    x - r * 0.32,
    y - r * 0.43,
    r * 0.04,
    x + r * 0.12,
    y + r * 0.17,
    r * 1.15
  );
  g.addColorStop(0, '#fffae6');
  g.addColorStop(0.26, body);
  g.addColorStop(0.67, body);
  g.addColorStop(1, dark);
  c.beginPath();
  c.arc(x, y, r, 0, TAU);
  c.fillStyle = g;
  c.fill();
  disk(c, x - r * 0.34, y - r * 0.41, r * 0.13, 'rgba(255,255,248,0.86)');
}
export function backdrop(c: Ink, core: string, edge: string): void {
  const g = c.createRadialGradient(158, 151, 24, 180, 180, 205);
  g.addColorStop(0, core);
  g.addColorStop(1, edge);
  c.fillStyle = g;
  c.fillRect(0, 0, 360, 360);
}
export function texture(
  c: Ink,
  x: number,
  y: number,
  w: number,
  h: number,
  n: number,
  color: string
): void {
  let seed = 7523;
  c.fillStyle = color;
  for (let i = 0; i < n; i++) {
    seed = (seed * 16807) % 2147483647;
    const u = seed / 2147483647;
    seed = (seed * 16807) % 2147483647;
    c.fillRect(x + u * w, y + (seed / 2147483647) * h, 0.65 + (i % 3) * 0.28, 0.6);
  }
}
export function powerBar(c: Ink, power: number, active: boolean, accent: string): void {
  plate(c, 105, 315, 150, 6, 3, '#293331', '#53625c');
  if (power > 0.01) {
    plate(c, 106, 316, Math.max(4, 148 * power), 4, 2, accent);
  }
  if (!active) {
    for (let i = 1; i < 6; i++) {
      line(c, 105 + 25 * i, 317, 105 + 25 * i, 320, '#8b9588', 0.75);
    }
  }
}
