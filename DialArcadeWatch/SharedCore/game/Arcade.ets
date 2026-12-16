import { Pool } from './Pool';
import { Space } from './Space';
import { Hockey } from './Hockey';
import { Pinball } from './Pinball';
import { Golf } from './Golf';
import { Tiles } from './Tiles';
import { StoneTable } from './StoneTable';
import { Breakout } from './Breakout';
import { TouchPulse, TouchFeel } from './Feedback';
import { Harbor } from './Harbor';
import { Game, Cue } from './Game';
import { STEP, limit, length } from './Physics';

export class Cabinet {
  title: string;
  subtitle: string;
  accent: string;
  guide: string[];
  constructor(title: string, subtitle: string, accent: string, guide: string[]) {
    this.title = title;
    this.subtitle = subtitle;
    this.accent = accent;
    this.guide = guide;
  }
}
export const LIBRARY: Cabinet[] = [
  new Cabinet('绒面台球', '六球清台', '#e9ca91', [
    '用尽量少的杆数打进六颗彩球',
    '在任意空处反向拖动，松手出杆',
    '也可点位瞄准，拉底部蓄力',
    '转表冠微调方向，白球落袋罚一杆'
  ]),
  new Cabinet('碎星巡航', '三段小行星带', '#f0bc93', [
    '清空三段航线上的陨石',
    '按住开火，拖动时飞船随行',
    '大陨石会碎成两块',
    '避开碰撞，护盾共有三格'
  ]),
  new Cabinet('气垫对决', '五分制人机赛', '#c2dce1', [
    '将冰球击入上方球门',
    '按住屏幕任意位置，拖动球槌',
    '挥动越快，击出的球越快',
    '先得五分的一方获胜'
  ]),
  new Cabinet('黄铜弹珠', '三球挑战', '#e6bca0', [
    '三颗弹珠累计得分',
    '轻点屏幕，弹射第一颗球',
    '按住抬起双挡板，松手落下',
    '击中圆形撞柱，每次得五十分'
  ]),
  new Cabinet('袖珍果岭', '四洞推杆赛', '#d6dba4', [
    '用尽量少的杆数打完四洞',
    '反向拖动，松手推杆',
    '点位瞄准后，可拉底部蓄力',
    '沙坑会减速，箭头标出坡向'
  ]),
  new Cabinet('木盒 2048', '经典数字滑块', '#e4c799', [
    '用一只手指向上下左右滑动',
    '相同数字相碰，合成双倍数字',
    '合到 2048 获胜，满盘无路结束',
    '原作 Gabriele Cirulli'
  ]),
  new Cabinet('灰港行动', '第一人称 · 仓库拆包战', '#e9c78e', [
    '左摇杆移动，点「前进」持续走',
    '右侧滑动转向，点射或按住连发',
    '点余弹换弹，靠近包点按住拆包',
    '先赢两回合，表冠可微调方向'
  ]),
  new Cabinet('枫木五子棋', '十一道棋盘 · 黑先', '#efd2a0', [
    '你执黑，横竖或斜向连五子获胜', '点选后慢拖，看放大窗微调',
    '松手只预选，点「落子」确认', '表冠逐格选点，落子后可悔棋'
  ]),
  new Cabinet('翻面黑白棋', '八乘八 · 翻子对弈', '#b5d8c8', [
    '你执黑，夹住的白子会翻成黑子', '亮点可落子，慢拖看放大窗',
    '无棋可下时自动让对方继续', '双方都无路时，棋子多的一方赢'
  ]),
  new Cabinet('珐琅打砖块', '三座砖阵 · 三颗球', '#ecc38a', [
    '左右拖动托板，轻点发球', '碰到托板边缘，球会向侧面弹开',
    '表冠也能移动托板接球', '三颗球打穿三座砖阵即获胜'
  ])
];

export enum Screen {
  Home,
  Guide,
  Play,
  Pause,
  Finish,
  Library
}
export class Records {
  selected: number = 0;
  seen: number = 0;
  sound: boolean = true;
  haptics: boolean = true;
  hapticLevel: number = 1;
  best: number[] = new Array<number>(LIBRARY.length).fill(0);
}
function makeGame(index: number): Game {
  switch (index) {
    case 1:
      return new Space();
    case 2:
      return new Hockey();
    case 3:
      return new Pinball();
    case 4:
      return new Golf();
    case 5:
      return new Tiles();
    case 6:
      return new Harbor();
    case 7:
      return new StoneTable(false);
    case 8:
      return new StoneTable(true);
    case 9:
      return new Breakout();
    default:
      return new Pool();
  }
}
export function recordText(index: number, score: number): string {
  if (index === 0 || index === 4) {
    return '最少 ' + score + ' 杆';
  }
  if (index === 7) { return '最快 ' + score + ' 手获胜'; }
  if (index === 8) { return '最多 ' + score + ' 颗黑子'; }
  if (index === 2) {
    return '最佳净胜 ' + score + ' 球';
  }
  return '最高 ' + score + ' 分';
}
function inside(x: number, y: number, cx: number, cy: number, w: number, h: number): boolean {
  return Math.abs(x - cx) <= w / 2 && Math.abs(y - cy) <= h / 2;
}
export class Arcade {
  data: Records = new Records();
  screen: Screen = Screen.Home;
  scene: Game = new Pool();
  save: () => void = () => {};
  private touching: boolean = false;
  private uiTouch: boolean = false;
  private fromPause: boolean = false;
  private sx: number = 0;
  private sy: number = 0;
  private banked: number = 0;
  private crownSum: number = 0;
  feedback: Cue = Cue.Quiet;
  newRecord: boolean = false;
  get selected(): number {
    return this.data.selected;
  }
  get card(): Cabinet {
    return LIBRARY[this.selected];
  }
  get libraryStart(): number {
    return Math.floor(this.selected / 3) * 3;
  }
  pressed(x: number, y: number, w: number, h: number): boolean {
    return this.touching && this.uiTouch && inside(this.sx, this.sy, x, y, w, h);
  }
  private turnPage(direction: number): void {
    const pages = Math.ceil(LIBRARY.length / 3);
    const page = Math.floor(this.selected / 3);
    this.data.selected = ((page + direction + pages) % pages) * 3;
    this.save();
    this.feedback = Cue.Tap;
  }
  get baseKey(): string {
    return this.screen + '-' + this.selected + '-' + this.scene.revision;
  }
  get live(): boolean {
    return this.screen === Screen.Play && this.scene.awake();
  }
  private select(delta: number): void {
    const n = LIBRARY.length;
    this.data.selected = (this.selected + delta + n) % n;
    this.save();
    this.feedback = Cue.Tap;
  }
  openCabinet(index: number): void {
    if (this.screen !== Screen.Library || index < 0 || index >= LIBRARY.length) { return; }
    this.data.selected = index;
    this.save();
    this.start();
  }
  start(): void {
    this.scene = makeGame(this.selected);
    this.banked = 0;
    this.newRecord = false;
    this.fromPause = false;
    this.screen = (this.data.seen & (1 << this.selected)) === 0 ? Screen.Guide : Screen.Play;
    this.feedback = Cue.Tap;
  }
  private acceptGuide(): void {
    if (this.fromPause) {
      this.fromPause = false;
      this.screen = Screen.Pause;
    } else {
      this.data.seen |= 1 << this.selected;
      this.screen = Screen.Play;
      this.banked = 0;
      this.save();
    }
    this.feedback = Cue.Tap;
  }
  private freeze(): void {
    this.scene.cancel();
    this.banked = 0;
    this.screen = Screen.Pause;
    this.touching = false;
  }
  background(): void {
    this.cancel();
    if (this.screen === Screen.Play) {
      this.freeze();
    }
    this.feedback = Cue.Quiet;
    this.scene.pulse = new TouchPulse();
    this.scene.cue = Cue.Quiet;
  }
  back(): boolean {
    this.cancel();
    if (this.screen === Screen.Home) {
      return false;
    }
    if (this.screen === Screen.Play) {
      this.freeze();
    } else if (this.screen === Screen.Pause) {
      this.screen = Screen.Play;
      this.banked = 0;
    } else if (this.screen === Screen.Guide && this.fromPause) {
      this.fromPause = false;
      this.screen = Screen.Pause;
    } else {
      this.screen = Screen.Home;
    }
    return true;
  }
  crown(degree: number): void {
    if (this.screen === Screen.Home || this.screen === Screen.Library) {
      this.crownSum += degree;
      if (Math.abs(this.crownSum) >= 13) {
        const sign = this.crownSum > 0 ? 1 : -1;
        this.crownSum = 0;
        this.select(sign);
      }
    } else if (this.screen === Screen.Play) {
      this.scene.crown(degree);
    }
  }
  resetCrown(): void {
    this.crownSum = 0;
  }
  down(x: number, y: number): void {
    if (this.touching || length(x - 180, y - 180) > 179) {
      return;
    }
    this.touching = true;
    this.sx = x;
    this.sy = y;
    this.uiTouch = this.screen !== Screen.Play || inside(x, y, 247, 41, 48, 47);
    if (!this.uiTouch) {
      this.scene.down(x, y);
    }
  }
  move(x: number, y: number): void {
    if (this.touching && !this.uiTouch && this.screen === Screen.Play) {
      this.scene.move(x, y);
    }
  }
  cancel(): void {
    if (this.screen === Screen.Play) {
      this.scene.cancel();
    }
    this.touching = false;
  }
  up(x: number, y: number): void {
    if (!this.touching) {
      return;
    }
    this.touching = false;
    const dx = x - this.sx;
    const dy = y - this.sy;
    if (this.screen === Screen.Play) {
      if (!this.uiTouch) {
        this.scene.up(x, y);
      } else if (length(dx, dy) < 18 && inside(x, y, 247, 41, 48, 47)) {
        this.freeze();
        this.feedback = Cue.Tap;
      }
      return;
    }
    if (this.screen === Screen.Library) {
      if (Math.abs(dy) >= 35 && Math.abs(dy) > Math.abs(dx) * 1.2) {
        this.turnPage(dy < 0 ? 1 : -1);
        return;
      }
      if (length(dx, dy) > 17) { return; }
      const row = Math.round((y - 101) / 64);
      if (this.libraryStart + 1 === LIBRARY.length && inside(x, y, 180, 165, 252, 186)) {
        this.openCabinet(this.libraryStart);
      } else if (row >= 0 && row < 3 && inside(x, y, 180, 101 + row * 64, 252, 60)
        && inside(this.sx, this.sy, 180, 101 + row * 64, 252, 60)) {
        this.openCabinet(this.libraryStart + row);
      } else if (inside(x, y, 124, 305, 84, 54) || inside(x, y, 236, 305, 84, 54)) {
        this.turnPage(x < 180 ? -1 : 1);
      } else if (inside(x, y, 180, 42, 110, 50)) {
        this.screen = Screen.Home;
        this.feedback = Cue.Tap;
      }
      return;
    }
    if (this.screen === Screen.Home && Math.abs(dx) > 30 && Math.abs(dx) > Math.abs(dy) * 1.2) {
      this.select(dx < 0 ? 1 : -1);
      return;
    }
    if (length(dx, dy) > 17) {
      return;
    }
    if (this.screen === Screen.Home) {
      if (inside(x, y, 180, 42, 104, 48)) {
        this.screen = Screen.Library;
        this.feedback = Cue.Tap;
      } else if (inside(x, y, 48, 184, 59, 63)) {
        this.select(-1);
      } else if (inside(x, y, 312, 184, 59, 63)) {
        this.select(1);
      } else if (inside(x, y, 180, 284, 164, 59)) {
        this.start();
      }
    } else if (this.screen === Screen.Guide) {
      if (inside(x, y, 180, 281, 159, 54)) {
        this.acceptGuide();
      }
    } else if (this.screen === Screen.Pause) {
      if (inside(x, y, 180, 151, 196, 50)) {
        this.screen = Screen.Play;
        this.banked = 0;
      } else if (inside(x, y, 124, 203, 100, 48)) {
        this.fromPause = true;
        this.screen = Screen.Guide;
      } else if (inside(x, y, 236, 203, 104, 48)) {
        this.screen = Screen.Home;
      } else if (inside(x, y, 125, 260, 100, 48)) {
        this.data.sound = !this.data.sound;
        this.save();
      } else if (inside(x, y, 180, 307, 146, 44)) {
        this.data.haptics = true;
        this.data.hapticLevel = (this.data.hapticLevel + 1) % 3;
        this.scene.pulse.offer(TouchFeel.Confirm, 0.8);
        this.save();
      } else if (inside(x, y, 231, 260, 100, 48)) {
        this.data.haptics = !this.data.haptics;
        this.save();
      }
      this.feedback = Cue.Tap;
    } else if (this.screen === Screen.Finish) {
      if (inside(x, y, 180, 239, 161, 52)) {
        this.start();
      } else if (inside(x, y, 180, 290, 145, 44)) {
        this.screen = Screen.Home;
      }
    }
  }
  tick(elapsed: number): void {
    if (this.screen !== Screen.Play) {
      return;
    }
    this.banked += limit(elapsed, 0, 0.1);
    while (this.banked + 1e-10 >= STEP && this.screen === Screen.Play) {
      this.banked -= STEP;
      this.scene.step(STEP);
      this.scene.tickFx(STEP);
      if (this.scene.result.length > 0) {
        const value = this.scene.record;
        const old = this.data.best[this.selected];
        if (
          this.scene.eligible &&
          (old === 0 || (this.selected === 0 || this.selected === 4 || this.selected === 7 ? value < old : value > old))
        ) {
          this.data.best[this.selected] = value;
          this.newRecord = true;
          this.save();
        }
        this.screen = Screen.Finish;
        this.touching = false;
        this.scene.cancel();
        this.banked = 0;
      }
    }
  }
  takePulse(): TouchPulse {
    const p = this.scene.pulse;
    if (this.feedback === Cue.Tap) { p.offer(TouchFeel.Tick, 0.64); }
    if (p.kind !== TouchFeel.Silent) { this.scene.pulse = new TouchPulse(); }
    return p;
  }
  takeCue(): Cue {
    const cue = Math.max(this.feedback, this.scene.cue);
    this.feedback = Cue.Quiet;
    this.scene.cue = Cue.Quiet;
    return cue;
  }
}
