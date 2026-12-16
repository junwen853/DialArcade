import { Ink, MaterialLayer, Surface } from '../graphics/Ink';

const files: string[] = [
  'mat_felt.jpg', 'mat_walnut.jpg', 'mat_night.jpg', 'mat_metal.jpg',
  'mat_enamel.jpg', 'mat_turf.jpg', 'harbor_gun.png', 'harbor_guard.png',
  'dock_concrete.jpg', 'dock_blue.jpg', 'dock_rust.jpg', 'mat_maple.jpg',
  'cover_pool.jpg', 'cover_space.jpg', 'cover_hockey.jpg', 'cover_pin.jpg', 'cover_golf.jpg',
  'cover_tiles.jpg', 'cover_harbor.jpg', 'cover_gomoku.jpg', 'cover_reversi.jpg', 'cover_breakout.jpg'
];
const bitmaps: Map<Surface, ImageBitmap> = new Map<Surface, ImageBitmap>();
export function stampMaterial(c: Ink, layer: MaterialLayer): void {
  let tile = bitmaps.get(layer.surface);
  if (tile === undefined) {
    tile = new ImageBitmap('resources/base/media/' + files[layer.surface]);
    bitmaps.set(layer.surface, tile);
  }
  if (layer.sourceWidth > 0) {
    c.drawImage(tile, layer.sourceX, 0, layer.sourceWidth, layer.sourceHeight,
      layer.x, layer.y, layer.w, layer.h);
    return;
  }
  c.save();
  if (layer.clip.length > 0) {
    const p = layer.clip;
    c.beginPath();
    c.moveTo(p[0], p[1]);
    for (let i = 2; i + 1 < p.length; i += 2) {
      c.lineTo(p[i], p[i + 1]);
    }
    c.closePath();
    c.clip();
  }
  c.globalAlpha = layer.opacity;
  c.drawImage(tile, layer.x, layer.y, layer.w, layer.h);
  c.restore();
}
