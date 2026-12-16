'use strict';

// Rendering commands are replayed by Core Graphics. No DOM or network is used.
class WatchCanvas {
  constructor() { this.commands = []; }
  save() { this.commands.push(['save']); }
  restore() { this.commands.push(['restore']); }
  beginPath() { this.commands.push(['begin']); }
  closePath() { this.commands.push(['close']); }
  moveTo(x, y) { this.commands.push(['move', x, y]); }
  lineTo(x, y) { this.commands.push(['line', x, y]); }
  quadraticCurveTo(cx, cy, x, y) { this.commands.push(['quad', cx, cy, x, y]); }
  rect(x, y, w, h) { this.commands.push(['rect', x, y, w, h]); }
  arc(x, y, r, start, end, reverse = false) { this.commands.push(['arc', x, y, r, start, end, reverse]); }
  ellipse(x, y, rx, ry, angle) { this.commands.push(['ellipse', x, y, rx, ry, angle]); }
  translate(x, y) { this.commands.push(['translate', x, y]); }
  scale(x, y) { this.commands.push(['scale', x, y]); }
  rotate(angle) { this.commands.push(['rotate', angle]); }
  clip() { this.commands.push(['clip']); }
  fill() { this.commands.push(['fill']); }
  stroke() { this.commands.push(['stroke']); }
  fillRect(x, y, w, h) { this.commands.push(['fillRect', x, y, w, h]); }
  fillText(text, x, y) { this.commands.push(['text', String(text), x, y]); }
  setLineDash(dash) { this.commands.push(['dash', dash]); }
  createLinearGradient(...args) { return this.gradient('linear', args); }
  createRadialGradient(...args) { return this.gradient('radial', args); }
  gradient(type, args) {
    return { type, args, stops: [], addColorStop(at, color) { this.stops.push([at, color]); } };
  }
}
for (const key of ['fillStyle', 'strokeStyle', 'lineWidth', 'globalAlpha', 'font', 'textAlign', 'textBaseline']) {
  Object.defineProperty(WatchCanvas.prototype, key, {
    set(value) { this.commands.push([key, value]); }
  });
}

const { Arcade, Screen, LIBRARY, recordText } = include('/game/Arcade');
const { HarborView } = include('/graphics/HarborView');
const { TouchFeel } = include('/game/Feedback');
const app = new Arcade();
const harborView = new HarborView();
let lastBase = '';
let needsSave = false;
let boardZoomed = false;
let padAnchor = { x: 180, y: 240 };
app.save = () => { needsSave = true; };

function stamp(canvas, item) {
  canvas.commands.push(['image', item.surface, item.x, item.y, item.w, item.h,
    item.opacity, item.clip, item.sourceX, item.sourceWidth, item.sourceHeight]);
}

const crops = [
  [28, 97, 304, 166], [30, 60, 300, 228], [82, 87, 196, 185],
  [68, 78, 224, 201], [55, 105, 250, 145], [80, 84, 200, 201],
  [0, 40, 360, 260], [63, 64, 234, 229], [63, 64, 234, 229], [58, 84, 244, 197]
];

function nativeInput(message) {
  const scene = app.scene;
  if (app.screen !== Screen.Play) return;
  switch (message.type) {
    case 'down':
      boardZoomed = message.zoomed === true;
      scene.down(message.x, message.y);
      break;
    case 'move': scene.move(message.x, message.y); break;
    case 'up': scene.up(message.x, message.y); break;
    case 'cancel': scene.cancel(); break;
    case 'crown': scene.crown(Math.max(-180, Math.min(180, message.delta))); break;
    case 'commit': scene.down(215, 311); scene.up(215, 311); break;
    case 'undo': scene.down(118, 311); scene.up(118, 311); break;
    case 'walk': scene.down(82, 207); scene.up(82, 207); break;
    case 'reload': scene.reload(); break;
    case 'useBegin': scene.down(180, 246); break;
    case 'useEnd': scene.up(180, 246); break;
    case 'shoot': {
      const power = Math.max(0.08, Math.min(1, message.power));
      scene.down(180, 315);
      scene.move(180 - 4 - power * 66, 315);
      scene.up(180 - 4 - power * 66, 315);
      break;
    }
    case 'lookBegin': scene.down(220, 164); padAnchor = { x: 220, y: 164 }; break;
    case 'lookMove': scene.move(padAnchor.x + message.dx * 0.72, padAnchor.y + message.dy * 0.7); break;
    case 'lookEnd': scene.up(padAnchor.x + message.dx * 0.72, padAnchor.y + message.dy * 0.7); break;
    case 'walkBegin': scene.down(83, 257); padAnchor = { x: 83, y: 257 }; break;
    case 'walkMove': scene.move(83 + message.dx * 0.7, 257 + message.dy * 0.7); break;
    case 'walkEnd': scene.up(83 + message.dx * 0.7, 257 + message.dy * 0.7); break;
    case 'padBegin':
      padAnchor = app.selected === 2 ? { x: 180, y: 239 } : { x: 180, y: 230 };
      scene.down(padAnchor.x, padAnchor.y);
      break;
    case 'padMove': scene.move(padAnchor.x + message.dx, padAnchor.y + message.dy); break;
    case 'padEnd': scene.up(padAnchor.x + message.dx, padAnchor.y + message.dy); break;
  }
}

function restore(data) {
  if (!data || typeof data !== 'object') return;
  app.background();
  if (Number.isInteger(data.selected) && data.selected >= 0 && data.selected < 10) app.data.selected = data.selected;
  if (Array.isArray(data.best)) app.data.best = app.data.best.map((_, i) => Number.isFinite(data.best[i]) && data.best[i] >= 0 ? data.best[i] : 0);
  if (typeof data.haptics === 'boolean') app.data.haptics = data.haptics;
  if (typeof data.sound === 'boolean') app.data.sound = data.sound;
  if (Number.isInteger(data.hapticLevel)) app.data.hapticLevel = Math.max(0, Math.min(2, data.hapticLevel));
  app.start();
  app.background();
  app.screen = Screen.Home;
  lastBase = '';
}

globalThis.DialWatch = {
  dispatch(message) {
    switch (message.type) {
      case 'restore': restore(message.data); break;
      case 'open':
        if (!Number.isInteger(message.index) || message.index < 0 || message.index >= 10) throw Error('Unknown game');
        app.cancel(); app.data.selected = message.index;
        app.data.seen |= 1 << message.index; app.start(); needsSave = true; lastBase = '';
        break;
      case 'tick': app.tick(Math.max(0, Math.min(0.1, message.dt || 0))); break;
      case 'pause': if (app.screen === Screen.Play) app.back(); break;
      case 'resume': if (app.screen === Screen.Pause) app.back(); break;
      case 'background': app.background(); break;
      case 'replay': app.start(); lastBase = ''; break;
      case 'leave': app.background(); app.screen = Screen.Home; lastBase = ''; break;
      case 'settings':
        if (typeof message.sound === 'boolean') app.data.sound = message.sound;
        if (typeof message.haptics === 'boolean') app.data.haptics = message.haptics;
        if (Number.isInteger(message.level)) app.data.hapticLevel = Math.max(0, Math.min(2, message.level));
        needsSave = true; break;
      default: nativeInput(message);
    }
    const scene = app.scene;
    const board = app.selected === 7 || app.selected === 8;
    const state = {
      index: app.selected, screen: app.screen, title: app.card.title,
      status: scene.status(), tip: scene.tip(), live: app.live,
      result: scene.result, summary: scene.summary, newRecord: app.newRecord,
      selected: board ? scene.selected : -1,
      valid: board && scene.pendingEnd < 0 && scene.player === 1 && scene.legal.includes(scene.selected),
      coordinate: board && scene.selected >= 0 ? String.fromCharCode(65 + scene.selected % scene.n) + (Math.floor(scene.selected / scene.n) + 1) : '',
      canUndo: board && scene.history.length > 0 && scene.pendingEnd < 0,
      thinking: board && scene.player === 2, moving: !!scene.moving,
      ammo: scene.ammo || 0, health: scene.health || 0, autoWalk: !!scene.autoWalk,
      canUse: !!scene.canUse, useRatio: scene.useRatio || 0, reload: scene.reloading || 0,
      remaining: Math.ceil(scene.remaining || 0), wins: scene.wins || 0, losses: scene.losses || 0,
      haptics: app.data.haptics, sound: app.data.sound, level: app.data.hapticLevel,
      record: app.data.best[app.selected] ? recordText(app.selected, app.data.best[app.selected]) : '',
      crop: crops[app.selected]
    };
    const out = { state };
    if (app.screen === Screen.Play) {
      const base = new WatchCanvas();
      if (lastBase !== app.baseKey) {
        scene.base(base, stamp);
        out.base = base.commands;
        lastBase = app.baseKey;
      }
      const front = new WatchCanvas();
      if (app.selected === 6) harborView.draw(front, scene, stamp, false);
      else if (board) scene.paint(front, stamp, !boardZoomed);
      else scene.paint(front, stamp);
      scene.paintFx(front);
      out.front = front.commands;
    }
    out.pulse = app.takePulse();
    out.cue = app.takeCue();
    if (needsSave) { out.save = app.data; needsSave = false; }
    return out;
  }
};
