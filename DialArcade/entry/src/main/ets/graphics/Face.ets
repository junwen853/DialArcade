import { FEEL_LEVELS } from '../game/Feedback';
import { Arcade, LIBRARY, Screen, recordText } from '../game/Arcade';
import { Ink, MaterialLayer, Stamp, Surface, disk, line, pathRound, plate, label, poly } from './Ink';

const PAPER = '#fff9ef';
const GOLD = '#f4d298';
const MUTED = '#d2ccc2';
const PANEL = '#28292d';
const DARK = '#171410';
const COVER: Surface[] = [
  Surface.PoolCover, Surface.SpaceCover, Surface.HockeyCover, Surface.PinCover, Surface.GolfCover,
  Surface.TilesCover, Surface.HarborCover, Surface.GomokuCover, Surface.ReversiCover, Surface.BreakoutCover
];

function chevron(c: Ink, x: number, y: number, dir: number, color: string): void {
  line(c, x - dir * 3, y - 6, x + dir * 3, y, color, 2.6);
  line(c, x + dir * 3, y, x - dir * 3, y + 6, color, 2.6);
}

function grid(c: Ink, x: number, y: number, color: string): void {
  for (let i = 0; i < 4; i++) {
    plate(c, x - 7 + (i % 2) * 8, y - 7 + Math.floor(i / 2) * 8, 6, 6, 1.6, color);
  }
}

function play(c: Ink, x: number, y: number, color: string): void {
  poly(c, [x - 5, y - 7, x + 6.5, y, x - 5, y + 7], color, color, 1.5);
}

function primary(c: Ink, a: Arcade, text: string, y: number, width: number, icon: boolean): void {
  const down = a.pressed(180, y, width, 48);
  const w = down ? width - 6 : width;
  const h = down ? 42 : 46;
  pathRound(c, 180 - w / 2, y - h / 2, w, h, h / 2);
  const light = c.createLinearGradient(180, y - 24, 180, y + 24);
  light.addColorStop(0, down ? '#dfbb81' : '#ffe6b8');
  light.addColorStop(1, down ? '#c79f66' : '#e9c181');
  c.fillStyle = light;
  c.fill();
  if (icon) { play(c, 180 - text.length * 9 - 8, y, DARK); }
  label(c, text, icon ? 191 : 180, y + 0.5, 19, DARK, true);
}

function pageDots(c: Ink, count: number, selected: number, y: number, gap: number): void {
  let x = 180 - (count - 1) * gap / 2 - 5;
  for (let i = 0; i < count; i++) {
    if (i === selected) {
      plate(c, x - 2.4, y - 2.4, 14.8, 4.8, 2.4, GOLD);
      x += 10;
    } else {
      disk(c, x, y, 2.4, '#78787c');
    }
    x += gap;
  }
}

function pauseIcon(c: Ink): void {
  disk(c, 247, 41, 17, 'rgba(46,47,50,0.92)');
  plate(c, 241.5, 34.5, 3.6, 13, 1.5, PAPER);
  plate(c, 248.9, 34.5, 3.6, 13, 1.5, PAPER);
}

function home(c: Ink, a: Arcade): void {
  plate(c, 132, 24, 96, 36, 18, a.pressed(180, 42, 104, 48) ? PANEL : 'rgba(10,11,14,0.76)');
  grid(c, 154, 42, GOLD);
  label(c, '游戏库', 192, 42, 16, PAPER, true);
  for (const dir of [-1, 1]) {
    const x = 180 + dir * 132;
    disk(c, x, 184, 19, a.pressed(x, 184, 60, 64) ? PANEL : 'rgba(8,8,11,0.66)');
    chevron(c, x, 184, dir, PAPER);
  }
  label(c, a.card.title, 180, 206, 35, PAPER, true);
  const best = a.data.best[a.selected];
  label(c, best > 0 ? recordText(a.selected, best) : a.card.subtitle, 180, 239, 16.5, MUTED);
  primary(c, a, '开玩', 284, 152, true);
  pageDots(c, LIBRARY.length, a.selected, 327, 11.5);
}

function library(c: Ink, a: Arcade, stamp: Stamp): void {
  chevron(c, 137, 42, -1, GOLD);
  label(c, '游戏库', 188, 42, 23, PAPER, true);
  const single = a.libraryStart + 1 === LIBRARY.length;
  for (let i = a.libraryStart; i < Math.min(a.libraryStart + 3, LIBRARY.length); i++) {
    const card = LIBRARY[i];
    const active = a.selected === i;
    const y = single ? 165 : 101 + (i - a.libraryStart) * 64;
    const h = single ? 186 : 58;
    const down = a.pressed(180, y, 252, h);
    const left = down ? 58 : 54;
    const width = 360 - 2 * left;
    c.save();
    pathRound(c, left, y - h / 2, width, h, 18);
    c.clip();
    c.fillStyle = active ? '#42372a' : '#222327';
    c.fillRect(left, y - h / 2, width, h);
    const size = single ? width : 106;
    stamp(c, new MaterialLayer(COVER[i], left, y - size * 0.5, size, size, 1));
    const fade = single ? c.createLinearGradient(0, y - 38, 0, y + 92) :
      c.createLinearGradient(left + 37, 0, left + 105, 0);
    fade.addColorStop(0, 'rgba(12,13,16,0)');
    fade.addColorStop(1, single ? '#101114' : active ? '#42372a' : '#222327');
    c.fillStyle = fade;
    c.fillRect(left, y - h / 2, width, h);
    c.restore();
    const textX = single ? 180 : 207;
    label(c, card.title, textX, single ? y + 38 : y - 9, single ? 24 : 18, active ? GOLD : PAPER, true);
    const caption = i === 6 ? '仓库拆包战' : card.subtitle;
    label(c, caption, textX, single ? y + 65 : y + 12, single ? 15 : 13, MUTED);
    if (!single) {
      if (active) { play(c, 282, y, GOLD); }
      else { chevron(c, 282, y, 1, '#b5b2ad'); }
    }
  }
  for (const dir of [-1, 1]) {
    const x = 180 + dir * 56;
    disk(c, x, 305, 22, a.pressed(x, 309, 84, 50) ? '#49494e' : PANEL);
    chevron(c, x, 305, dir, PAPER);
  }
  pageDots(c, Math.ceil(LIBRARY.length / 3), Math.floor(a.selected / 3), 305, 10);
}

function guide(c: Ink, a: Arcade): void {
  const card = a.card;
  label(c, card.title, 180, 68, 27, PAPER, true);
  label(c, '玩法', 180, 104, 16, GOLD, true);
  for (let i = 0; i < card.guide.length; i++) {
    label(c, card.guide[i], 180, 140 + i * 28, 16.5, i === 0 ? PAPER : MUTED, i === 0);
  }
  const first = (a.data.seen & (1 << a.selected)) === 0;
  primary(c, a, first ? '开始游戏' : '知道了', 281, 158, first);
}

function toggle(c: Ink, x: number, text: string, on: boolean): void {
  label(c, text, x - 16, 260, 16, PAPER);
  plate(c, x + 8, 250, 34, 20, 10, on ? GOLD : '#47484d');
  disk(c, x + (on ? 32 : 18), 260, 7, on ? DARK : PAPER);
}

function pause(c: Ink, a: Arcade): void {
  label(c, '已暂停', 180, 60, 30, PAPER, true);
  label(c, a.card.title, 180, 99, 17, MUTED);
  primary(c, a, '继续游戏', 151, 194, true);
  plate(c, 76, 182, 96, 42, 21, a.pressed(124, 203, 96, 46) ? '#414247' : PANEL);
  plate(c, 186, 182, 100, 42, 21, a.pressed(236, 203, 100, 46) ? '#414247' : PANEL);
  label(c, '玩法', 124, 203, 17, PAPER, true);
  grid(c, 205, 203, MUTED);
  label(c, '选游戏', 245, 203, 16, PAPER, true);
  toggle(c, 125, '声音', a.data.sound);
  toggle(c, 231, '振动', a.data.haptics);
  plate(c, 109, 287, 142, 40, 20, PANEL);
  for (let i = 0; i < 3; i++) {
    const h = 6 + i * 5;
    plate(c, 127 + i * 6, 315 - h, 3.6, h, 1.8, a.data.haptics && i <= a.data.hapticLevel ? GOLD : '#66666b');
  }
  label(c, '触感 · ' + FEEL_LEVELS[a.data.hapticLevel], 194, 307, 15, a.data.haptics ? PAPER : '#b8b4ad');
}

function finish(c: Ink, a: Arcade): void {
  label(c, a.card.title, 180, 66, 17, MUTED);
  label(c, a.scene.result, 180, 116, 31, PAPER, true);
  label(c, a.scene.summary, 180, 157, 18, PAPER);
  const best = a.data.best[a.selected];
  if (best > 0) {
    label(c, (a.newRecord ? '新纪录 · ' : '') + recordText(a.selected, best), 180, 189, 16, GOLD, true);
  }
  primary(c, a, '再玩一局', 239, 160, true);
  plate(c, 108, 269, 144, 42, 21, PANEL);
  label(c, '选游戏', 180, 290, 17, PAPER);
}

export function paintBase(c: Ink, a: Arcade, stamp: Stamp): void {
  if (a.screen === Screen.Play) {
    a.scene.base(c, stamp);
    return;
  }
  const shade = c.createLinearGradient(0, 0, 0, 360);
  if (a.screen === Screen.Home) {
    shade.addColorStop(0, 'rgba(4,5,8,0.4)');
    shade.addColorStop(0.23, 'rgba(4,5,8,0.02)');
    shade.addColorStop(0.39, 'rgba(4,5,8,0.04)');
    shade.addColorStop(0.57, 'rgba(6,7,10,0.78)');
    shade.addColorStop(0.74, '#0c0d10');
  } else if (a.screen === Screen.Library) {
    shade.addColorStop(0, '#1b1b1e');
    shade.addColorStop(0.6, '#101114');
  } else {
    shade.addColorStop(0, 'rgba(12,13,16,0.62)');
    shade.addColorStop(0.35, 'rgba(12,13,16,0.94)');
    shade.addColorStop(0.68, '#101114');
  }
  shade.addColorStop(1, '#08090a');
  c.fillStyle = shade;
  c.fillRect(0, 0, 360, 360);
}

export function paintFront(c: Ink, a: Arcade, stamp: Stamp): void {
  switch (a.screen) {
    case Screen.Home:
      home(c, a);
      break;
    case Screen.Library:
      library(c, a, stamp);
      break;
    case Screen.Guide:
      guide(c, a);
      break;
    case Screen.Pause:
      pause(c, a);
      break;
    case Screen.Finish:
      finish(c, a);
      break;
    case Screen.Play:
      a.scene.paint(c, stamp);
      a.scene.paintFx(c);
      if (!a.scene.drawsOwnHud) {
        label(c, a.card.title, 173, 35, 17, PAPER, true);
        label(c, a.scene.status(), 180, 65, 16, GOLD, true);
        label(c, a.scene.tip(), 180, 300, 15.5, PAPER);
      }
      pauseIcon(c);
      break;
  }
}
