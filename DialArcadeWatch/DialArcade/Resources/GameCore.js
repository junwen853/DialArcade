const factories={"/game/Arcade":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Arcade = exports.recordText = exports.Records = exports.Screen = exports.LIBRARY = exports.Cabinet = void 0;
const Pool_1 = require("./Pool");
const Space_1 = require("./Space");
const Hockey_1 = require("./Hockey");
const Pinball_1 = require("./Pinball");
const Golf_1 = require("./Golf");
const Tiles_1 = require("./Tiles");
const StoneTable_1 = require("./StoneTable");
const Breakout_1 = require("./Breakout");
const Feedback_1 = require("./Feedback");
const Harbor_1 = require("./Harbor");
const Game_1 = require("./Game");
const Physics_1 = require("./Physics");
class Cabinet {
    constructor(title, subtitle, accent, guide) {
        this.title = title;
        this.subtitle = subtitle;
        this.accent = accent;
        this.guide = guide;
    }
}
exports.Cabinet = Cabinet;
exports.LIBRARY = [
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
var Screen;
(function (Screen) {
    Screen[Screen["Home"] = 0] = "Home";
    Screen[Screen["Guide"] = 1] = "Guide";
    Screen[Screen["Play"] = 2] = "Play";
    Screen[Screen["Pause"] = 3] = "Pause";
    Screen[Screen["Finish"] = 4] = "Finish";
    Screen[Screen["Library"] = 5] = "Library";
})(Screen = exports.Screen || (exports.Screen = {}));
class Records {
    constructor() {
        this.selected = 0;
        this.seen = 0;
        this.sound = true;
        this.haptics = true;
        this.hapticLevel = 1;
        this.best = new Array(exports.LIBRARY.length).fill(0);
    }
}
exports.Records = Records;
function makeGame(index) {
    switch (index) {
        case 1:
            return new Space_1.Space();
        case 2:
            return new Hockey_1.Hockey();
        case 3:
            return new Pinball_1.Pinball();
        case 4:
            return new Golf_1.Golf();
        case 5:
            return new Tiles_1.Tiles();
        case 6:
            return new Harbor_1.Harbor();
        case 7:
            return new StoneTable_1.StoneTable(false);
        case 8:
            return new StoneTable_1.StoneTable(true);
        case 9:
            return new Breakout_1.Breakout();
        default:
            return new Pool_1.Pool();
    }
}
function recordText(index, score) {
    if (index === 0 || index === 4) {
        return '最少 ' + score + ' 杆';
    }
    if (index === 7) {
        return '最快 ' + score + ' 手获胜';
    }
    if (index === 8) {
        return '最多 ' + score + ' 颗黑子';
    }
    if (index === 2) {
        return '最佳净胜 ' + score + ' 球';
    }
    return '最高 ' + score + ' 分';
}
exports.recordText = recordText;
function inside(x, y, cx, cy, w, h) {
    return Math.abs(x - cx) <= w / 2 && Math.abs(y - cy) <= h / 2;
}
class Arcade {
    constructor() {
        this.data = new Records();
        this.screen = Screen.Home;
        this.scene = new Pool_1.Pool();
        this.save = () => { };
        this.touching = false;
        this.uiTouch = false;
        this.fromPause = false;
        this.sx = 0;
        this.sy = 0;
        this.banked = 0;
        this.crownSum = 0;
        this.feedback = Game_1.Cue.Quiet;
        this.newRecord = false;
    }
    get selected() {
        return this.data.selected;
    }
    get card() {
        return exports.LIBRARY[this.selected];
    }
    get libraryStart() {
        return Math.floor(this.selected / 3) * 3;
    }
    pressed(x, y, w, h) {
        return this.touching && this.uiTouch && inside(this.sx, this.sy, x, y, w, h);
    }
    turnPage(direction) {
        const pages = Math.ceil(exports.LIBRARY.length / 3);
        const page = Math.floor(this.selected / 3);
        this.data.selected = ((page + direction + pages) % pages) * 3;
        this.save();
        this.feedback = Game_1.Cue.Tap;
    }
    get baseKey() {
        return this.screen + '-' + this.selected + '-' + this.scene.revision;
    }
    get live() {
        return this.screen === Screen.Play && this.scene.awake();
    }
    select(delta) {
        const n = exports.LIBRARY.length;
        this.data.selected = (this.selected + delta + n) % n;
        this.save();
        this.feedback = Game_1.Cue.Tap;
    }
    openCabinet(index) {
        if (this.screen !== Screen.Library || index < 0 || index >= exports.LIBRARY.length) {
            return;
        }
        this.data.selected = index;
        this.save();
        this.start();
    }
    start() {
        this.scene = makeGame(this.selected);
        this.banked = 0;
        this.newRecord = false;
        this.fromPause = false;
        this.screen = (this.data.seen & (1 << this.selected)) === 0 ? Screen.Guide : Screen.Play;
        this.feedback = Game_1.Cue.Tap;
    }
    acceptGuide() {
        if (this.fromPause) {
            this.fromPause = false;
            this.screen = Screen.Pause;
        }
        else {
            this.data.seen |= 1 << this.selected;
            this.screen = Screen.Play;
            this.banked = 0;
            this.save();
        }
        this.feedback = Game_1.Cue.Tap;
    }
    freeze() {
        this.scene.cancel();
        this.banked = 0;
        this.screen = Screen.Pause;
        this.touching = false;
    }
    background() {
        this.cancel();
        if (this.screen === Screen.Play) {
            this.freeze();
        }
        this.feedback = Game_1.Cue.Quiet;
        this.scene.pulse = new Feedback_1.TouchPulse();
        this.scene.cue = Game_1.Cue.Quiet;
    }
    back() {
        this.cancel();
        if (this.screen === Screen.Home) {
            return false;
        }
        if (this.screen === Screen.Play) {
            this.freeze();
        }
        else if (this.screen === Screen.Pause) {
            this.screen = Screen.Play;
            this.banked = 0;
        }
        else if (this.screen === Screen.Guide && this.fromPause) {
            this.fromPause = false;
            this.screen = Screen.Pause;
        }
        else {
            this.screen = Screen.Home;
        }
        return true;
    }
    crown(degree) {
        if (this.screen === Screen.Home || this.screen === Screen.Library) {
            this.crownSum += degree;
            if (Math.abs(this.crownSum) >= 13) {
                const sign = this.crownSum > 0 ? 1 : -1;
                this.crownSum = 0;
                this.select(sign);
            }
        }
        else if (this.screen === Screen.Play) {
            this.scene.crown(degree);
        }
    }
    resetCrown() {
        this.crownSum = 0;
    }
    down(x, y) {
        if (this.touching || (0, Physics_1.length)(x - 180, y - 180) > 179) {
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
    move(x, y) {
        if (this.touching && !this.uiTouch && this.screen === Screen.Play) {
            this.scene.move(x, y);
        }
    }
    cancel() {
        if (this.screen === Screen.Play) {
            this.scene.cancel();
        }
        this.touching = false;
    }
    up(x, y) {
        if (!this.touching) {
            return;
        }
        this.touching = false;
        const dx = x - this.sx;
        const dy = y - this.sy;
        if (this.screen === Screen.Play) {
            if (!this.uiTouch) {
                this.scene.up(x, y);
            }
            else if ((0, Physics_1.length)(dx, dy) < 18 && inside(x, y, 247, 41, 48, 47)) {
                this.freeze();
                this.feedback = Game_1.Cue.Tap;
            }
            return;
        }
        if (this.screen === Screen.Library) {
            if (Math.abs(dy) >= 35 && Math.abs(dy) > Math.abs(dx) * 1.2) {
                this.turnPage(dy < 0 ? 1 : -1);
                return;
            }
            if ((0, Physics_1.length)(dx, dy) > 17) {
                return;
            }
            const row = Math.round((y - 101) / 64);
            if (this.libraryStart + 1 === exports.LIBRARY.length && inside(x, y, 180, 165, 252, 186)) {
                this.openCabinet(this.libraryStart);
            }
            else if (row >= 0 && row < 3 && inside(x, y, 180, 101 + row * 64, 252, 60)
                && inside(this.sx, this.sy, 180, 101 + row * 64, 252, 60)) {
                this.openCabinet(this.libraryStart + row);
            }
            else if (inside(x, y, 124, 305, 84, 54) || inside(x, y, 236, 305, 84, 54)) {
                this.turnPage(x < 180 ? -1 : 1);
            }
            else if (inside(x, y, 180, 42, 110, 50)) {
                this.screen = Screen.Home;
                this.feedback = Game_1.Cue.Tap;
            }
            return;
        }
        if (this.screen === Screen.Home && Math.abs(dx) > 30 && Math.abs(dx) > Math.abs(dy) * 1.2) {
            this.select(dx < 0 ? 1 : -1);
            return;
        }
        if ((0, Physics_1.length)(dx, dy) > 17) {
            return;
        }
        if (this.screen === Screen.Home) {
            if (inside(x, y, 180, 42, 104, 48)) {
                this.screen = Screen.Library;
                this.feedback = Game_1.Cue.Tap;
            }
            else if (inside(x, y, 48, 184, 59, 63)) {
                this.select(-1);
            }
            else if (inside(x, y, 312, 184, 59, 63)) {
                this.select(1);
            }
            else if (inside(x, y, 180, 284, 164, 59)) {
                this.start();
            }
        }
        else if (this.screen === Screen.Guide) {
            if (inside(x, y, 180, 281, 159, 54)) {
                this.acceptGuide();
            }
        }
        else if (this.screen === Screen.Pause) {
            if (inside(x, y, 180, 151, 196, 50)) {
                this.screen = Screen.Play;
                this.banked = 0;
            }
            else if (inside(x, y, 124, 203, 100, 48)) {
                this.fromPause = true;
                this.screen = Screen.Guide;
            }
            else if (inside(x, y, 236, 203, 104, 48)) {
                this.screen = Screen.Home;
            }
            else if (inside(x, y, 125, 260, 100, 48)) {
                this.data.sound = !this.data.sound;
                this.save();
            }
            else if (inside(x, y, 180, 307, 146, 44)) {
                this.data.haptics = true;
                this.data.hapticLevel = (this.data.hapticLevel + 1) % 3;
                this.scene.pulse.offer(Feedback_1.TouchFeel.Confirm, 0.8);
                this.save();
            }
            else if (inside(x, y, 231, 260, 100, 48)) {
                this.data.haptics = !this.data.haptics;
                this.save();
            }
            this.feedback = Game_1.Cue.Tap;
        }
        else if (this.screen === Screen.Finish) {
            if (inside(x, y, 180, 239, 161, 52)) {
                this.start();
            }
            else if (inside(x, y, 180, 290, 145, 44)) {
                this.screen = Screen.Home;
            }
        }
    }
    tick(elapsed) {
        if (this.screen !== Screen.Play) {
            return;
        }
        this.banked += (0, Physics_1.limit)(elapsed, 0, 0.1);
        while (this.banked + 1e-10 >= Physics_1.STEP && this.screen === Screen.Play) {
            this.banked -= Physics_1.STEP;
            this.scene.step(Physics_1.STEP);
            this.scene.tickFx(Physics_1.STEP);
            if (this.scene.result.length > 0) {
                const value = this.scene.record;
                const old = this.data.best[this.selected];
                if (this.scene.eligible &&
                    (old === 0 || (this.selected === 0 || this.selected === 4 || this.selected === 7 ? value < old : value > old))) {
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
    takePulse() {
        const p = this.scene.pulse;
        if (this.feedback === Game_1.Cue.Tap) {
            p.offer(Feedback_1.TouchFeel.Tick, 0.64);
        }
        if (p.kind !== Feedback_1.TouchFeel.Silent) {
            this.scene.pulse = new Feedback_1.TouchPulse();
        }
        return p;
    }
    takeCue() {
        const cue = Math.max(this.feedback, this.scene.cue);
        this.feedback = Game_1.Cue.Quiet;
        this.scene.cue = Game_1.Cue.Quiet;
        return cue;
    }
}
exports.Arcade = Arcade;

},
"/game/BoardRules":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.chooseWhite = exports.fiveLine = exports.choices = exports.captures = void 0;
// 0 empty, 1 black, 2 white. Intersections in gomoku, cells in reversi.
const THREATS = [0, 1, 15, 165, 3600, 1100000];
const DX = [1, 0, 1, 1, -1, 0, -1, -1];
const DY = [0, 1, 1, -1, 0, -1, -1, 1];
function inside(n, x, y) {
    return x >= 0 && y >= 0 && x < n && y < n;
}
function captures(board, n, at, who) {
    const take = [];
    if (at < 0 || at >= board.length || board[at] !== 0) {
        return take;
    }
    for (let dir = 0; dir < 8; dir++) {
        const start = take.length;
        let x = (at % n) + DX[dir];
        let y = Math.floor(at / n) + DY[dir];
        while (inside(n, x, y) && board[y * n + x] === 3 - who) {
            take.push(y * n + x);
            x += DX[dir];
            y += DY[dir];
        }
        if (!inside(n, x, y) || board[y * n + x] !== who) {
            take.length = start;
        }
    }
    return take;
}
exports.captures = captures;
function choices(board, n, who, reversi) {
    const moves = [];
    for (let i = 0; i < board.length; i++) {
        if (board[i] === 0 && (!reversi || captures(board, n, i, who).length > 0)) {
            moves.push(i);
        }
    }
    return moves;
}
exports.choices = choices;
function fiveLine(board, n, at, who) {
    for (let d = 0; d < 4; d++) {
        const line = [at];
        for (let sign = -1; sign <= 1; sign += 2) {
            let x = (at % n) + sign * DX[d];
            let y = Math.floor(at / n) + sign * DY[d];
            while (inside(n, x, y) && board[y * n + x] === who) {
                if (sign < 0) {
                    line.unshift(y * n + x);
                }
                else {
                    line.push(y * n + x);
                }
                x += sign * DX[d];
                y += sign * DY[d];
            }
        }
        if (line.length >= 5) {
            return line;
        }
    }
    return [];
}
exports.fiveLine = fiveLine;
function threat(board, n, at, who) {
    let value = 0;
    for (let d = 0; d < 4; d++) {
        let run = 1;
        let open = 0;
        for (let sign = -1; sign <= 1; sign += 2) {
            let x = (at % n) + sign * DX[d];
            let y = Math.floor(at / n) + sign * DY[d];
            while (inside(n, x, y) && board[y * n + x] === who) {
                run++;
                x += sign * DX[d];
                y += sign * DY[d];
            }
            if (inside(n, x, y) && board[y * n + x] === 0) {
                open++;
            }
        }
        if (run >= 5) {
            return THREATS[5];
        }
        if (open > 0) {
            value += THREATS[run] * (open === 2 ? 3 : 1);
        }
    }
    return value;
}
function reversiWeight(n, cell, board) {
    const x = cell % n, y = Math.floor(cell / n);
    const edgeX = Math.min(x, n - 1 - x), edgeY = Math.min(y, n - 1 - y);
    if (edgeX === 0 && edgeY === 0) {
        return 180;
    }
    if (edgeX <= 1 && edgeY <= 1) {
        const corner = (y < n / 2 ? 0 : n - 1) * n + (x < n / 2 ? 0 : n - 1);
        if (board[corner] === 0) {
            return edgeX === 1 && edgeY === 1 ? -85 : -42;
        }
    }
    return edgeX === 0 || edgeY === 0 ? 17 : 2;
}
function chooseWhite(board, n, moves, reversi) {
    let best = -Infinity, chosen = -1;
    for (const cell of moves) {
        let value = 0;
        if (reversi) {
            const copy = board.slice();
            const flipped = captures(board, n, cell, 2);
            copy[cell] = 2;
            for (const f of flipped) {
                copy[f] = 2;
            }
            const reply = choices(copy, n, 1, true);
            let counter = -18;
            for (const other of reply) {
                counter = Math.max(counter, reversiWeight(n, other, copy) + captures(copy, n, other, 1).length);
            }
            value =
                reversiWeight(n, cell, board) +
                    flipped.length * (moves.length > 3 ? 0.8 : 2) -
                    counter * 0.7 -
                    reply.length * 2;
        }
        else {
            const attack = threat(board, n, cell, 2);
            const block = threat(board, n, cell, 1);
            const center = (n - 1) / 2;
            value =
                attack +
                    block * 0.9 -
                    0.1 * (Math.abs((cell % n) - center) + Math.abs(Math.floor(cell / n) - center));
        }
        if (value > best) {
            chosen = cell;
            best = value;
        }
    }
    return chosen;
}
exports.chooseWhite = chooseWhite;

},
"/game/Breakout":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Breakout = void 0;
const Game_1 = require("./Game");
const Physics_1 = require("./Physics");
const Ink_1 = require("../graphics/Ink");
const X0 = 65;
const X1 = 295;
const TOP = 92;
const BAT_Y = 258;
const COLORS = ['#a9514d', '#d59c50', '#488e88', '#637fa1', '#ba7955'];
class Brick {
    constructor(x, y, row) {
        this.live = true;
        this.x = x;
        this.y = y;
        this.row = row;
    }
}
class Breakout extends Game_1.Game {
    constructor() {
        super();
        this.level = 1;
        this.lives = 3;
        this.score = 0;
        this.ready = true;
        this.paddle = 180;
        this.ball = new Physics_1.Disk(180, 248, 4.4);
        this.bricks = [];
        this.remaining = 0;
        this.target = 180;
        this.speedX = 0;
        this.anchor = 0;
        this.origin = 0;
        this.dragged = false;
        this.holding = false;
        this.delay = 0;
        this.walls = [
            new Physics_1.Rail(X0, TOP, X0, 278),
            new Physics_1.Rail(X1, 278, X1, TOP),
            new Physics_1.Rail(X1, TOP, X0, TOP)
        ];
        this.bat = new Physics_1.Rail(0, BAT_Y, 1, BAT_Y, 3.1);
        this.enamel = new Ink_1.MaterialLayer(Ink_1.Surface.Metal, 65, 92, 230, 183, 0.16);
        this.layout();
    }
    layout() {
        this.bricks = [];
        const rows = this.level === 1 ? 3 : this.level === 2 ? 4 : 5;
        for (let row = 0; row < rows; row++) {
            for (let col = 0; col < 7; col++) {
                if (this.level === 2 && (row + col) % 5 === 0) {
                    continue;
                }
                if (this.level === 3 && Math.abs(3 - col) + row > 6) {
                    continue;
                }
                this.bricks.push(new Brick(72 + col * 31.2, 106 + row * 14.5, row));
            }
        }
        this.remaining = this.bricks.length;
        this.serve();
    }
    serve() {
        this.ready = true;
        this.ball.place(this.paddle, BAT_Y - 9);
    }
    status() {
        return '第 ' + this.level + ' 关    ' + this.score + ' 分    余球 ' + this.lives;
    }
    tip() {
        return this.delay > 0 ? '砖阵已清空' : this.ready ? '轻点发球，左右拖动接球' : '左右拖动托板';
    }
    awake() {
        return (this.result.length === 0 &&
            (!this.ready ||
                this.holding ||
                this.delay > 0 ||
                Math.abs(this.target - this.paddle) > 0.15 ||
                this.ripples.length > 0));
    }
    down(x, y) {
        this.anchor = x;
        this.origin = this.paddle;
        this.dragged = false;
        this.holding = true;
    }
    move(x, y) {
        if (!this.holding) {
            return;
        }
        if (Math.abs(x - this.anchor) > 4) {
            this.dragged = true;
        }
        this.target = (0, Physics_1.limit)(this.origin + (x - this.anchor) * 1.23, X0 + 22, X1 - 22);
    }
    up(x, y) {
        if (!this.holding) {
            return;
        }
        this.move(x, y);
        this.holding = false;
        if (!this.dragged && this.ready && this.delay === 0) {
            this.ready = false;
            this.ball.vx = this.paddle > 180 ? -63 : 63;
            this.ball.vy = -(166 + this.level * 9);
            this.signal(Game_1.Cue.Flip, 0.66);
        }
    }
    cancel() {
        this.holding = false;
        this.target = this.paddle;
    }
    crown(degrees) {
        this.target = (0, Physics_1.limit)(this.target + degrees * 0.88, X0 + 22, X1 - 22);
    }
    hitBrick(b) {
        const ball = this.ball;
        const dx = ball.x - (0, Physics_1.limit)(ball.x, b.x, b.x + 28), dy = ball.y - (0, Physics_1.limit)(ball.y, b.y, b.y + 11);
        const dd = dx * dx + dy * dy;
        if (dd >= ball.r * ball.r) {
            return false;
        }
        const d = Math.sqrt(dd);
        let nx = 0, ny = 0;
        if (d > 0.0001) {
            nx = dx / d;
            ny = dy / d;
        }
        else if (Math.abs(ball.vx) > Math.abs(ball.vy)) {
            nx = ball.vx > 0 ? -1 : 1;
        }
        else {
            ny = ball.vy > 0 ? -1 : 1;
        }
        const normal = ball.vx * nx + ball.vy * ny;
        if (normal >= 0) {
            return false;
        }
        ball.x += nx * (ball.r - d);
        ball.y += ny * (ball.r - d);
        ball.vx -= 2 * normal * nx;
        ball.vy -= 2 * normal * ny;
        b.live = false;
        this.remaining--;
        this.score += 10 * this.level;
        this.burst(b.x + 14, b.y + 5, COLORS[b.row], 0.65);
        this.signal(Game_1.Cue.Hit, Math.min(1, -normal / 235));
        const speed = ball.speed;
        const next = Math.min(273, speed + 2.3);
        ball.vx *= next / speed;
        ball.vy *= next / speed;
        if (Math.abs(ball.vy) < 42) {
            ball.vy = ball.vy >= 0 ? 42 : -42;
        }
        return true;
    }
    finish(won) {
        this.result = won ? '三阵全破' : '本台结算';
        this.summary = '第 ' + this.level + ' 关  ·  ' + this.score + ' 分';
        this.record = this.score;
        this.eligible = this.score > 0;
        this.signal(won ? Game_1.Cue.Win : Game_1.Cue.Miss);
    }
    step(dt) {
        if (this.result.length > 0) {
            return;
        }
        this.speedX = (0, Physics_1.limit)((this.target - this.paddle) * 25, -480, 480);
        this.paddle += this.speedX * dt;
        if (Math.abs(this.target - this.paddle) < 0.15) {
            this.paddle = this.target;
        }
        if (this.delay > 0) {
            this.delay = Math.max(0, this.delay - dt);
            if (this.delay === 0) {
                this.level++;
                this.layout();
            }
            return;
        }
        const ball = this.ball;
        if (this.ready) {
            ball.place(this.paddle, BAT_Y - 9);
            return;
        }
        ball.advance(dt);
        for (const w of this.walls) {
            const hit = (0, Physics_1.bank)(ball, w, 1);
            if (hit > 15) {
                this.signal(Game_1.Cue.Tap, Math.min(1, hit / 270));
            }
        }
        this.bat.ax = this.paddle - 19;
        this.bat.bx = this.paddle + 19;
        if (ball.vy > 0 && ball.y <= BAT_Y + 1) {
            const speed = ball.speed;
            const hit = (0, Physics_1.bank)(ball, this.bat, 1, this.speedX, 0);
            if (hit > 0) {
                const angle = (0, Physics_1.limit)((ball.x - this.paddle) / 23 + this.speedX / 1800, -1, 1) * 1.1;
                ball.vx = speed * Math.sin(angle);
                ball.vy = -Math.abs(speed * Math.cos(angle));
                this.signal(Game_1.Cue.Flip, Math.min(1, hit / 260));
            }
        }
        for (const brick of this.bricks) {
            if (brick.live && this.hitBrick(brick)) {
                break;
            }
        }
        if (this.remaining === 0) {
            if (this.level === 3) {
                this.finish(true);
            }
            else {
                this.delay = 0.76;
                this.serve();
                this.signal(Game_1.Cue.Pocket);
            }
        }
        else if (ball.y > 278) {
            this.lives--;
            if (this.lives === 0) {
                this.finish(false);
            }
            else {
                this.serve();
                this.signal(Game_1.Cue.Miss);
            }
        }
    }
    base(c, stamp) {
        (0, Ink_1.backdrop)(c, '#293944', '#11191f');
        (0, Ink_1.plate)(c, 59, 85, 242, 195, 13, '#413b36', '#b7a180');
        (0, Ink_1.plate)(c, 63, 89, 234, 187, 10, '#132935', '#66574b');
        stamp(c, this.enamel);
        for (let i = 0; i < 9; i++) {
            const x = 78 + i * 25;
            (0, Ink_1.line)(c, x, 268, x + 10, 268, '#526268', 0.8);
        }
        for (const x of [62, 298]) {
            (0, Ink_1.disk)(c, x, 179, 2.15, '#d5bf8e');
            (0, Ink_1.line)(c, x - 1, 179, x + 1, 179, '#5f5243', 0.6);
        }
    }
    paint(c, stamp) {
        for (const b of this.bricks) {
            if (!b.live) {
                continue;
            }
            (0, Ink_1.plate)(c, b.x, b.y + 1.5, 28, 11, 3, '#111b20');
            (0, Ink_1.plate)(c, b.x, b.y, 28, 10, 2.8, COLORS[b.row], '#c7bd9c');
            (0, Ink_1.line)(c, b.x + 3, b.y + 2, b.x + 24, b.y + 2, 'rgba(254,239,210,0.69)', 1.3);
            (0, Ink_1.line)(c, b.x + 3, b.y + 8, b.x + 25, b.y + 8, 'rgba(22,28,29,0.47)', 1.2);
        }
        (0, Ink_1.plate)(c, this.paddle - 22, BAT_Y - 3, 44, 8, 4, '#bb945f', '#f1d6a4');
        (0, Ink_1.line)(c, this.paddle - 17, BAT_Y - 1.2, this.paddle + 16, BAT_Y - 1.2, '#ffe5b5', 1.2);
        if (this.delay === 0) {
            (0, Ink_1.sphere)(c, this.ball.x, this.ball.y, this.ball.r, '#c3d5d7', '#394754');
        }
    }
}
exports.Breakout = Breakout;

},
"/game/Feedback":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.FEEL_LEVELS = exports.pulseTimes = exports.pulseAmplitude = exports.TouchPulse = exports.FEELS = exports.FeelShape = exports.TouchFeel = void 0;
// Pulse timings are milliseconds. Strength and frequency use the motor's 0–100 scale.
var TouchFeel;
(function (TouchFeel) {
    TouchFeel[TouchFeel["Silent"] = 0] = "Silent";
    TouchFeel[TouchFeel["Tick"] = 1] = "Tick";
    TouchFeel[TouchFeel["Laser"] = 2] = "Laser";
    TouchFeel[TouchFeel["Cushion"] = 3] = "Cushion";
    TouchFeel[TouchFeel["Collision"] = 4] = "Collision";
    TouchFeel[TouchFeel["Fire"] = 5] = "Fire";
    TouchFeel[TouchFeel["Confirm"] = 6] = "Confirm";
    TouchFeel[TouchFeel["Damage"] = 7] = "Damage";
    TouchFeel[TouchFeel["Magazine"] = 8] = "Magazine";
    TouchFeel[TouchFeel["Latch"] = 9] = "Latch";
    TouchFeel[TouchFeel["Progress"] = 10] = "Progress";
    TouchFeel[TouchFeel["Stone"] = 11] = "Stone";
    TouchFeel[TouchFeel["Turn"] = 12] = "Turn";
    TouchFeel[TouchFeel["Pocket"] = 13] = "Pocket";
    TouchFeel[TouchFeel["Miss"] = 14] = "Miss";
    TouchFeel[TouchFeel["Win"] = 15] = "Win";
})(TouchFeel = exports.TouchFeel || (exports.TouchFeel = {}));
class FeelShape {
    constructor(priority, spacing, times, amplitudes, frequency) {
        this.priority = priority;
        this.spacing = spacing;
        this.times = times;
        this.amplitudes = amplitudes;
        this.frequency = frequency;
    }
}
exports.FeelShape = FeelShape;
// Alternating pulse and silence. All backends share these rhythms.
exports.FEELS = [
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
class TouchPulse {
    constructor(kind = TouchFeel.Silent, strength = 0.7) {
        this.kind = kind;
        this.strength = strength;
    }
    offer(kind, strength) {
        const a = exports.FEELS[kind].priority;
        const b = exports.FEELS[this.kind].priority;
        if (a > b || (a === b && strength > this.strength)) {
            this.kind = kind;
            this.strength = strength;
        }
    }
}
exports.TouchPulse = TouchPulse;
function pulseAmplitude(p, level, segment) {
    const gain = level === 0 ? 0.55 : level === 2 ? 1.24 : 1;
    const force = Math.min(1, Math.max(0, p.strength));
    return Math.max(1, Math.min(100, Math.round(exports.FEELS[p.kind].amplitudes[segment] * (0.24 + 0.76 * force) * gain)));
}
exports.pulseAmplitude = pulseAmplitude;
function pulseTimes(p, level) {
    const times = exports.FEELS[p.kind].times.slice();
    for (let i = 0; i < times.length; i += 2) {
        times[i] = Math.max(5, Math.round(times[i] * (0.24 + pulseAmplitude(p, level, i / 2) * 0.012)));
    }
    return times;
}
exports.pulseTimes = pulseTimes;
exports.FEEL_LEVELS = ['轻柔', '标准', '强劲'];

},
"/game/Game":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Game = exports.Ripple = exports.Cue = void 0;
const Feedback_1 = require("./Feedback");
const Ink_1 = require("../graphics/Ink");
var Cue;
(function (Cue) {
    Cue[Cue["Quiet"] = 0] = "Quiet";
    Cue[Cue["Laser"] = 1] = "Laser";
    Cue[Cue["Rifle"] = 2] = "Rifle";
    Cue[Cue["Tap"] = 3] = "Tap";
    Cue[Cue["Hit"] = 4] = "Hit";
    Cue[Cue["Flip"] = 5] = "Flip";
    Cue[Cue["Pocket"] = 6] = "Pocket";
    Cue[Cue["Miss"] = 7] = "Miss";
    Cue[Cue["Win"] = 8] = "Win";
})(Cue = exports.Cue || (exports.Cue = {}));
const CUE_FEELS = [Feedback_1.TouchFeel.Silent, Feedback_1.TouchFeel.Laser, Feedback_1.TouchFeel.Fire, Feedback_1.TouchFeel.Cushion,
    Feedback_1.TouchFeel.Collision, Feedback_1.TouchFeel.Latch, Feedback_1.TouchFeel.Pocket, Feedback_1.TouchFeel.Miss, Feedback_1.TouchFeel.Win];
class Ripple {
    constructor(x, y, color, scale) {
        this.time = 0;
        this.x = x;
        this.y = y;
        this.color = color;
        this.scale = scale;
    }
}
exports.Ripple = Ripple;
class Game {
    constructor() {
        this.revision = 0;
        this.result = '';
        this.summary = '';
        this.record = 0;
        this.eligible = false;
        this.cue = Cue.Quiet;
        this.ripples = [];
        this.pulse = new Feedback_1.TouchPulse();
    }
    get drawsOwnHud() { return false; }
    crown(degrees) { }
    signal(c, strength = 0.72, feel = Feedback_1.TouchFeel.Silent) {
        this.pulse.offer(feel === Feedback_1.TouchFeel.Silent ? CUE_FEELS[c] : feel, strength);
        if (c > this.cue) {
            this.cue = c;
        }
    }
    burst(x, y, color, scale = 1) {
        if (this.ripples.length < 12) {
            this.ripples.push(new Ripple(x, y, color, scale));
        }
    }
    tickFx(dt) {
        for (let i = this.ripples.length - 1; i >= 0; i--) {
            this.ripples[i].time += dt;
            if (this.ripples[i].time > 0.38) {
                this.ripples.splice(i, 1);
            }
        }
    }
    paintFx(c) {
        for (let i = 0; i < this.ripples.length; i++) {
            const f = this.ripples[i];
            const t = f.time / 0.38;
            c.globalAlpha = 1 - t;
            (0, Ink_1.ring)(c, f.x, f.y, 4 + t * 18 * f.scale, f.color, 1.8 - t);
        }
        c.globalAlpha = 1;
    }
}
exports.Game = Game;

},
"/game/Golf":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Golf = void 0;
const Game_1 = require("./Game");
const Physics_1 = require("./Physics");
const Ink_1 = require("../graphics/Ink");
class Hole {
    constructor(name, sx, sy, cx, cy, walls, sandX, sandY, grade) {
        this.name = name;
        this.startX = sx;
        this.startY = sy;
        this.cupX = cx;
        this.cupY = cy;
        this.walls = walls;
        this.sandX = sandX;
        this.sandY = sandY;
        this.grade = grade;
    }
}
const HOLES = [
    new Hole('短推', 95, 207, 253, 151, [new Physics_1.Rail(172, 186, 184, 226, 3)], 222, 217, 0),
    new Hole('折角', 95, 145, 257, 215, [new Physics_1.Rail(174, 119, 174, 183, 3)], 211, 145, 0),
    new Hole('侧坡', 90, 213, 259, 149, [new Physics_1.Rail(151, 172, 191, 172, 3), new Physics_1.Rail(218, 199, 218, 236, 3)], 132, 144, 15),
    new Hole('回廊', 91, 211, 262, 159, [new Physics_1.Rail(144, 184, 144, 236, 3), new Physics_1.Rail(208, 119, 208, 183, 3)], 178, 216, -15)
];
class Golf extends Game_1.Game {
    constructor() {
        super();
        this.index = 0;
        this.strokes = 0;
        this.holeStrokes = 0;
        this.ball = new Physics_1.Disk(95, 207, 5.3);
        this.aim = new Physics_1.PullShot();
        this.moving = false;
        this.sunkTime = 0;
        this.sides = [
            new Physics_1.Rail(67, 119, 293, 119, 2),
            new Physics_1.Rail(293, 119, 293, 236, 2),
            new Physics_1.Rail(293, 236, 67, 236, 2),
            new Physics_1.Rail(67, 236, 67, 119, 2)
        ];
        this.setHole();
    }
    setHole() {
        const h = HOLES[this.index];
        this.ball.place(h.startX, h.startY);
        this.aim.angle = Math.atan2(h.cupY - h.startY, h.cupX - h.startX);
        this.holeStrokes = 0;
        this.sunkTime = 0;
        this.moving = false;
        this.revision++;
    }
    status() {
        return '第 ' + (this.index + 1) + '/4 洞    ' + this.strokes + ' 杆';
    }
    tip() {
        if (this.sunkTime > 0) {
            return '进洞！本洞 ' + this.holeStrokes + ' 杆';
        }
        if (this.aim.active) {
            return '松手推杆';
        }
        if (this.moving) {
            return this.sand() ? '沙坑减速' : '球在滚动';
        }
        return HOLES[this.index].name + ' · 反拉推杆';
    }
    awake() {
        return this.moving || this.sunkTime > 0 || this.ripples.length > 0;
    }
    down(x, y) {
        if (!this.moving && this.sunkTime === 0) {
            this.aim.begin(x, y, y >= 278);
        }
    }
    move(x, y) {
        this.aim.move(x, y);
    }
    up(x, y) {
        if (this.aim.release(x, y, this.ball, 250)) {
            this.strokes++;
            this.holeStrokes++;
            this.moving = true;
            this.signal(Game_1.Cue.Tap, Math.min(1, this.ball.speed / 300));
        }
    }
    cancel() {
        this.aim.cancel();
    }
    crown(deg) {
        if (!this.moving && this.sunkTime === 0) {
            this.aim.crown(deg);
        }
    }
    sand() {
        const h = HOLES[this.index];
        const dx = (this.ball.x - h.sandX) / 19;
        const dy = (this.ball.y - h.sandY) / 10;
        return dx * dx + dy * dy < 1;
    }
    step(dt) {
        if (this.result.length > 0) {
            return;
        }
        if (this.sunkTime > 0) {
            this.sunkTime -= dt;
            if (this.sunkTime <= 0) {
                if (this.index === 3) {
                    this.record = this.strokes;
                    this.eligible = true;
                    this.result = '四洞完赛';
                    this.summary = '全程 ' + this.strokes + ' 杆';
                    this.signal(Game_1.Cue.Win);
                }
                else {
                    this.index++;
                    this.setHole();
                }
            }
            return;
        }
        if (!this.moving) {
            return;
        }
        const h = HOLES[this.index];
        const b = this.ball;
        if (b.x > 157 && b.x < 204 && b.speed > 2) {
            b.vy += h.grade * dt;
        }
        b.advance(dt);
        b.resist(this.sand() ? 97 : 32, this.sand() ? 1.22 : 0.18, dt);
        for (let i = 0; i < this.sides.length; i++) {
            const impact = (0, Physics_1.bank)(b, this.sides[i], 0.76);
            if (impact > 32) {
                this.signal(Game_1.Cue.Tap, Math.min(1, impact / 285));
            }
        }
        for (let i = 0; i < h.walls.length; i++) {
            const impact = (0, Physics_1.bank)(b, h.walls[i], 0.72);
            if (impact > 32) {
                this.signal(Game_1.Cue.Tap, Math.min(1, impact / 285));
            }
        }
        const dist = (0, Physics_1.length)(b.x - h.cupX, b.y - h.cupY);
        if (dist < 8.5 && b.speed < 72) {
            b.place(h.cupX, h.cupY);
            this.burst(b.x, b.y, '#ffdd98', 0.83);
            this.sunkTime = 0.8;
            this.moving = false;
            this.signal(Game_1.Cue.Pocket);
            return;
        }
        if (b.speed === 0) {
            this.moving = false;
        }
    }
    base(c, stamp) {
        (0, Ink_1.backdrop)(c, '#394d34', '#101e1b');
        const h = HOLES[this.index];
        (0, Ink_1.plate)(c, 58, 109, 244, 137, 13, '#4e4931', '#b39867');
        (0, Ink_1.plate)(c, 63, 114, 234, 127, 9, '#7c9256', '#c7be86');
        c.save();
        c.beginPath();
        c.rect(67, 119, 226, 117);
        c.clip();
        for (let i = 0; i < 10; i++) {
            (0, Ink_1.poly)(c, [24 + i * 35, 115, 46 + i * 35, 115, 128 + i * 35, 238, 107 + i * 35, 238], '#789054');
        }
        stamp(c, new Ink_1.MaterialLayer(Ink_1.Surface.Turf, 67, 119, 226, 117, 0.64));
        (0, Ink_1.texture)(c, 67, 119, 226, 117, 230, 'rgba(248,240,183,0.19)');
        if (h.grade !== 0) {
            const dir = h.grade > 0 ? 1 : -1;
            for (let i = 0; i < 3; i++) {
                for (let j = 0; j < 3; j++) {
                    const x = 163 + i * 15;
                    const y = 142 + j * 33;
                    (0, Ink_1.line)(c, x - 2.5, y - dir * 2, x, y + dir * 1.8, '#a7b879', 1);
                    (0, Ink_1.line)(c, x, y + dir * 1.8, x + 2.5, y - dir * 2, '#a7b879', 1);
                }
            }
        }
        c.restore();
        c.beginPath();
        c.ellipse(h.sandX, h.sandY, 19, 10, 0, 0, Ink_1.TAU);
        c.fillStyle = '#c8b77e';
        c.fill();
        c.strokeStyle = '#8b8954';
        c.lineWidth = 1.2;
        c.stroke();
        for (let i = 0; i < 4; i++) {
            const y = h.sandY - 4 + i * 2.7;
            (0, Ink_1.line)(c, h.sandX - 10, y, h.sandX + 10, y - 1, '#b6a06b', 0.75);
        }
        for (let i = 0; i < h.walls.length; i++) {
            const s = h.walls[i];
            (0, Ink_1.line)(c, s.ax + 0.8, s.ay + 2, s.bx + 0.8, s.by + 2, '#526b40', 7.5);
            (0, Ink_1.line)(c, s.ax, s.ay, s.bx, s.by, '#b0aa7d', 6);
            (0, Ink_1.line)(c, s.ax, s.ay - 1.3, s.bx, s.by - 1.3, '#e7db9e', 1.6);
        }
        (0, Ink_1.disk)(c, h.cupX, h.cupY, 8.2, '#c4ca8a');
        (0, Ink_1.disk)(c, h.cupX, h.cupY, 6.9, '#334132');
        (0, Ink_1.disk)(c, h.cupX, h.cupY + 0.8, 5.3, '#222d25');
        (0, Ink_1.line)(c, h.cupX + 3, h.cupY - 1, h.cupX + 3, h.cupY - 24, '#ede3c3', 1.4);
        (0, Ink_1.poly)(c, [h.cupX + 3, h.cupY - 24, h.cupX + 17, h.cupY - 21, h.cupX + 3, h.cupY - 15], '#cf6957', '#9b5546', 0.6);
    }
    paint(c) {
        const b = this.ball;
        const a = this.aim.angle;
        if (this.sunkTime <= 0) {
            if (!this.moving) {
                const d = 37 + this.aim.power * 26;
                const nx = Math.cos(a);
                const ny = Math.sin(a);
                c.save();
                c.setLineDash([2, 3]);
                (0, Ink_1.line)(c, b.x + nx * 7, b.y + ny * 7, b.x + nx * d, b.y + ny * d, '#fcf0c1', 1.25);
                c.restore();
                c.save();
                c.translate(b.x, b.y);
                c.rotate(a);
                const pull = this.aim.power * 11;
                (0, Ink_1.line)(c, -8 - pull, -6, -8 - pull, 4, '#434e49', 3.4);
                (0, Ink_1.line)(c, -8 - pull, 3, -28 - pull, 13, '#d9cfac', 1.7);
                c.restore();
            }
            (0, Ink_1.sphere)(c, b.x, b.y, b.r, '#f3ead6', '#9caa8c');
            (0, Ink_1.disk)(c, b.x + 1, b.y - 1, 0.6, '#a7b69d');
            (0, Ink_1.disk)(c, b.x - 1, b.y + 1.3, 0.5, '#a7b69d');
        }
        (0, Ink_1.powerBar)(c, this.aim.power, this.aim.active, Ink_1.GOLD);
    }
}
exports.Golf = Golf;

},
"/game/Harbor":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Harbor = exports.DockGuard = void 0;
const Feedback_1 = require("./Feedback");
const Game_1 = require("./Game");
const Physics_1 = require("./Physics");
const HarborMap_1 = require("./HarborMap");
const HarborView_1 = require("../graphics/HarborView");
class DockGuard {
    constructor(x, y, phase, delay) {
        this.hp = 2;
        this.flash = 0;
        this.hitFlash = 0;
        this.seesPlayer = false;
        this.body = new Physics_1.Disk(x, y, 0.23);
        this.origin = x;
        this.homeY = y;
        this.phase = phase;
        this.cooldown = delay;
    }
}
exports.DockGuard = DockGuard;
const MAGAZINE = 12;
const USE_TIME = 1.5;
var Gesture;
(function (Gesture) {
    Gesture[Gesture["Idle"] = 0] = "Idle";
    Gesture[Gesture["Walk"] = 1] = "Walk";
    Gesture[Gesture["Look"] = 2] = "Look";
    Gesture[Gesture["Use"] = 3] = "Use";
})(Gesture || (Gesture = {}));
class Harbor extends Game_1.Game {
    constructor() {
        super();
        this.player = new Physics_1.Disk(6.5, 9.25, 0.22);
        this.yaw = -Math.PI / 2;
        this.pitch = 0;
        this.guards = [];
        this.site = 'A';
        this.autoWalk = false;
        this.wins = 0;
        this.losses = 0;
        this.kills = 0;
        this.health = 100;
        this.ammo = MAGAZINE;
        this.reloading = 0;
        this.kicks = 0;
        this.roundsFired = 0;
        this.hitMark = 0;
        this.damageGlow = 0;
        this.muzzle = 0;
        this.elapsed = 0;
        this.remaining = 55;
        this.useProgress = 0;
        this.between = 0;
        this.verdict = '';
        this.movingX = 0;
        this.movingY = 0;
        this.mode = Gesture.Idle;
        this.startX = 0;
        this.startY = 0;
        this.lastX = 0;
        this.lastY = 0;
        this.held = 0;
        this.dragAim = false;
        this.fireWait = 0;
        this.kickSpeed = 0;
        this.scratch = new HarborMap_1.WallHit();
        this.view = new HarborView_1.HarborView();
        this.resetRound();
    }
    get drawsOwnHud() {
        return true;
    }
    get siteX() {
        return this.site === 'A' ? 6.55 : 10.45;
    }
    get siteY() {
        return this.site === 'A' ? 3.55 : 7.53;
    }
    get canUse() {
        return ((0, Physics_1.length)(this.player.x - this.siteX, this.player.y - this.siteY) <= 0.98 &&
            (0, HarborMap_1.visible)(this.player.x, this.player.y, this.siteX, this.siteY, this.scratch));
    }
    get useRatio() {
        return this.useProgress / USE_TIME;
    }
    get walking() {
        return this.mode === Gesture.Walk;
    }
    status() {
        return ('比分 ' +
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
            this.ammo);
    }
    tip() {
        return '左侧移动，右侧转向开火';
    }
    awake() {
        return this.result.length === 0;
    }
    base(c, stamp) {
        this.view.sky(c);
    }
    paint(c, stamp) {
        this.view.draw(c, this, stamp);
    }
    resetRound() {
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
    endRound(won, message) {
        this.cancel();
        this.player.vx = 0;
        this.player.vy = 0;
        this.between = 1.65;
        this.verdict = message;
        if (won) {
            this.wins++;
        }
        else {
            this.losses++;
        }
        this.signal(won ? Game_1.Cue.Win : Game_1.Cue.Miss);
    }
    reload() {
        if (this.between <= 0 && this.reloading <= 0 && this.ammo < MAGAZINE) {
            this.reloading = 1.05;
            this.signal(Game_1.Cue.Tap, 0.75, Feedback_1.TouchFeel.Magazine);
        }
    }
    shoot() {
        if (this.reloading > 0 || this.fireWait > 0 || this.ammo === 0) {
            return;
        }
        this.ammo--;
        this.roundsFired++;
        this.fireWait = 0.185;
        this.kickSpeed = Math.min(80, this.kickSpeed + 54);
        this.muzzle = 0.075;
        this.signal(Game_1.Cue.Rifle);
        const dx = Math.cos(this.yaw);
        const dy = Math.sin(this.yaw);
        (0, HarborMap_1.traceWall)(this.player.x, this.player.y, dx, dy, this.scratch);
        let nearest = this.scratch.distance;
        let picked = undefined;
        for (const guard of this.guards) {
            if (guard.hp <= 0) {
                continue;
            }
            const gx = guard.body.x - this.player.x;
            const gy = guard.body.y - this.player.y;
            const forward = gx * dx + gy * dy;
            const side = -gx * dy + gy * dx;
            const height = HarborMap_1.EYE + (this.pitch * forward) / HarborMap_1.FOCUS;
            if (forward > 0 &&
                forward < nearest &&
                Math.abs(side) < guard.body.r + 0.04 &&
                height > 0.03 &&
                height < HarborMap_1.GUARD_HEIGHT) {
                nearest = forward;
                picked = guard;
            }
        }
        if (picked !== undefined) {
            picked.hp--;
            picked.hitFlash = 0.22;
            picked.cooldown = Math.max(picked.cooldown, 0.55);
            this.hitMark = 0.22;
            this.pulse.offer(Feedback_1.TouchFeel.Confirm, 0.86);
            if (picked.hp === 0) {
                this.kills++;
            }
        }
        if (this.ammo === 0) {
            this.reload();
        }
    }
    down(x, y) {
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
            this.signal(Game_1.Cue.Tap, 0.56, Feedback_1.TouchFeel.Tick);
            return;
        }
        if (x < 128 && y > 198) {
            this.autoWalk = false;
            this.mode = Gesture.Walk;
            return;
        }
        this.mode = Gesture.Look;
    }
    move(x, y) {
        if (this.mode === Gesture.Walk) {
            const dx = (x - this.startX) / 27;
            const dy = (this.startY - y) / 27;
            const mag = Math.max(1, (0, Physics_1.length)(dx, dy));
            this.movingX = dx / mag;
            this.movingY = dy / mag;
        }
        else if (this.mode === Gesture.Look) {
            if (this.held < 0.17 && (0, Physics_1.length)(x - this.startX, y - this.startY) >= 8) {
                this.dragAim = true;
            }
            this.turn((x - this.lastX) * 0.0102);
            this.pitch = (0, Physics_1.limit)(this.pitch + (this.lastY - y) * 0.36, -40, 40);
        }
        else if (this.mode === Gesture.Use && (Math.abs(x - 180) > 62 || Math.abs(y - 246) > 35)) {
            this.cancel();
        }
        this.lastX = x;
        this.lastY = y;
    }
    up(x, y) {
        if (this.mode === Gesture.Look) {
            this.move(x, y);
            if (!this.dragAim && this.held < 0.17 && (0, Physics_1.length)(x - this.startX, y - this.startY) < 11) {
                this.shoot();
            }
        }
        this.releaseTouch();
    }
    cancel() {
        this.autoWalk = false;
        this.releaseTouch();
    }
    releaseTouch() {
        this.mode = Gesture.Idle;
        this.movingX = 0;
        this.movingY = 0;
        this.useProgress = 0;
        this.held = 0;
        if (!this.autoWalk) {
            this.player.vx = 0;
            this.player.vy = 0;
        }
    }
    turn(by) {
        this.yaw = Math.atan2(Math.sin(this.yaw + by), Math.cos(this.yaw + by));
    }
    crown(degrees) {
        if (this.between <= 0) {
            this.turn(degrees * 0.0055);
        }
    }
    separateGuard(b) {
        const p = this.player;
        const dx = p.x - b.x;
        const dy = p.y - b.y;
        const distance = (0, Physics_1.length)(dx, dy);
        const gap = p.r + b.r - distance;
        if (gap <= 0) {
            return;
        }
        const nx = distance > 0.0001 ? dx / distance : -Math.cos(this.yaw);
        const ny = distance > 0.0001 ? dy / distance : -Math.sin(this.yaw);
        if ((0, HarborMap_1.fits)(p.x + nx * gap, p.y + ny * gap, p.r)) {
            p.x += nx * gap;
            p.y += ny * gap;
        }
        else if ((0, HarborMap_1.fits)(b.x - nx * gap, b.y - ny * gap, b.r)) {
            b.x -= nx * gap;
            b.y -= ny * gap;
        }
    }
    updateGuards(dt) {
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
            (0, HarborMap_1.moveBody)(b, dt);
            this.separateGuard(b);
            guard.seesPlayer = (0, HarborMap_1.visible)(b.x, b.y, this.player.x, this.player.y, this.scratch);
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
                this.signal(Game_1.Cue.Hit, 0.9, Feedback_1.TouchFeel.Damage);
            }
        }
    }
    step(dt) {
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
                }
                else {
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
                this.signal(Game_1.Cue.Flip, 0.82, Feedback_1.TouchFeel.Latch);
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
        (0, HarborMap_1.moveBody)(this.player, dt);
        if (this.autoWalk && (0, Physics_1.length)(this.player.x - prevX, this.player.y - prevY) < dt * 0.06) {
            this.autoWalk = false;
            this.signal(Game_1.Cue.Tap, 0.5, Feedback_1.TouchFeel.Cushion);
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
            if (Math.floor(this.useProgress / 0.5) > beat) {
                this.pulse.offer(Feedback_1.TouchFeel.Progress, 0.48 + beat * 0.16);
            }
            if (this.useProgress >= USE_TIME) {
                this.endRound(true, '成功拆包');
            }
        }
    }
}
exports.Harbor = Harbor;

},
"/game/HarborMap":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.visible = exports.traceWall = exports.WallHit = exports.moveBody = exports.fits = exports.cellAt = exports.FOV_PLANE = exports.GUARD_HEIGHT = exports.EYE = exports.FOCUS = exports.DOCK = void 0;
const Physics_1 = require("./Physics");
// Original arena. Each character is one game-space cell.
exports.DOCK = [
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
exports.FOCUS = 224;
exports.EYE = 0.74;
exports.GUARD_HEIGHT = 1.48;
exports.FOV_PLANE = 180 / exports.FOCUS;
function cellAt(x, y) {
    const row = Math.floor(y);
    const col = Math.floor(x);
    if (row < 0 || row >= exports.DOCK.length || col < 0 || col >= exports.DOCK[0].length) {
        return 1;
    }
    return exports.DOCK[row].charCodeAt(col) - 48;
}
exports.cellAt = cellAt;
function fits(x, y, radius) {
    for (let row = Math.floor(y - radius); row <= Math.floor(y + radius); row++) {
        for (let col = Math.floor(x - radius); col <= Math.floor(x + radius); col++) {
            if (cellAt(col, row) === 0) {
                continue;
            }
            const dx = x - (0, Physics_1.limit)(x, col, col + 1);
            const dy = y - (0, Physics_1.limit)(y, row, row + 1);
            if (dx * dx + dy * dy < radius * radius) {
                return false;
            }
        }
    }
    return true;
}
exports.fits = fits;
function moveBody(body, dt) {
    const nx = body.x + body.vx * dt;
    if (fits(nx, body.y, body.r)) {
        body.x = nx;
    }
    else {
        body.vx = 0;
    }
    const ny = body.y + body.vy * dt;
    if (fits(body.x, ny, body.r)) {
        body.y = ny;
    }
    else {
        body.vy = 0;
    }
}
exports.moveBody = moveBody;
class WallHit {
    constructor() {
        this.distance = 24;
        this.material = 1;
        this.side = 0;
        this.u = 0;
    }
}
exports.WallHit = WallHit;
// Grid traversal serves rendering, projectile occlusion and enemy sight.
function traceWall(x, y, dx, dy, hit) {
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
        }
        else {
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
exports.traceWall = traceWall;
function visible(ax, ay, bx, by, hit) {
    const dx = bx - ax;
    const dy = by - ay;
    const distance = (0, Physics_1.length)(dx, dy);
    if (distance < 0.001) {
        return true;
    }
    traceWall(ax, ay, dx / distance, dy / distance, hit);
    return hit.distance + 0.012 >= distance;
}
exports.visible = visible;

},
"/game/Hockey":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Hockey = void 0;
const Game_1 = require("./Game");
const Physics_1 = require("./Physics");
const Ink_1 = require("../graphics/Ink");
const GOAL_L = 155;
const GOAL_R = 205;
class Hockey extends Game_1.Game {
    constructor() {
        super(...arguments);
        this.puck = new Physics_1.Disk(180, 200, 6.4, 0.8);
        this.player = new Physics_1.Disk(180, 239, 12, 0);
        this.ai = new Physics_1.Disk(180, 124, 12, 0);
        this.leftScore = 0;
        this.rightScore = 0;
        this.started = false;
        this.held = false;
        this.tx = 180;
        this.ty = 239;
        this.fx = 0;
        this.fy = 0;
        this.px = 180;
        this.py = 239;
        this.delay = 0;
        this.clock = 0;
        this.lastPlayer = false;
        this.rails = [
            new Physics_1.Rail(94, 98, 94, 260, 2),
            new Physics_1.Rail(266, 98, 266, 260, 2),
            new Physics_1.Rail(94, 98, GOAL_L, 98, 2),
            new Physics_1.Rail(GOAL_R, 98, 266, 98, 2),
            new Physics_1.Rail(94, 260, GOAL_L, 260, 2),
            new Physics_1.Rail(GOAL_R, 260, 266, 260, 2)
        ];
    }
    status() {
        return '你  ' + this.leftScore + '   ∶   ' + this.rightScore + '  对手';
    }
    tip() {
        if (!this.started) {
            return '按住拖动，先得 5 分';
        }
        if (this.delay > 0) {
            return this.lastPlayer ? '得分！准备开球' : '对手得分 · 准备开球';
        }
        return '拖动球槌，攻入上方球门';
    }
    awake() {
        return this.started && this.result.length === 0;
    }
    down(x, y) {
        this.started = true;
        this.held = true;
        this.fx = x;
        this.fy = y;
        this.px = this.player.x;
        this.py = this.player.y;
        this.tx = this.px;
        this.ty = this.py;
    }
    move(x, y) {
        if (!this.held) {
            return;
        }
        this.tx = (0, Physics_1.limit)(this.px + (x - this.fx) * 1.45, 109, 251);
        this.ty = (0, Physics_1.limit)(this.py + (y - this.fy) * 1.25, 180, 246);
    }
    up(x, y) {
        this.cancel();
    }
    cancel() {
        this.held = false;
        this.tx = this.player.x;
        this.ty = this.player.y;
    }
    glide(b, x, y, speed, gain, dt) {
        b.vx = (x - b.x) * gain;
        b.vy = (y - b.y) * gain;
        b.cap(speed);
        b.advance(dt);
    }
    goal(player) {
        this.lastPlayer = player;
        if (player) {
            this.leftScore++;
        }
        else {
            this.rightScore++;
        }
        this.signal(player ? Game_1.Cue.Pocket : Game_1.Cue.Miss);
        if (this.leftScore === 5 || this.rightScore === 5) {
            this.result = player ? '拿下本场' : '比赛结束';
            this.summary = '你 ' + this.leftScore + ' 比 ' + this.rightScore + ' 对手';
            this.record = this.leftScore - this.rightScore;
            this.eligible = player;
            this.signal(player ? Game_1.Cue.Win : Game_1.Cue.Miss);
            return;
        }
        this.held = false;
        this.player.place(180, 239);
        this.ai.place(180, 122);
        this.tx = 180;
        this.ty = 239;
        this.puck.place(180, player ? 147 : 207);
        this.delay = 0.86;
    }
    step(dt) {
        if (!this.started || this.result.length > 0) {
            return;
        }
        if (this.delay > 0) {
            this.delay -= dt;
            return;
        }
        this.clock += dt;
        const b = this.puck;
        this.glide(this.player, this.tx, this.ty, 445, 24, dt);
        let ax = (0, Physics_1.limit)(180 + (b.x - 180) * 0.68, 112, 248);
        let ay = 122;
        if (b.y < 184) {
            ax = b.x + Math.sin(this.clock * 1.7) * 5;
            ay = b.y - 1;
        }
        this.glide(this.ai, (0, Physics_1.limit)(ax, 109, 251), (0, Physics_1.limit)(ay, 112, 177), 128, 5.1, dt);
        b.advance(dt);
        b.resist(6, 0.26, dt);
        const playerHit = (0, Physics_1.collide)(b, this.player, 0.89);
        const opponentHit = (0, Physics_1.collide)(b, this.ai, 0.88);
        const impact = Math.max(playerHit, opponentHit);
        if (impact > 30) {
            this.signal(Game_1.Cue.Hit, Math.min(1, impact / 285));
        }
        b.cap(420);
        for (let i = 0; i < this.rails.length; i++) {
            const impact = (0, Physics_1.bank)(b, this.rails[i], 0.91);
            if (impact > 42) {
                this.signal(Game_1.Cue.Tap, Math.min(1, impact / 285));
            }
        }
        if (b.y <= 91 || b.y >= 267) {
            this.goal(b.y <= 91);
            return;
        }
        // A puck stranded away from both strikers receives a slow, visible return to play.
        if (!this.held && b.speed < 3 && b.y > 185 && b.y < 196) {
            b.vy = 7;
        }
    }
    base(c, stamp) {
        (0, Ink_1.backdrop)(c, '#344951', '#101c23');
        (0, Ink_1.plate)(c, 84, 89, 192, 181, 18, '#3b5059', '#9db8bf');
        (0, Ink_1.plate)(c, 88, 93, 184, 173, 14, '#91aab2', '#e5e9de');
        (0, Ink_1.plate)(c, 94, 98, 172, 162, 9, '#c7dce0', '#7d9ca9');
        stamp(c, new Ink_1.MaterialLayer(Ink_1.Surface.Metal, 96, 100, 168, 158, 0.62));
        c.fillStyle = '#9cb7c3';
        for (let y = 104; y < 256; y += 6) {
            for (let x = 101; x < 261; x += 6) {
                c.fillRect(x + (y % 12 === 2 ? 1.5 : 0), y, 1, 1);
            }
        }
        (0, Ink_1.line)(c, 96, 179, 264, 179, '#b76b67', 1.7);
        (0, Ink_1.ring)(c, 180, 179, 23, '#b76b67', 1.3);
        (0, Ink_1.disk)(c, 180, 179, 2.3, '#b76b67');
        c.beginPath();
        c.arc(180, 98, 30, 0, Math.PI);
        c.strokeStyle = '#7594a4';
        c.lineWidth = 1.15;
        c.stroke();
        c.beginPath();
        c.arc(180, 260, 30, Math.PI, Ink_1.TAU);
        c.stroke();
        for (let i = 0; i < this.rails.length; i++) {
            const s = this.rails[i];
            (0, Ink_1.line)(c, s.ax, s.ay, s.bx, s.by, '#547b8a', 3);
        }
        (0, Ink_1.plate)(c, GOAL_L, 92, GOAL_R - GOAL_L, 7, 3, '#34556c', '#d7e1df');
        (0, Ink_1.plate)(c, GOAL_L, 259, GOAL_R - GOAL_L, 7, 3, '#984d49', '#dfc5ab');
        for (let j = 0; j < 2; j++) {
            for (let k = 0; k < 2; k++) {
                (0, Ink_1.disk)(c, 91 + j * 178, 97 + k * 163, 1.5, '#d0dbd7');
            }
        }
    }
    mallet(c, b, main, dark) {
        (0, Ink_1.disk)(c, b.x + 1.3, b.y + 2, b.r + 1, 'rgba(21,40,43,0.37)');
        (0, Ink_1.disk)(c, b.x, b.y, b.r, dark);
        (0, Ink_1.disk)(c, b.x, b.y - 1, b.r - 1.1, main);
        (0, Ink_1.ring)(c, b.x, b.y - 1, b.r - 3.2, 'rgba(255,248,228,0.45)', 0.7);
        (0, Ink_1.sphere)(c, b.x - 0.3, b.y - 2.6, 5.6, main, dark);
    }
    paint(c) {
        this.mallet(c, this.ai, '#477c9a', '#223c55');
        this.mallet(c, this.player, '#ca6153', '#77392f');
        const b = this.puck;
        if (b.speed > 85) {
            (0, Ink_1.line)(c, b.x - b.vx * 0.032, b.y - b.vy * 0.032, b.x, b.y, 'rgba(63,90,101,0.28)', b.r * 1.2);
        }
        (0, Ink_1.disk)(c, b.x + 1, b.y + 1.5, b.r, 'rgba(45,68,73,0.42)');
        (0, Ink_1.disk)(c, b.x, b.y, b.r, '#263135');
        (0, Ink_1.ring)(c, b.x, b.y - 0.5, b.r - 1.4, '#677270', 1);
    }
}
exports.Hockey = Hockey;

},
"/game/Physics":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Random = exports.PullShot = exports.bank = exports.collide = exports.Rail = exports.Disk = exports.length = exports.limit = exports.STEP = void 0;
// Distances are in dial units on a 360-unit face. Velocities are units/second.
exports.STEP = 1 / 120;
function limit(n, lo, hi) {
    return Math.max(lo, Math.min(hi, n));
}
exports.limit = limit;
function length(x, y) {
    return Math.sqrt(x * x + y * y);
}
exports.length = length;
class Disk {
    constructor(x, y, r, mass = 1) {
        this.vx = 0;
        this.vy = 0;
        this.live = true;
        this.roll = 0;
        this.x = x;
        this.y = y;
        this.r = r;
        this.invMass = mass > 0 ? 1 / mass : 0;
    }
    get speed() {
        return length(this.vx, this.vy);
    }
    place(x, y) {
        this.x = x;
        this.y = y;
        this.vx = 0;
        this.vy = 0;
        this.live = true;
    }
    advance(dt) {
        this.x += this.vx * dt;
        this.y += this.vy * dt;
        this.roll = (this.roll + ((this.vx + this.vy * 0.63) * dt) / this.r) % (Math.PI * 2);
    }
    resist(deceleration, drag, dt) {
        const v = this.speed;
        if (v === 0) {
            return;
        }
        const next = Math.max(0, v - (deceleration + drag * v) * dt);
        this.vx *= next / v;
        this.vy *= next / v;
    }
    cap(maximum) {
        const v = this.speed;
        if (v > maximum) {
            this.vx *= maximum / v;
            this.vy *= maximum / v;
        }
    }
}
exports.Disk = Disk;
class Rail {
    constructor(ax, ay, bx, by, radius = 0) {
        this.ax = ax;
        this.ay = ay;
        this.bx = bx;
        this.by = by;
        this.r = radius;
    }
}
exports.Rail = Rail;
// Project out initial overlap, then apply a normal impulse only to approaching bodies.
function collide(a, b, bounce) {
    const dx = b.x - a.x;
    const dy = b.y - a.y;
    const rad = a.r + b.r;
    const sq = dx * dx + dy * dy;
    const w = a.invMass + b.invMass;
    if (!a.live || !b.live || sq >= rad * rad || w === 0) {
        return 0;
    }
    const d = Math.sqrt(sq);
    const nx = d > 0.00001 ? dx / d : 1;
    const ny = d > 0.00001 ? dy / d : 0;
    const overlap = (rad - d) / w;
    a.x -= nx * overlap * a.invMass;
    a.y -= ny * overlap * a.invMass;
    b.x += nx * overlap * b.invMass;
    b.y += ny * overlap * b.invMass;
    const closing = (a.vx - b.vx) * nx + (a.vy - b.vy) * ny;
    if (closing <= 0) {
        return 0;
    }
    const impulse = ((1 + bounce) * closing) / w;
    a.vx -= impulse * nx * a.invMass;
    a.vy -= impulse * ny * a.invMass;
    b.vx += impulse * nx * b.invMass;
    b.vy += impulse * ny * b.invMass;
    return closing;
}
exports.collide = collide;
// A moving segment supplies its surface velocity at the closest point (flippers, cushions).
function bank(ball, s, bounce, surfaceX = 0, surfaceY = 0) {
    const dx = s.bx - s.ax;
    const dy = s.by - s.ay;
    const t = limit(((ball.x - s.ax) * dx + (ball.y - s.ay) * dy) / Math.max(0.00001, dx * dx + dy * dy), 0, 1);
    const px = s.ax + t * dx;
    const py = s.ay + t * dy;
    const ox = ball.x - px;
    const oy = ball.y - py;
    const radius = ball.r + s.r;
    const sq = ox * ox + oy * oy;
    if (sq >= radius * radius) {
        return 0;
    }
    const dist = Math.sqrt(sq);
    const normalLength = Math.max(0.00001, length(dx, dy));
    const nx = dist > 0.00001 ? ox / dist : -dy / normalLength;
    const ny = dist > 0.00001 ? oy / dist : dx / normalLength;
    ball.x += nx * (radius - dist);
    ball.y += ny * (radius - dist);
    const approach = (surfaceX - ball.vx) * nx + (surfaceY - ball.vy) * ny;
    if (approach <= 0) {
        return 0;
    }
    ball.vx += nx * approach * (1 + bounce);
    ball.vy += ny * approach * (1 + bounce);
    return approach;
}
exports.bank = bank;
class PullShot {
    constructor() {
        this.angle = 0;
        this.power = 0;
        this.active = false;
        this.sx = 0;
        this.sy = 0;
        this.locked = false;
        this.savedAngle = 0;
    }
    begin(x, y, locked) {
        this.sx = x;
        this.sy = y;
        this.locked = locked;
        this.savedAngle = this.angle;
        this.power = 0;
        this.active = true;
    }
    move(x, y) {
        if (!this.active) {
            return;
        }
        const dx = this.sx - x;
        const dy = this.sy - y;
        const dist = length(dx, dy);
        this.power = limit((dist - 4) / 66, 0, 1);
        if (dist > 5 && !this.locked) {
            this.angle = Math.atan2(dy, dx);
        }
    }
    release(x, y, ball, speed) {
        if (!this.active) {
            return false;
        }
        this.move(x, y);
        this.active = false;
        if (this.power < 0.065) {
            if (!this.locked && length(x - ball.x, y - ball.y) > 5) {
                this.angle = Math.atan2(y - ball.y, x - ball.x);
            }
            this.power = 0;
            return false;
        }
        const v = speed * (0.085 + this.power * 0.915);
        ball.vx = Math.cos(this.angle) * v;
        ball.vy = Math.sin(this.angle) * v;
        this.power = 0;
        return true;
    }
    cancel() {
        if (this.active) {
            this.angle = this.savedAngle;
        }
        this.active = false;
        this.power = 0;
    }
    crown(degrees) {
        if (!this.active) {
            this.angle += degrees * 0.003;
        }
    }
}
exports.PullShot = PullShot;
class Random {
    constructor(seed) {
        this.state = seed;
    }
    next() {
        this.state = (this.state * 16807) % 2147483647;
        return this.state / 2147483647;
    }
}
exports.Random = Random;

},
"/game/Pinball":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Pinball = void 0;
const Game_1 = require("./Game");
const Physics_1 = require("./Physics");
const Ink_1 = require("../graphics/Ink");
class Flipper {
    constructor(x, side) {
        this.angle = 0.43;
        this.x = x;
        this.side = side;
        this.rail = new Physics_1.Rail(x, 250, x + side * 27, 261, 3.5);
    }
    update(b, pressed, dt) {
        const goal = pressed ? -0.5 : 0.43;
        const old = this.angle;
        this.angle += (0, Physics_1.limit)(goal - this.angle, -11.5 * dt, 7.5 * dt);
        const omega = (this.angle - old) / dt;
        this.rail.bx = this.x + this.side * 29 * Math.cos(this.angle);
        this.rail.by = 250 + 29 * Math.sin(this.angle);
        const px = b.x - this.x;
        const py = b.y - 250;
        // Mirrored pivots reverse the sign of the surface angular velocity.
        return (0, Physics_1.bank)(b, this.rail, 0.68, -this.side * omega * py, this.side * omega * px);
    }
}
class Pinball extends Game_1.Game {
    constructor() {
        super(...arguments);
        this.ball = new Physics_1.Disk(249, 231, 5.4);
        this.bumpers = [new Physics_1.Disk(150, 138, 13, 0), new Physics_1.Disk(204, 136, 13, 0), new Physics_1.Disk(179, 171, 12, 0)];
        this.flippers = [new Flipper(144, 1), new Flipper(216, -1)];
        this.rails = [
            new Physics_1.Rail(105, 131, 123, 105, 3),
            new Physics_1.Rail(123, 105, 150, 92, 3),
            new Physics_1.Rail(150, 92, 202, 92, 3),
            new Physics_1.Rail(202, 92, 235, 105, 3),
            new Physics_1.Rail(235, 105, 251, 130, 3),
            new Physics_1.Rail(251, 130, 259, 161, 3),
            new Physics_1.Rail(259, 161, 259, 253, 3),
            new Physics_1.Rail(237, 157, 237, 249, 2),
            new Physics_1.Rail(237, 249, 216, 258, 2),
            new Physics_1.Rail(105, 131, 101, 200, 3),
            new Physics_1.Rail(101, 200, 114, 231, 3),
            new Physics_1.Rail(114, 231, 143, 249, 3),
            new Physics_1.Rail(232, 201, 230, 229, 2),
            new Physics_1.Rail(230, 229, 217, 245, 2),
            new Physics_1.Rail(122, 194, 132, 217, 2),
            new Physics_1.Rail(132, 217, 142, 220, 2),
            new Physics_1.Rail(224, 194, 216, 214, 2),
            new Physics_1.Rail(216, 214, 209, 219, 2)
        ];
        this.launchGate = new Physics_1.Rail(239, 130, 259, 150, 2);
        this.score = 0;
        this.ballsLeft = 3;
        this.ready = true;
        this.held = false;
        this.heat = [0, 0, 0];
        this.delay = 0;
    }
    status() {
        return this.score + ' 分    余球 ' + this.ballsLeft;
    }
    tip() {
        return this.ready ? '轻点发球' : '按住抬双挡板，松手回落';
    }
    awake() {
        return !this.ready || this.held || this.ripples.length > 0;
    }
    down(x, y) {
        if (this.ready) {
            this.ready = false;
            this.ball.place(249, 231);
            this.ball.vx = -2;
            this.ball.vy = -360;
            this.signal(Game_1.Cue.Flip);
        }
        this.held = true;
    }
    move(x, y) { }
    up(x, y) {
        this.held = false;
    }
    cancel() {
        this.held = false;
    }
    drain() {
        this.ballsLeft--;
        this.signal(Game_1.Cue.Miss);
        this.held = false;
        if (this.ballsLeft === 0) {
            this.result = '本台结算';
            this.summary = '三颗弹珠，共 ' + this.score + ' 分';
            this.eligible = this.score > 0;
            this.record = this.score;
            return;
        }
        this.ready = true;
        this.ball.place(249, 231);
        for (let i = 0; i < this.flippers.length; i++) {
            this.flippers[i].angle = 0.43;
            this.flippers[i].update(this.ball, false, 1 / 120);
        }
    }
    step(dt) {
        if (this.result.length > 0 || this.ready) {
            return;
        }
        const b = this.ball;
        this.delay = Math.max(0, this.delay - dt);
        b.vy += 169 * dt;
        b.resist(0, 0.045, dt);
        b.cap(430);
        b.advance(dt);
        if (b.vy > 0 && b.x > 234 && b.y < 163) {
            (0, Physics_1.bank)(b, this.launchGate, 0.48);
        }
        for (let i = 0; i < this.rails.length; i++) {
            const impact = (0, Physics_1.bank)(b, this.rails[i], 0.78);
            if (impact > 62) {
                this.signal(Game_1.Cue.Tap, Math.min(1, impact / 285));
            }
        }
        for (let i = 0; i < this.bumpers.length; i++) {
            this.heat[i] = Math.max(0, this.heat[i] - dt);
            const o = this.bumpers[i];
            const hit = (0, Physics_1.collide)(b, o, 0.97);
            if (hit > 1 && this.heat[i] === 0) {
                const d = Math.max(0.1, (0, Physics_1.length)(b.x - o.x, b.y - o.y));
                b.vx += ((b.x - o.x) / d) * 64;
                b.vy += ((b.y - o.y) / d) * 64;
                this.score += 50;
                this.heat[i] = 0.14;
                this.burst(o.x, o.y, '#f5c87d', 0.8);
                this.signal(Game_1.Cue.Pocket, Math.min(1, 0.35 + hit / 260));
            }
        }
        for (let i = 0; i < this.flippers.length; i++) {
            if (this.flippers[i].update(b, this.held, dt) > 42 && this.delay === 0) {
                this.score += 5;
                this.delay = 0.12;
                this.signal(Game_1.Cue.Flip);
            }
        }
        if (b.y > 276 || b.x < 85 || b.x > 278) {
            this.drain();
        }
    }
    base(c, stamp) {
        (0, Ink_1.backdrop)(c, '#573744', '#190f1a');
        (0, Ink_1.poly)(c, [
            97, 197, 101, 132, 120, 102, 147, 88, 204, 88, 237, 101, 255, 128, 263, 162, 263, 252, 238, 268,
            122, 268, 100, 239
        ], '#51303e', '#ab805e', 2.1);
        stamp(c, new Ink_1.MaterialLayer(Ink_1.Surface.Enamel, 98, 89, 164, 179, 0.84, [
            101, 196, 105, 133, 123, 105, 149, 92, 202, 92, 234, 104, 252, 130, 259, 162, 259, 250, 237,
            264, 124, 264, 104, 238
        ]));
        (0, Ink_1.texture)(c, 119, 113, 118, 128, 290, 'rgba(255,222,167,0.12)');
        c.save();
        c.strokeStyle = '#947147';
        c.lineWidth = 0.9;
        for (let i = 0; i < 3; i++) {
            c.beginPath();
            c.arc(178, 161, 37 + i * 4, Math.PI * 1.07, Math.PI * 1.94);
            c.stroke();
        }
        c.restore();
        for (let i = 0; i < 3; i++) {
            const x = 158 + i * 19;
            (0, Ink_1.poly)(c, [x, 103, x + 2, 108, x + 7, 109, x + 2, 111, x, 116, x - 2, 111, x - 7, 109, x - 2, 108], '#e3c48b');
        }
        for (let i = 0; i < this.rails.length; i++) {
            const s = this.rails[i];
            (0, Ink_1.line)(c, s.ax, s.ay, s.bx, s.by, '#36282e', s.r * 2 + 2);
            (0, Ink_1.line)(c, s.ax, s.ay - 1, s.bx, s.by - 1, '#b69266', s.r * 2);
            (0, Ink_1.line)(c, s.ax, s.ay - 2, s.bx, s.by - 2, '#e3c49a', 1);
        }
        for (let j = 0; j < 2; j++) {
            const x = 136 + j * 85;
            (0, Ink_1.poly)(c, [x - 6, 194, x + 7, 206, x - 1, 205, x + 2, 215, x - 8, 202, x - 2, 203], '#dc9576');
        }
        for (let k = 0; k < 6; k++) {
            (0, Ink_1.line)(c, 245, 245 + k * 2, 253, 244 + k * 2, '#b7a795', 1);
        }
        (0, Ink_1.line)(c, 239, 130, 259, 150, '#bba485', 1.5);
        (0, Ink_1.disk)(c, 258, 149, 2, '#ddc398');
        (0, Ink_1.line)(c, 168, 266, 192, 266, '#ba826a', 1);
    }
    paint(c) {
        for (let i = 0; i < this.bumpers.length; i++) {
            const o = this.bumpers[i];
            (0, Ink_1.disk)(c, o.x + 1, o.y + 2, o.r + 2, '#30232c');
            (0, Ink_1.disk)(c, o.x, o.y, o.r + 1, '#b99256');
            (0, Ink_1.disk)(c, o.x, o.y - 1, o.r - 1, this.heat[i] > 0 ? '#f1ae7b' : '#ae515b');
            (0, Ink_1.ring)(c, o.x, o.y - 1, o.r - 3, '#df9091', 1);
            (0, Ink_1.disk)(c, o.x, o.y - 2, o.r - 5, '#d59576');
            (0, Ink_1.ring)(c, o.x, o.y - 2, o.r - 6.8, '#f1cca0', 0.9);
            (0, Ink_1.disk)(c, o.x - 2, o.y - 4, 1.4, '#fff2cf');
        }
        for (let j = 0; j < this.flippers.length; j++) {
            const f = this.flippers[j];
            const s = f.rail;
            (0, Ink_1.line)(c, s.ax, s.ay, s.bx, s.by, '#e2b482', 7);
            (0, Ink_1.line)(c, s.ax, s.ay - 0.6, s.bx, s.by - 0.6, '#ad4c55', 4);
            (0, Ink_1.disk)(c, f.x, 250, 4.8, '#c89e72');
            (0, Ink_1.disk)(c, f.x, 250, 2.1, '#654d48');
        }
        if (this.ball.speed > 160) {
            (0, Ink_1.line)(c, this.ball.x - this.ball.vx * 0.024, this.ball.y - this.ball.vy * 0.024, this.ball.x, this.ball.y, 'rgba(251,223,174,0.33)', 4);
        }
        (0, Ink_1.sphere)(c, this.ball.x, this.ball.y, this.ball.r, '#b5c2c7', '#35434d');
    }
}
exports.Pinball = Pinball;

},
"/game/Pool":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Pool = void 0;
const Game_1 = require("./Game");
const Physics_1 = require("./Physics");
const Ink_1 = require("../graphics/Ink");
const PAINT = ['#f5e9cc', '#e6a333', '#4083af', '#c34846', '#8861a1', '#e17a38', '#43836b'];
const SHADE = ['#8d927c', '#8d531c', '#173957', '#6e2927', '#46334e', '#884621', '#224b40'];
const HOLES = [41, 111, 180, 109, 319, 111, 41, 249, 180, 251, 319, 249];
const BALL_R = 6.8;
class Pool extends Game_1.Game {
    constructor() {
        super();
        this.balls = [];
        this.rails = [
            new Physics_1.Rail(54, 112, 167, 112, 1),
            new Physics_1.Rail(193, 112, 306, 112, 1),
            new Physics_1.Rail(54, 248, 167, 248, 1),
            new Physics_1.Rail(193, 248, 306, 248, 1),
            new Physics_1.Rail(42, 126, 42, 234, 1),
            new Physics_1.Rail(318, 126, 318, 234, 1)
        ];
        this.aim = new Physics_1.PullShot();
        this.shots = 0;
        this.sunk = 0;
        this.moving = false;
        this.scratch = false;
        this.balls.push(new Physics_1.Disk(109, 180, BALL_R));
        for (let col = 0; col < 3; col++) {
            for (let row = 0; row <= col; row++) {
                this.balls.push(new Physics_1.Disk(221 + col * 11.94, 180 + (row - col / 2) * 13.8, BALL_R));
            }
        }
    }
    status() {
        return '进袋 ' + this.sunk + '/6    ' + this.shots + ' 杆';
    }
    tip() {
        if (this.scratch) {
            return '白球落袋，加罚一杆';
        }
        if (this.moving) {
            return '球停稳后继续';
        }
        if (this.aim.active) {
            return '松手出杆';
        }
        return '反拉出杆 · 表冠微调';
    }
    awake() {
        return this.moving || this.ripples.length > 0;
    }
    down(x, y) {
        if (!this.moving) {
            this.aim.begin(x, y, y >= 278);
        }
    }
    move(x, y) {
        this.aim.move(x, y);
    }
    up(x, y) {
        if (!this.moving && this.aim.release(x, y, this.balls[0], 372)) {
            this.shots++;
            this.moving = true;
            this.scratch = false;
            this.signal(Game_1.Cue.Tap, Math.min(1, this.balls[0].speed / 372));
        }
    }
    cancel() {
        this.aim.cancel();
    }
    crown(deg) {
        if (!this.moving) {
            this.aim.crown(deg);
        }
    }
    pocket(b, i, px, py) {
        b.live = false;
        b.vx = 0;
        b.vy = 0;
        this.burst(px, py, i === 0 ? '#f07868' : '#f5d694', 0.75);
        if (i === 0) {
            this.scratch = true;
            this.shots++;
            this.signal(Game_1.Cue.Miss);
        }
        else {
            this.sunk++;
            this.signal(Game_1.Cue.Pocket);
        }
    }
    spotWhite() {
        for (let i = 0; i < 120; i++) {
            const x = 109 + (i % 11) * 16;
            const y = 180 + (i === 0 ? 0 : ((Math.floor(i / 11) % 7) - 3) * 17);
            let free = true;
            for (let j = 1; j < this.balls.length; j++) {
                const b = this.balls[j];
                if (b.live && (0, Physics_1.length)(b.x - x, b.y - y) < 2 * BALL_R + 1) {
                    free = false;
                    break;
                }
            }
            if (free) {
                this.balls[0].place(x, y);
                return;
            }
        }
    }
    step(dt) {
        if (!this.moving || this.result.length > 0) {
            return;
        }
        for (let i = 0; i < this.balls.length; i++) {
            const b = this.balls[i];
            if (!b.live) {
                continue;
            }
            b.advance(dt);
            let nearest = 0;
            let distance = 1000;
            for (let p = 0; p < HOLES.length; p += 2) {
                const d = (0, Physics_1.length)(b.x - HOLES[p], b.y - HOLES[p + 1]);
                if (d < distance) {
                    distance = d;
                    nearest = p;
                }
            }
            if (distance < 10.4 || b.x < 34 || b.x > 326 || b.y < 102 || b.y > 258) {
                this.pocket(b, i, HOLES[nearest], HOLES[nearest + 1]);
                continue;
            }
            for (let j = 0; j < this.rails.length; j++) {
                const impact = (0, Physics_1.bank)(b, this.rails[j], 0.82);
                if (impact > 48) {
                    this.signal(Game_1.Cue.Tap, Math.min(1, impact / 285));
                }
            }
            b.resist(37, 0.22, dt);
        }
        let active = false;
        for (let i = 0; i < this.balls.length; i++) {
            const a = this.balls[i];
            if (!a.live) {
                continue;
            }
            for (let j = i + 1; j < this.balls.length; j++) {
                const impact = (0, Physics_1.collide)(a, this.balls[j], 0.96);
                if (impact > 45) {
                    this.signal(Game_1.Cue.Hit, Math.min(1, impact / 285));
                }
            }
            if (a.speed > 0) {
                active = true;
            }
        }
        if (!active) {
            this.moving = false;
            if (this.sunk === 6) {
                this.record = this.shots;
                this.eligible = true;
                this.result = '漂亮的清台';
                this.summary = '6 球入袋，共 ' + this.shots + ' 杆';
                this.signal(Game_1.Cue.Win);
            }
            else if (this.scratch) {
                this.spotWhite();
                this.scratch = false;
            }
        }
    }
    base(c, stamp) {
        (0, Ink_1.backdrop)(c, '#203d36', '#071614');
        (0, Ink_1.plate)(c, 29, 99, 302, 162, 14, '#111913', '#5e5943');
        (0, Ink_1.plate)(c, 31, 100, 298, 158, 12, '#6f4e38', '#b19568');
        stamp(c, new Ink_1.MaterialLayer(Ink_1.Surface.Walnut, 32, 101, 296, 156, 0.72, [36, 102, 324, 102, 328, 107, 328, 251, 323, 256, 37, 256, 32, 251, 32, 107]));
        (0, Ink_1.plate)(c, 34, 103, 292, 151, 9, '#58432f', '#947853');
        (0, Ink_1.plate)(c, 38, 107, 284, 146, 7, '#24746b', '#aba079');
        const cloth = c.createLinearGradient(44, 115, 313, 250);
        cloth.addColorStop(0, '#387f73');
        cloth.addColorStop(0.55, '#256f65');
        cloth.addColorStop(1, '#19584f');
        c.fillStyle = cloth;
        c.fillRect(42, 112, 276, 136);
        stamp(c, new Ink_1.MaterialLayer(Ink_1.Surface.Felt, 42, 112, 276, 136, 0.58));
        (0, Ink_1.texture)(c, 42, 112, 276, 136, 190, 'rgba(238,248,198,0.12)');
        for (let i = 0; i < 6; i++) {
            const s = this.rails[i];
            (0, Ink_1.line)(c, s.ax, s.ay, s.bx, s.by, '#123f35', 5.4);
            (0, Ink_1.line)(c, s.ax, s.ay - 0.7, s.bx, s.by - 0.7, '#4d9280', 1.8);
        }
        for (let p = 0; p < HOLES.length; p += 2) {
            const x = HOLES[p];
            const y = HOLES[p + 1];
            (0, Ink_1.disk)(c, x, y, 10.3, '#a98b56');
            (0, Ink_1.disk)(c, x, y, 8.7, '#272923');
            (0, Ink_1.disk)(c, x, y + 0.8, 7.2, '#101813');
        }
        for (let i = 1; i < 8; i++) {
            if (i === 4) {
                continue;
            }
            const x = 42 + i * 34.5;
            (0, Ink_1.poly)(c, [x - 2.5, 104.5, x, 103.1, x + 2.5, 104.5, x, 105.9], '#e3cf9f');
            (0, Ink_1.poly)(c, [x - 2.5, 255, x, 253.6, x + 2.5, 255, x, 256.4], '#e3cf9f');
        }
        for (let k = 0; k < 2; k++) {
            const x = 35 + k * 290;
            for (let j = 1; j <= 3; j++) {
                (0, Ink_1.disk)(c, x, 112 + j * 34, 1.2, '#d6bf91');
            }
        }
        (0, Ink_1.ring)(c, 109, 180, 1.3, '#abc6a3', 0.7);
        (0, Ink_1.disk)(c, 221, 180, 1.1, '#a4bba1');
    }
    guide(c) {
        const b = this.balls[0];
        const a = this.aim.angle;
        const nx = Math.cos(a);
        const ny = Math.sin(a);
        let t = 310;
        let hit = -1;
        if (nx > 0.001) {
            t = Math.min(t, (318 - BALL_R - b.x) / nx);
        }
        else if (nx < -0.001) {
            t = Math.min(t, (42 + BALL_R - b.x) / nx);
        }
        if (ny > 0.001) {
            t = Math.min(t, (248 - BALL_R - b.y) / ny);
        }
        else if (ny < -0.001) {
            t = Math.min(t, (112 + BALL_R - b.y) / ny);
        }
        for (let i = 1; i < this.balls.length; i++) {
            const o = this.balls[i];
            if (!o.live) {
                continue;
            }
            const dx = o.x - b.x;
            const dy = o.y - b.y;
            const along = dx * nx + dy * ny;
            const cross = dx * ny - dy * nx;
            const d = 4 * BALL_R * BALL_R - cross * cross;
            if (d < 0 || along <= 0) {
                continue;
            }
            const impact = along - Math.sqrt(d);
            if (impact > 0 && impact < t) {
                t = impact;
                hit = i;
            }
        }
        t = Math.max(0, t);
        const ex = b.x + t * nx;
        const ey = b.y + t * ny;
        c.save();
        c.setLineDash([3, 4]);
        (0, Ink_1.line)(c, b.x + nx * 8, b.y + ny * 8, ex, ey, 'rgba(248,242,204,0.7)', 1);
        c.restore();
        (0, Ink_1.ring)(c, ex, ey, BALL_R, 'rgba(255,239,192,0.64)', 0.85);
        if (hit > 0) {
            const o = this.balls[hit];
            const d = Math.max(0.1, (0, Physics_1.length)(o.x - ex, o.y - ey));
            (0, Ink_1.line)(c, o.x, o.y, o.x + ((o.x - ex) / d) * 26, o.y + ((o.y - ey) / d) * 26, '#f6d79c', 1.3);
        }
        const gap = 9 + this.aim.power * 15;
        c.save();
        c.translate(b.x, b.y);
        c.rotate(a);
        (0, Ink_1.poly)(c, [-gap, -1.15, -gap - 56, -2.5, -gap - 56, 2.5, -gap, 1.15], '#c49a62', '#6a513c', 0.6);
        (0, Ink_1.line)(c, -gap - 3, -0.55, -gap - 50, -1.15, '#f1d2a1', 1.1);
        (0, Ink_1.line)(c, -gap, 0, -gap - 2.5, 0, '#92c9c9', 2.6);
        c.restore();
    }
    paint(c) {
        if (this.balls[0].live && !this.moving) {
            this.guide(c);
        }
        for (let i = 0; i < this.balls.length; i++) {
            const b = this.balls[i];
            if (!b.live) {
                continue;
            }
            (0, Ink_1.sphere)(c, b.x, b.y, BALL_R, PAINT[i], SHADE[i]);
            if (i > 0) {
                const ox = Math.sin(b.roll) * 1.65;
                const oy = Math.cos(b.roll) * 0.78;
                (0, Ink_1.disk)(c, b.x + ox, b.y + oy, 3.15, '#f4e5c5');
                (0, Ink_1.label)(c, String(i), b.x + ox, b.y + oy + 0.3, 5.7, '#2b352c', true);
            }
        }
        (0, Ink_1.powerBar)(c, this.aim.power, this.aim.active, Ink_1.GOLD);
    }
}
exports.Pool = Pool;

},
"/game/Space":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Space = void 0;
const Game_1 = require("./Game");
const Physics_1 = require("./Physics");
const Ink_1 = require("../graphics/Ink");
class Rock extends Physics_1.Disk {
    constructor(x, y, r, random) {
        super(x, y, r, (r * r) / 65);
        this.points = [];
        this.angle = random.next() * Ink_1.TAU;
        this.spin = (random.next() - 0.5) * 1.9;
        this.cracked = r > 14;
        for (let j = 0; j < 9; j++) {
            this.points.push(0.76 + 0.24 * random.next());
        }
    }
}
class Bolt extends Physics_1.Disk {
    constructor(x, y, vx) {
        super(x, y, 2.1);
        this.remaining = 1;
        this.vx = vx;
        this.vy = -330;
    }
}
class Space extends Game_1.Game {
    constructor() {
        super();
        this.ship = new Physics_1.Disk(180, 245, 9, 1.4);
        this.rocks = [];
        this.bolts = [];
        this.random = new Physics_1.Random(93229);
        this.wave = 1;
        this.score = 0;
        this.hull = 3;
        this.held = false;
        this.started = false;
        this.tx = 180;
        this.ty = 245;
        this.fx = 0;
        this.fy = 0;
        this.anchorX = 180;
        this.anchorY = 245;
        this.invincible = 1.2;
        this.shotClock = 0;
        this.waveWait = 0;
        this.time = 0;
        this.spawnWave();
    }
    spawnWave() {
        const count = this.wave + 2;
        for (let i = 0; i < count; i++) {
            const r = 14.9 + this.random.next() * 4.8;
            const b = new Rock(64 + i * (232 / (count - 1)), 90 + (i % 2) * 26, r, this.random);
            b.vx = (this.random.next() - 0.5) * (24 + this.wave * 6);
            b.vy = 22 + this.wave * 3 + this.random.next() * 10;
            this.rocks.push(b);
        }
        this.waveWait = 0;
    }
    status() {
        return '航段 ' + this.wave + '/3    护盾 ' + this.hull + '    ' + this.score + ' 分';
    }
    tip() {
        return this.held ? '拖动闪避 · 持续开火' : '按住开火，拖动飞船';
    }
    awake() {
        return this.started && this.result.length === 0;
    }
    down(x, y) {
        this.held = true;
        this.started = true;
        this.fx = x;
        this.fy = y;
        this.anchorX = this.ship.x;
        this.anchorY = this.ship.y;
        this.tx = this.ship.x;
        this.ty = this.ship.y;
    }
    move(x, y) {
        if (!this.held) {
            return;
        }
        this.tx = (0, Physics_1.limit)(this.anchorX + (x - this.fx) * 1.27, 49, 311);
        this.ty = (0, Physics_1.limit)(this.anchorY + (y - this.fy) * 1.13, 105, 275);
    }
    up(x, y) {
        this.cancel();
    }
    cancel() {
        this.held = false;
        this.tx = this.ship.x;
        this.ty = this.ship.y;
    }
    destroy(rock) {
        rock.live = false;
        this.score += rock.cracked ? 35 : 65;
        this.burst(rock.x, rock.y, '#ffcd8c', rock.cracked ? 1.3 : 0.8);
        this.signal(Game_1.Cue.Hit);
        if (rock.cracked) {
            for (let side = -1; side <= 1; side += 2) {
                const shard = new Rock(rock.x + side * 7, rock.y, 8.8, this.random);
                shard.vx = rock.vx * 0.6 + side * (28 + this.random.next() * 12);
                shard.vy = rock.vy * 0.8 + 12;
                this.rocks.push(shard);
            }
        }
    }
    finish(won) {
        this.result = won ? '航线已打通' : '护盾耗尽';
        if (won) {
            this.score += this.hull * 100;
        }
        this.summary = '抵达第 ' + this.wave + ' 航段，得 ' + this.score + ' 分';
        this.eligible = this.score > 0;
        this.record = this.score;
        this.signal(won ? Game_1.Cue.Win : Game_1.Cue.Miss);
        this.held = false;
    }
    step(dt) {
        if (!this.started || this.result.length > 0) {
            return;
        }
        this.time += dt;
        this.invincible = Math.max(0, this.invincible - dt);
        const s = this.ship;
        s.vx += ((this.tx - s.x) * 85 - s.vx * 14) * dt;
        s.vy += ((this.ty - s.y) * 85 - s.vy * 14) * dt;
        s.cap(360);
        s.advance(dt);
        s.y = (0, Physics_1.limit)(s.y, 96, 278);
        const extent = Math.min(136, Math.sqrt(Math.max(0, 151 * 151 - (s.y - 180) * (s.y - 180))));
        s.x = (0, Physics_1.limit)(s.x, 180 - extent, 180 + extent);
        this.shotClock = Math.max(0, this.shotClock - dt);
        if (this.held && this.shotClock <= 0) {
            this.bolts.push(new Bolt(s.x, s.y - 12, s.vx * 0.21));
            this.shotClock = 0.22;
            this.signal(Game_1.Cue.Laser);
        }
        for (let i = 0; i < this.rocks.length; i++) {
            const b = this.rocks[i];
            if (!b.live) {
                continue;
            }
            b.advance(dt);
            b.angle += b.spin * dt;
            if (b.x < 45 + b.r) {
                b.x = 45 + b.r;
                b.vx = Math.abs(b.vx);
            }
            if (b.x > 315 - b.r) {
                b.x = 315 - b.r;
                b.vx = -Math.abs(b.vx);
            }
            if (b.y > 292 + b.r) {
                b.y = 80 - b.r;
                b.x = 65 + this.random.next() * 230;
                b.vy = Math.max(26, Math.abs(b.vy));
            }
            if (b.y < 60 - b.r) {
                b.y = 60 - b.r;
                b.vy = Math.abs(b.vy);
            }
            for (let j = 0; j < i; j++) {
                (0, Physics_1.collide)(b, this.rocks[j], 0.83);
            }
            if (this.invincible <= 0 && (0, Physics_1.length)(b.x - s.x, b.y - s.y) < b.r + s.r) {
                (0, Physics_1.collide)(s, b, 0.76);
                this.hull--;
                this.invincible = 1.8;
                this.burst(s.x, s.y, '#f4ac9d', 1.5);
                this.signal(Game_1.Cue.Miss);
                if (this.hull <= 0) {
                    this.finish(false);
                    return;
                }
            }
        }
        for (let i = this.bolts.length - 1; i >= 0; i--) {
            const bolt = this.bolts[i];
            bolt.advance(dt);
            bolt.remaining -= dt;
            for (let j = 0; j < this.rocks.length; j++) {
                const r = this.rocks[j];
                if (!r.live) {
                    continue;
                }
                if ((0, Physics_1.length)(r.x - bolt.x, r.y - bolt.y) < r.r + bolt.r) {
                    this.destroy(r);
                    bolt.live = false;
                    break;
                }
            }
            if (!bolt.live || bolt.y < 61 || bolt.remaining <= 0) {
                this.bolts.splice(i, 1);
            }
        }
        for (let i = this.rocks.length - 1; i >= 0; i--) {
            if (!this.rocks[i].live) {
                this.rocks.splice(i, 1);
            }
        }
        if (this.rocks.length === 0) {
            this.waveWait += dt;
            if (this.waveWait >= 0.65) {
                if (this.wave === 3) {
                    this.finish(true);
                }
                else {
                    this.wave++;
                    this.invincible = 1.1;
                    this.spawnWave();
                }
            }
        }
    }
    base(c, stamp) {
        (0, Ink_1.backdrop)(c, '#23364e', '#0b1225');
        stamp(c, new Ink_1.MaterialLayer(Ink_1.Surface.Night, 0, 0, 360, 360, 0.78));
        const gen = new Physics_1.Random(16417);
        for (let i = 0; i < 49; i++) {
            const x = gen.next() * 360;
            const y = gen.next() * 360;
            const rad = 0.35 + gen.next() * 0.9;
            (0, Ink_1.disk)(c, x, y, rad, i % 4 === 0 ? '#f7dcc1' : '#879bac');
            if (i % 23 === 0) {
                (0, Ink_1.line)(c, x - 3, y, x + 3, y, '#c3d5d6', 0.7);
                (0, Ink_1.line)(c, x, y - 3, x, y + 3, '#c3d5d6', 0.7);
            }
        }
        c.save();
        c.translate(272, 139);
        c.rotate(-0.42);
        c.strokeStyle = '#4d6078';
        c.lineWidth = 0.7;
        c.beginPath();
        c.ellipse(0, 0, 30, 6, 0, 0, Ink_1.TAU);
        c.stroke();
        (0, Ink_1.disk)(c, 0, 0, 14, '#354761');
        c.beginPath();
        c.arc(0, 0, 13.5, 3.37, 5.4);
        c.strokeStyle = '#8993a2';
        c.stroke();
        c.restore();
    }
    rock(c, b) {
        c.save();
        c.translate(b.x, b.y);
        c.rotate(b.angle);
        c.beginPath();
        for (let i = 0; i < 9; i++) {
            const a = (i * Ink_1.TAU) / 9;
            const r = b.r * b.points[i];
            const x = Math.cos(a) * r;
            const y = Math.sin(a) * r;
            if (i === 0) {
                c.moveTo(x, y);
            }
            else {
                c.lineTo(x, y);
            }
        }
        c.closePath();
        const g = c.createLinearGradient(-b.r, -b.r, b.r, b.r);
        g.addColorStop(0, '#c3bdad');
        g.addColorStop(0.48, '#778696');
        g.addColorStop(1, '#303f53');
        c.fillStyle = g;
        c.fill();
        c.strokeStyle = '#8897a4';
        c.lineWidth = 0.85;
        c.stroke();
        (0, Ink_1.poly)(c, [-b.r * 0.7, 0, -b.r * 0.12, -b.r * 0.47, b.r * 0.34, -b.r * 0.19, -b.r * 0.17, 0.1 * b.r], 'rgba(225,225,206,0.28)');
        (0, Ink_1.disk)(c, b.r * 0.18, b.r * 0.22, b.r * 0.21, '#455464');
        c.restore();
    }
    paint(c) {
        for (let i = 0; i < this.rocks.length; i++) {
            this.rock(c, this.rocks[i]);
        }
        for (let i = 0; i < this.bolts.length; i++) {
            const b = this.bolts[i];
            (0, Ink_1.line)(c, b.x, b.y + 7, b.x, b.y, '#d66b48', 3.4);
            (0, Ink_1.line)(c, b.x, b.y + 4, b.x, b.y, '#fff0ac', 1.7);
        }
        const s = this.ship;
        c.save();
        c.translate(s.x, s.y);
        c.rotate((0, Physics_1.limit)(s.vx / 700, -0.3, 0.3));
        const flame = 9 + Math.sin(this.time * 38) * 3 + (this.held ? 4 : 0);
        (0, Ink_1.poly)(c, [-3.6, 9, 0, 9 + flame, 3.6, 9], '#ec7542');
        (0, Ink_1.poly)(c, [-2, 9, 0, 12 + flame * 0.4, 2, 9], '#fce4a0');
        (0, Ink_1.poly)(c, [0, -16, 4, -5, 13, 8, 12, 11, 4, 7, 3, 11, -3, 11, -4, 7, -12, 11, -13, 8, -4, -5], '#d9d5c5', '#465362', 1);
        (0, Ink_1.poly)(c, [-11, 7, -5, 2, -5, 6, -11, 10], '#c44e39');
        (0, Ink_1.poly)(c, [11, 7, 5, 2, 5, 6, 11, 10], '#c44e39');
        (0, Ink_1.poly)(c, [0, -10, 2.8, -4, 2, 2, -2, 2, -2.8, -4], '#5fa2b0', '#243f51', 0.8);
        if (this.invincible > 0 && this.started) {
            (0, Ink_1.ring)(c, 0, 0, 18, 'rgba(144,213,227,0.61)', 1.1);
        }
        c.restore();
    }
}
exports.Space = Space;

},
"/game/StoneTable":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.StoneTable = void 0;
const Game_1 = require("./Game");
const Feedback_1 = require("./Feedback");
const Physics_1 = require("./Physics");
const BoardRules_1 = require("./BoardRules");
const Ink_1 = require("../graphics/Ink");
const TOP = 78;
const SIDE = 204;
const LEFT = 78;
class Position {
    constructor(cells, last, hands) {
        this.cells = cells.slice();
        this.last = last;
        this.hands = hands;
    }
}
class StoneTable extends Game_1.Game {
    constructor(reversi) {
        super();
        this.legal = [];
        this.selected = -1;
        this.last = -1;
        this.hands = 0;
        this.player = 1;
        this.history = [];
        this.winning = [];
        this.pendingEnd = -1;
        this.wait = 0;
        this.motion = 1;
        this.velocity = 0;
        this.flipped = [];
        this.gesture = 0;
        this.fingerX = 0;
        this.fingerY = 0;
        this.anchorX = 0;
        this.anchorY = 0;
        this.crownDelta = 0;
        this.pass = false;
        this.black = 0;
        this.white = 0;
        this.timber = new Ink_1.MaterialLayer(Ink_1.Surface.Maple, 67, 67, 226, 226, 0.89);
        this.felt = new Ink_1.MaterialLayer(Ink_1.Surface.Felt, 74, 74, 212, 212, 0.43);
        this.reversi = reversi;
        this.n = reversi ? 8 : 11;
        this.cells = new Array(this.n * this.n).fill(0);
        if (reversi) {
            this.cells[27] = 2;
            this.cells[28] = 1;
            this.cells[35] = 1;
            this.cells[36] = 2;
        }
        this.refreshLegal();
    }
    get drawsOwnHud() {
        return true;
    }
    get spacing() {
        return SIDE / (this.reversi ? this.n : this.n - 1);
    }
    center(i, horizontal) {
        return ((horizontal ? LEFT : TOP) +
            ((horizontal ? i % this.n : Math.floor(i / this.n)) + (this.reversi ? 0.5 : 0)) * this.spacing);
    }
    name(i) {
        return String.fromCharCode(65 + (i % this.n)) + (Math.floor(i / this.n) + 1);
    }
    refreshLegal() {
        this.legal = (0, BoardRules_1.choices)(this.cells, this.n, this.player, this.reversi);
        this.crownDelta = 0;
        this.black = this.cells.filter((p) => p === 1).length;
        this.white = this.cells.filter((p) => p === 2).length;
    }
    status() {
        if (this.pendingEnd >= 0) {
            return this.pendingEnd === 0 ? '和棋' : this.pendingEnd === 1 ? '黑方获胜' : '白方获胜';
        }
        if (this.pass) {
            return this.player === 1 ? '白方无棋，你继续' : '黑方无棋，白方继续';
        }
        if (this.player === 2) {
            return '白方思考中';
        }
        if (this.selected >= 0) {
            return '黑方预选 ' + this.name(this.selected);
        }
        return this.reversi ? '黑 ' + this.black + '   白 ' + this.white : '点选或慢拖微调';
    }
    tip() {
        return '松手只预选，点落子确认';
    }
    awake() {
        return !this.result && (this.wait > 0 || this.motion !== 1 || this.velocity !== 0);
    }
    selectAt(x, y) {
        const offset = this.reversi ? 0.5 : 0;
        const col = Math.round((x - LEFT) / this.spacing - offset), row = Math.round((y - TOP) / this.spacing - offset);
        if (col < 0 || row < 0 || col >= this.n || row >= this.n) {
            return;
        }
        const cell = row * this.n + col;
        if (this.selected === cell) {
            return;
        }
        this.selected = cell;
        this.pulse.offer(Feedback_1.TouchFeel.Tick, this.legal.indexOf(cell) >= 0 ? 0.5 : 0.25);
    }
    down(x, y) {
        this.gesture = 0;
        if (this.pendingEnd >= 0) {
            return;
        }
        if (y >= 292 && y <= 338) {
            if (x > 75 && x < 158) {
                this.gesture = 2;
            }
            if (x >= 162 && x < 272) {
                this.gesture = 3;
            }
            return;
        }
        if (this.player === 1 && x >= 65 && x <= 295 && y >= 65 && y <= 291) {
            this.gesture = 1;
            this.selectAt(x, y);
            this.fingerX = x;
            this.fingerY = y;
            this.anchorX = this.selected >= 0 ? this.center(this.selected, true) : x;
            this.anchorY = this.selected >= 0 ? this.center(this.selected, false) : y;
        }
    }
    move(x, y) {
        if (this.gesture === 1) {
            // Relative slow movement makes a cell wider than the finger's precision.
            this.selectAt((0, Physics_1.limit)(this.anchorX + (x - this.fingerX) * 0.46, LEFT, LEFT + SIDE), (0, Physics_1.limit)(this.anchorY + (y - this.fingerY) * 0.46, TOP, TOP + SIDE));
        }
    }
    up(x, y) {
        const g = this.gesture;
        if (g === 1) {
            this.move(x, y);
            this.gesture = 0;
            return;
        }
        this.gesture = 0;
        if (y < 292 || y > 338) {
            return;
        }
        if (g === 2 && x > 75 && x < 158) {
            this.undo();
        }
        if (g === 3 &&
            x >= 162 &&
            x < 272 &&
            this.player === 1 &&
            this.legal.indexOf(this.selected) >= 0) {
            this.history.push(new Position(this.cells, this.last, this.hands));
            this.place(this.selected);
        }
    }
    cancel() {
        this.gesture = 0;
        this.crownDelta = 0;
    }
    crown(degrees) {
        if (this.player !== 1 || this.pendingEnd >= 0 || this.legal.length === 0) {
            return;
        }
        this.crownDelta += degrees;
        const steps = Math.trunc(this.crownDelta / 8);
        if (!steps) {
            return;
        }
        this.crownDelta -= steps * 8;
        let ix = this.legal.indexOf(this.selected);
        if (ix < 0) {
            ix = this.legal.indexOf(this.reversi ? this.legal[0] : Math.floor(this.cells.length / 2));
            if (ix < 0) {
                ix = 0;
            }
        }
        else {
            ix = (((ix + steps) % this.legal.length) + this.legal.length) % this.legal.length;
        }
        this.selected = this.legal[ix];
        this.pulse.offer(Feedback_1.TouchFeel.Tick, 0.5);
    }
    undo() {
        const old = this.history.pop();
        if (old === undefined) {
            return;
        }
        this.cells = old.cells;
        this.last = old.last;
        this.hands = old.hands;
        this.player = 1;
        this.selected = -1;
        this.wait = 0;
        this.motion = 1;
        this.velocity = 0;
        this.flipped = [];
        this.pass = false;
        this.refreshLegal();
        this.signal(Game_1.Cue.Tap, 0.54, Feedback_1.TouchFeel.Turn);
    }
    place(at) {
        const who = this.player;
        this.pass = false;
        this.flipped = this.reversi ? (0, BoardRules_1.captures)(this.cells, this.n, at, who) : [];
        this.cells[at] = who;
        for (const i of this.flipped) {
            this.cells[i] = who;
        }
        this.last = at;
        this.selected = -1;
        this.motion = 0;
        this.velocity = 0;
        if (who === 1) {
            this.hands++;
        }
        this.signal(this.reversi ? Game_1.Cue.Flip : Game_1.Cue.Tap, who === 1 ? 0.86 : 0.53, this.reversi ? Feedback_1.TouchFeel.Turn : Feedback_1.TouchFeel.Stone);
        this.winning = this.reversi ? [] : (0, BoardRules_1.fiveLine)(this.cells, this.n, at, who);
        this.player = 3 - who;
        this.refreshLegal();
        if (this.winning.length > 0) {
            this.pendingEnd = who;
        }
        else if (this.legal.length === 0) {
            if (this.reversi) {
                this.player = who;
                this.refreshLegal();
                this.pass = this.legal.length > 0;
            }
            if (this.legal.length === 0) {
                this.pendingEnd = this.reversi
                    ? this.black === this.white
                        ? 0
                        : this.black > this.white
                            ? 1
                            : 2
                    : 0;
            }
        }
        this.wait = this.pendingEnd >= 0 ? 1.0 : this.player === 2 ? 0.52 : 0;
    }
    step(dt) {
        if (this.result.length > 0) {
            return;
        }
        if (this.motion !== 1 || this.velocity !== 0) {
            this.velocity += ((1 - this.motion) * 315 - this.velocity * 25) * dt;
            this.motion += this.velocity * dt;
            if (Math.abs(this.motion - 1) < 0.002 && Math.abs(this.velocity) < 0.06) {
                this.motion = 1;
                this.velocity = 0;
            }
        }
        if (this.wait <= 0) {
            return;
        }
        this.wait = Math.max(0, this.wait - dt);
        if (this.wait > 0) {
            return;
        }
        if (this.pendingEnd >= 0) {
            this.result = this.pendingEnd === 1 ? '你赢了' : this.pendingEnd === 2 ? '白方获胜' : '和棋';
            this.summary = this.reversi
                ? '黑 ' + this.black + ' 子  ·  白 ' + this.white + ' 子'
                : '你共落下 ' + this.hands + ' 手';
            this.eligible = this.pendingEnd === 1;
            this.record = this.reversi ? this.black : this.hands;
            this.signal(this.pendingEnd === 1 ? Game_1.Cue.Win : this.pendingEnd === 2 ? Game_1.Cue.Miss : Game_1.Cue.Pocket);
        }
        else if (this.player === 2) {
            const at = (0, BoardRules_1.chooseWhite)(this.cells, this.n, this.legal, this.reversi);
            if (at >= 0) {
                this.place(at);
            }
        }
    }
    base(c, stamp) {
        (0, Ink_1.backdrop)(c, this.reversi ? '#253d39' : '#42372d', '#090a0c');
        (0, Ink_1.plate)(c, 63, 64, 234, 233, 11, this.reversi ? '#1d2826' : '#493320', this.reversi ? '#889990' : '#cba974');
        (0, Ink_1.plate)(c, 67, 67, 226, 226, 7, this.reversi ? '#31615a' : '#d4a568');
        stamp(c, this.reversi ? this.felt : this.timber);
        if (this.reversi) {
            for (let y = 0; y < 8; y++) {
                for (let x = 0; x < 8; x++) {
                    if ((x + y) % 2 === 0) {
                        c.fillStyle = 'rgba(156,199,172,0.10)';
                        c.fillRect(LEFT + x * this.spacing, TOP + y * this.spacing, this.spacing, this.spacing);
                    }
                }
            }
        }
        const n = this.reversi ? this.n + 1 : this.n;
        for (let i = 0; i < n; i++) {
            const pos = i * this.spacing;
            const ink = this.reversi ? '#142d2b' : '#655137';
            (0, Ink_1.line)(c, LEFT + pos, TOP, LEFT + pos, TOP + SIDE, ink, i === 0 || i === n - 1 ? 1.4 : 0.85);
            (0, Ink_1.line)(c, LEFT, TOP + pos, LEFT + SIDE, TOP + pos, ink, i === 0 || i === n - 1 ? 1.4 : 0.85);
        }
        if (!this.reversi) {
            for (const cell of [36, 40, 60, 80, 84]) {
                (0, Ink_1.disk)(c, this.center(cell, true), this.center(cell, false), 2.05, '#5b422a');
            }
        }
    }
    piece(c, x, y, r, who, squash, elevation) {
        c.save();
        c.translate(x, y);
        c.scale(1, 0.76);
        (0, Ink_1.disk)(c, 1.1, 2.8, r * 0.99, 'rgba(12,18,16,0.40)');
        c.restore();
        c.save();
        c.translate(x, y - elevation);
        c.scale(1, Math.max(0.1, squash));
        (0, Ink_1.disk)(c, 0, 1.2, r, who === 1 ? '#161a1a' : '#a6a28c');
        const light = c.createRadialGradient(-r * 0.3, -r * 0.46, 0.08, 0, 0, r * 1.12);
        light.addColorStop(0, who === 1 ? '#69716f' : '#fffcef');
        light.addColorStop(0.38, who === 1 ? '#333b3b' : '#f2eddb');
        light.addColorStop(1, who === 1 ? '#101415' : '#c9c3ac');
        c.fillStyle = light;
        c.beginPath();
        c.arc(0, 0, r, 0, Ink_1.TAU);
        c.fill();
        c.restore();
    }
    selectionLens(c) {
        if (this.gesture !== 1 || this.selected < 0) {
            return;
        }
        const col = this.selected % this.n;
        const row = Math.floor(this.selected / this.n);
        const x = (0, Physics_1.limit)(this.fingerX, 117, 243);
        const y = this.fingerY > 160 ? Math.max(119, this.fingerY - 89) : Math.min(244, this.fingerY + 92);
        (0, Ink_1.plate)(c, x - 56, y - 53, 112, 103, 16, '#191a1e', '#f4d298');
        (0, Ink_1.label)(c, this.name(this.selected) + (this.legal.indexOf(this.selected) >= 0 ? '  可落子' : '  换个位置'), x, y - 39, 12, Ink_1.IVORY, true);
        for (let dy = -1; dy <= 1; dy++) {
            for (let dx = -1; dx <= 1; dx++) {
                const px = x + dx * 27;
                const py = y + 3 + dy * 25;
                const cx = col + dx;
                const cy = row + dy;
                if (cx < 0 || cy < 0 || cx >= this.n || cy >= this.n) {
                    continue;
                }
                (0, Ink_1.line)(c, px - 12, py, px + 12, py, '#968978', 0.9);
                (0, Ink_1.line)(c, px, py - 11, px, py + 11, '#968978', 0.9);
                const who = this.cells[cy * this.n + cx];
                if (who) {
                    this.piece(c, px, py, 10.1, who, 0.92, 0);
                }
            }
        }
        (0, Ink_1.ring)(c, x, y + 3, 12, this.legal.indexOf(this.selected) >= 0 ? '#ffe4a0' : '#f49877', 2.4);
    }
    paint(c, stamp, showLens = true) {
        (0, Ink_1.label)(c, this.reversi ? '翻面黑白棋' : '枫木五子棋', 169, 27, 16, '#fff9ef', true);
        (0, Ink_1.label)(c, this.status(), 167, 49, 13, '#f4d298', true);
        const valid = this.player === 1 && this.pendingEnd < 0 && this.legal.indexOf(this.selected) >= 0;
        if (this.reversi && this.player === 1 && this.pendingEnd < 0) {
            for (const cell of this.legal) {
                (0, Ink_1.disk)(c, this.center(cell, true), this.center(cell, false), 2.7, '#b7d7b2');
            }
        }
        for (let i = 0; i < this.cells.length; i++) {
            if (!this.cells[i]) {
                continue;
            }
            let who = this.cells[i];
            let squash = this.reversi ? 0.92 : 0.84;
            let lift = 0;
            if (i === this.last) {
                lift = (1 - this.motion) * 8;
            }
            else if (this.motion !== 1 && this.flipped.indexOf(i) >= 0) {
                const angle = Math.PI * (0, Physics_1.limit)(this.motion, 0, 1);
                squash *= Math.abs(Math.cos(angle));
                if (angle < Math.PI / 2) {
                    who = 3 - who;
                }
            }
            const x = this.center(i, true), y = this.center(i, false);
            this.piece(c, x, y, this.spacing * (this.reversi ? 0.424 : 0.437), who, squash, lift);
            if (i === this.last) {
                (0, Ink_1.ring)(c, x, y - lift, 2.8, who === 1 ? '#dfbd86' : '#97683e', 1.1);
            }
        }
        if (this.winning.length > 0) {
            const a = this.winning[0], b = this.winning[this.winning.length - 1];
            (0, Ink_1.line)(c, this.center(a, true), this.center(a, false), this.center(b, true), this.center(b, false), '#e3a448', 2.2);
        }
        if (this.selected >= 0 && this.pendingEnd < 0) {
            const x = this.center(this.selected, true), y = this.center(this.selected, false);
            if (valid) {
                c.save();
                c.globalAlpha = 0.51;
                this.piece(c, x, y, this.spacing * 0.42, 1, 0.86, 0);
                c.restore();
            }
            (0, Ink_1.ring)(c, x, y, this.spacing * 0.49, valid ? '#fff5bb' : '#d56844', 2);
        }
        (0, Ink_1.plate)(c, 86, 294, 70, 44, 22, this.gesture === 2 ? '#404146' : '#28292d');
        (0, Ink_1.label)(c, '悔棋', 121, 316, 15, this.history.length ? '#fff9ef' : '#a09e9b');
        (0, Ink_1.plate)(c, 162, 294, 108, 44, 22, valid ? (this.gesture === 3 ? '#d3ac6f' : '#f4d298') : '#303135');
        (0, Ink_1.label)(c, this.player === 2
            ? '白方回合'
            : this.selected >= 0
                ? valid
                    ? '落子  ' + this.name(this.selected)
                    : '请重新选点'
                : '先选棋位', 215, 316, 15, valid ? '#171410' : '#d2ccc2', true);
        if (showLens) {
            this.selectionLens(c);
        }
    }
}
exports.StoneTable = StoneTable;

},
"/game/Tiles":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Tiles = exports.TileDirection = void 0;
// Native adaptation of Gabriele Cirulli's 2048 (2014), distributed under MIT.
// The full upstream notice ships in resources/rawfile/licenses/2048-MIT.txt.
const Game_1 = require("./Game");
const Physics_1 = require("./Physics");
const Ink_1 = require("../graphics/Ink");
const SIDE = 4;
const STRIDE = 46;
const CERAMIC = [
    '#e9d8b6',
    '#ecd19d',
    '#dfaa73',
    '#c88158',
    '#b85f48',
    '#a34237',
    '#b28a36',
    '#896b32',
    '#77602a',
    '#547263',
    '#346459'
];
class Stone {
    targetX() {
        return 111 + (this.cell % SIDE) * STRIDE;
    }
    targetY() {
        return 114 + Math.floor(this.cell / SIDE) * STRIDE;
    }
    constructor(value, cell) {
        this.scale = 1;
        this.scaleVelocity = 0;
        this.value = value;
        this.cell = cell;
        this.body = new Physics_1.Disk(this.targetX(), this.targetY(), 20);
    }
    step(dt) {
        const b = this.body;
        b.vx += ((this.targetX() - b.x) * 780 - 48 * b.vx) * dt;
        b.vy += ((this.targetY() - b.y) * 780 - 48 * b.vy) * dt;
        b.advance(dt);
        this.scaleVelocity += ((1 - this.scale) * 470 - 23 * this.scaleVelocity) * dt;
        this.scale += this.scaleVelocity * dt;
    }
    settle() {
        this.body.place(this.targetX(), this.targetY());
        this.scale = 1;
        this.scaleVelocity = 0;
    }
}
var TileDirection;
(function (TileDirection) {
    TileDirection[TileDirection["Up"] = 0] = "Up";
    TileDirection[TileDirection["Right"] = 1] = "Right";
    TileDirection[TileDirection["Down"] = 2] = "Down";
    TileDirection[TileDirection["Left"] = 3] = "Left";
})(TileDirection = exports.TileDirection || (exports.TileDirection = {}));
class Tiles extends Game_1.Game {
    constructor() {
        super();
        this.stones = [];
        this.score = 0;
        this.turns = 0;
        this.peak = 2;
        this.ghosts = [];
        this.changed = [];
        this.elapsed = 0;
        this.animating = false;
        this.impacted = false;
        this.won = false;
        this.blocked = false;
        this.pending = -1;
        this.pressed = false;
        this.startX = 0;
        this.startY = 0;
        this.spawn(false);
        this.spawn(false);
    }
    status() {
        return this.score + ' 分    最大 ' + this.peak;
    }
    tip() {
        return '上下左右滑动合并';
    }
    awake() {
        return this.animating;
    }
    spawn(animated) {
        const empty = [];
        const occupied = new Array(16).fill(false);
        for (const stone of this.stones) {
            occupied[stone.cell] = true;
        }
        for (let cell = 0; cell < occupied.length; cell++) {
            if (!occupied[cell]) {
                empty.push(cell);
            }
        }
        if (empty.length === 0) {
            return;
        }
        const value = Math.random() < 0.9 ? 2 : 4;
        const stone = new Stone(value, empty[Math.floor(Math.random() * empty.length)]);
        if (animated) {
            stone.scale = 0.3;
        }
        this.stones.push(stone);
        this.peak = Math.max(this.peak, value);
    }
    noMoves() {
        if (this.stones.length < SIDE * SIDE) {
            return false;
        }
        const values = new Array(16).fill(0);
        for (const stone of this.stones) {
            values[stone.cell] = stone.value;
        }
        for (let i = 0; i < values.length; i++) {
            if (i % SIDE < SIDE - 1 && values[i] === values[i + 1]) {
                return false;
            }
            if (i < 12 && values[i] === values[i + SIDE]) {
                return false;
            }
        }
        return true;
    }
    cellAt(track, distance, dir) {
        switch (dir) {
            case TileDirection.Up:
                return distance * SIDE + track;
            case TileDirection.Right:
                return track * SIDE + SIDE - 1 - distance;
            case TileDirection.Down:
                return (SIDE - 1 - distance) * SIDE + track;
            default:
                return track * SIDE + distance;
        }
    }
    slide(dir) {
        if (this.result.length > 0 || this.won || this.blocked) {
            return;
        }
        if (this.animating) {
            this.pending = dir;
            return;
        }
        const source = new Array(16);
        for (const stone of this.stones) {
            source[stone.cell] = stone;
        }
        const kept = [];
        let moved = false;
        for (let track = 0; track < SIDE; track++) {
            let previous = undefined;
            let next = 0;
            for (let i = 0; i < SIDE; i++) {
                const cell = this.cellAt(track, i, dir);
                const stone = source[cell];
                if (stone === undefined) {
                    continue;
                }
                if (previous !== undefined && previous.value === stone.value) {
                    stone.cell = previous.cell;
                    this.ghosts.push(stone);
                    this.changed.push(previous);
                    previous.value *= 2;
                    this.score += previous.value;
                    this.peak = Math.max(this.peak, previous.value);
                    previous = undefined;
                    moved = true;
                }
                else {
                    stone.cell = this.cellAt(track, next++, dir);
                    moved = moved || stone.cell !== cell;
                    kept.push(stone);
                    previous = stone;
                }
            }
        }
        if (!moved) {
            return;
        }
        this.stones = kept;
        this.spawn(true);
        this.turns++;
        this.won = this.peak >= 2048;
        this.blocked = this.noMoves();
        this.elapsed = 0;
        this.impacted = false;
        this.animating = true;
        this.signal(Game_1.Cue.Tap);
    }
    down(x, y) {
        this.pressed = true;
        this.startX = x;
        this.startY = y;
    }
    move(x, y) { }
    up(x, y) {
        if (!this.pressed) {
            return;
        }
        this.pressed = false;
        const dx = x - this.startX;
        const dy = y - this.startY;
        if (Math.max(Math.abs(dx), Math.abs(dy)) < 15) {
            return;
        }
        if (Math.abs(dx) > Math.abs(dy)) {
            this.slide(dx > 0 ? TileDirection.Right : TileDirection.Left);
        }
        else {
            this.slide(dy > 0 ? TileDirection.Down : TileDirection.Up);
        }
    }
    cancel() {
        this.pressed = false;
        this.pending = -1;
    }
    step(dt) {
        if (!this.animating) {
            return;
        }
        this.elapsed += dt;
        for (const stone of this.stones) {
            stone.step(dt);
        }
        for (const stone of this.ghosts) {
            stone.step(dt);
        }
        if (!this.impacted && this.elapsed >= 0.11) {
            this.impacted = true;
            for (const stone of this.changed) {
                stone.scaleVelocity = 4.2;
            }
            if (this.changed.length > 0) {
                this.signal(Game_1.Cue.Hit, Math.min(1, 0.42 + 0.14 * this.changed.length));
            }
            this.ghosts = [];
        }
        if (this.elapsed < 0.24) {
            return;
        }
        for (const stone of this.stones) {
            stone.settle();
        }
        this.animating = false;
        this.changed = [];
        if (this.won || this.blocked) {
            this.result = this.won ? '合成 2048' : '棋盘已满';
            this.summary = this.score + ' 分 · 最大 ' + this.peak;
            this.record = this.score;
            this.eligible = this.score > 0;
            this.signal(this.won ? Game_1.Cue.Win : Game_1.Cue.Miss);
        }
        else if (this.pending >= 0) {
            const direction = this.pending;
            this.pending = -1;
            this.slide(direction);
        }
    }
    base(c, stamp) {
        (0, Ink_1.backdrop)(c, '#443c2f', '#161d19');
        (0, Ink_1.plate)(c, 82, 86, 196, 197, 11, '#534331', '#bf9f6e');
        c.save();
        stamp(c, new Ink_1.MaterialLayer(Ink_1.Surface.Walnut, 85, 89, 190, 191, 0.63, [90, 89, 270, 89, 275, 94, 275, 275, 270, 280, 90, 280, 85, 275, 85, 94]));
        c.restore();
        for (let i = 0; i < 16; i++) {
            const x = 111 + (i % SIDE) * STRIDE;
            const y = 114 + Math.floor(i / SIDE) * STRIDE;
            (0, Ink_1.plate)(c, x - 21, y - 21, 42, 42, 5, 'rgba(32,25,19,0.76)', '#806a4e');
            (0, Ink_1.line)(c, x - 15, y + 19, x + 15, y + 19, '#63513e', 0.8);
        }
    }
    paintStone(c, stone, value) {
        const i = (0, Physics_1.limit)(Math.round(Math.log2(value)) - 1, 0, CERAMIC.length - 1);
        const half = 20 * stone.scale;
        const x = stone.body.x;
        const y = stone.body.y;
        (0, Ink_1.plate)(c, x - half + 0.5, y - half + 2.5, half * 2, half * 2, 5, '#30281f');
        (0, Ink_1.plate)(c, x - half, y - half, half * 2, half * 2, 5, CERAMIC[i], '#be986b');
        (0, Ink_1.line)(c, x - half + 5, y - half + 2, x + half - 5, y - half + 2, 'rgba(255,246,215,0.54)', 1);
        const size = value < 100 ? 23 : value < 1000 ? 18 : 14;
        (0, Ink_1.label)(c, String(value), x, y + 0.6, size * stone.scale, value < 16 ? '#382e24' : '#fff4d8', true);
    }
    paint(c) {
        for (const stone of this.stones) {
            const beforeMerge = !this.impacted && this.changed.indexOf(stone) >= 0;
            this.paintStone(c, stone, beforeMerge ? stone.value / 2 : stone.value);
        }
        for (const stone of this.ghosts) {
            this.paintStone(c, stone, stone.value);
        }
    }
}
exports.Tiles = Tiles;

},
"/graphics/Face":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.paintFront = exports.paintBase = void 0;
const Feedback_1 = require("../game/Feedback");
const Arcade_1 = require("../game/Arcade");
const Ink_1 = require("./Ink");
const PAPER = '#fff9ef';
const GOLD = '#f4d298';
const MUTED = '#d2ccc2';
const PANEL = '#28292d';
const DARK = '#171410';
const COVER = [
    Ink_1.Surface.PoolCover, Ink_1.Surface.SpaceCover, Ink_1.Surface.HockeyCover, Ink_1.Surface.PinCover, Ink_1.Surface.GolfCover,
    Ink_1.Surface.TilesCover, Ink_1.Surface.HarborCover, Ink_1.Surface.GomokuCover, Ink_1.Surface.ReversiCover, Ink_1.Surface.BreakoutCover
];
function chevron(c, x, y, dir, color) {
    (0, Ink_1.line)(c, x - dir * 3, y - 6, x + dir * 3, y, color, 2.6);
    (0, Ink_1.line)(c, x + dir * 3, y, x - dir * 3, y + 6, color, 2.6);
}
function grid(c, x, y, color) {
    for (let i = 0; i < 4; i++) {
        (0, Ink_1.plate)(c, x - 7 + (i % 2) * 8, y - 7 + Math.floor(i / 2) * 8, 6, 6, 1.6, color);
    }
}
function play(c, x, y, color) {
    (0, Ink_1.poly)(c, [x - 5, y - 7, x + 6.5, y, x - 5, y + 7], color, color, 1.5);
}
function primary(c, a, text, y, width, icon) {
    const down = a.pressed(180, y, width, 48);
    const w = down ? width - 6 : width;
    const h = down ? 42 : 46;
    (0, Ink_1.pathRound)(c, 180 - w / 2, y - h / 2, w, h, h / 2);
    const light = c.createLinearGradient(180, y - 24, 180, y + 24);
    light.addColorStop(0, down ? '#dfbb81' : '#ffe6b8');
    light.addColorStop(1, down ? '#c79f66' : '#e9c181');
    c.fillStyle = light;
    c.fill();
    if (icon) {
        play(c, 180 - text.length * 9 - 8, y, DARK);
    }
    (0, Ink_1.label)(c, text, icon ? 191 : 180, y + 0.5, 19, DARK, true);
}
function pageDots(c, count, selected, y, gap) {
    let x = 180 - (count - 1) * gap / 2 - 5;
    for (let i = 0; i < count; i++) {
        if (i === selected) {
            (0, Ink_1.plate)(c, x - 2.4, y - 2.4, 14.8, 4.8, 2.4, GOLD);
            x += 10;
        }
        else {
            (0, Ink_1.disk)(c, x, y, 2.4, '#78787c');
        }
        x += gap;
    }
}
function pauseIcon(c) {
    (0, Ink_1.disk)(c, 247, 41, 17, 'rgba(46,47,50,0.92)');
    (0, Ink_1.plate)(c, 241.5, 34.5, 3.6, 13, 1.5, PAPER);
    (0, Ink_1.plate)(c, 248.9, 34.5, 3.6, 13, 1.5, PAPER);
}
function home(c, a) {
    (0, Ink_1.plate)(c, 132, 24, 96, 36, 18, a.pressed(180, 42, 104, 48) ? PANEL : 'rgba(10,11,14,0.76)');
    grid(c, 154, 42, GOLD);
    (0, Ink_1.label)(c, '游戏库', 192, 42, 16, PAPER, true);
    for (const dir of [-1, 1]) {
        const x = 180 + dir * 132;
        (0, Ink_1.disk)(c, x, 184, 19, a.pressed(x, 184, 60, 64) ? PANEL : 'rgba(8,8,11,0.66)');
        chevron(c, x, 184, dir, PAPER);
    }
    (0, Ink_1.label)(c, a.card.title, 180, 206, 35, PAPER, true);
    const best = a.data.best[a.selected];
    (0, Ink_1.label)(c, best > 0 ? (0, Arcade_1.recordText)(a.selected, best) : a.card.subtitle, 180, 239, 16.5, MUTED);
    primary(c, a, '开玩', 284, 152, true);
    pageDots(c, Arcade_1.LIBRARY.length, a.selected, 327, 11.5);
}
function library(c, a, stamp) {
    chevron(c, 137, 42, -1, GOLD);
    (0, Ink_1.label)(c, '游戏库', 188, 42, 23, PAPER, true);
    const single = a.libraryStart + 1 === Arcade_1.LIBRARY.length;
    for (let i = a.libraryStart; i < Math.min(a.libraryStart + 3, Arcade_1.LIBRARY.length); i++) {
        const card = Arcade_1.LIBRARY[i];
        const active = a.selected === i;
        const y = single ? 165 : 101 + (i - a.libraryStart) * 64;
        const h = single ? 186 : 58;
        const down = a.pressed(180, y, 252, h);
        const left = down ? 58 : 54;
        const width = 360 - 2 * left;
        c.save();
        (0, Ink_1.pathRound)(c, left, y - h / 2, width, h, 18);
        c.clip();
        c.fillStyle = active ? '#42372a' : '#222327';
        c.fillRect(left, y - h / 2, width, h);
        const size = single ? width : 106;
        stamp(c, new Ink_1.MaterialLayer(COVER[i], left, y - size * 0.5, size, size, 1));
        const fade = single ? c.createLinearGradient(0, y - 38, 0, y + 92) :
            c.createLinearGradient(left + 37, 0, left + 105, 0);
        fade.addColorStop(0, 'rgba(12,13,16,0)');
        fade.addColorStop(1, single ? '#101114' : active ? '#42372a' : '#222327');
        c.fillStyle = fade;
        c.fillRect(left, y - h / 2, width, h);
        c.restore();
        const textX = single ? 180 : 207;
        (0, Ink_1.label)(c, card.title, textX, single ? y + 38 : y - 9, single ? 24 : 18, active ? GOLD : PAPER, true);
        const caption = i === 6 ? '仓库拆包战' : card.subtitle;
        (0, Ink_1.label)(c, caption, textX, single ? y + 65 : y + 12, single ? 15 : 13, MUTED);
        if (!single) {
            if (active) {
                play(c, 282, y, GOLD);
            }
            else {
                chevron(c, 282, y, 1, '#b5b2ad');
            }
        }
    }
    for (const dir of [-1, 1]) {
        const x = 180 + dir * 56;
        (0, Ink_1.disk)(c, x, 305, 22, a.pressed(x, 309, 84, 50) ? '#49494e' : PANEL);
        chevron(c, x, 305, dir, PAPER);
    }
    pageDots(c, Math.ceil(Arcade_1.LIBRARY.length / 3), Math.floor(a.selected / 3), 305, 10);
}
function guide(c, a) {
    const card = a.card;
    (0, Ink_1.label)(c, card.title, 180, 68, 27, PAPER, true);
    (0, Ink_1.label)(c, '玩法', 180, 104, 16, GOLD, true);
    for (let i = 0; i < card.guide.length; i++) {
        (0, Ink_1.label)(c, card.guide[i], 180, 140 + i * 28, 16.5, i === 0 ? PAPER : MUTED, i === 0);
    }
    const first = (a.data.seen & (1 << a.selected)) === 0;
    primary(c, a, first ? '开始游戏' : '知道了', 281, 158, first);
}
function toggle(c, x, text, on) {
    (0, Ink_1.label)(c, text, x - 16, 260, 16, PAPER);
    (0, Ink_1.plate)(c, x + 8, 250, 34, 20, 10, on ? GOLD : '#47484d');
    (0, Ink_1.disk)(c, x + (on ? 32 : 18), 260, 7, on ? DARK : PAPER);
}
function pause(c, a) {
    (0, Ink_1.label)(c, '已暂停', 180, 60, 30, PAPER, true);
    (0, Ink_1.label)(c, a.card.title, 180, 99, 17, MUTED);
    primary(c, a, '继续游戏', 151, 194, true);
    (0, Ink_1.plate)(c, 76, 182, 96, 42, 21, a.pressed(124, 203, 96, 46) ? '#414247' : PANEL);
    (0, Ink_1.plate)(c, 186, 182, 100, 42, 21, a.pressed(236, 203, 100, 46) ? '#414247' : PANEL);
    (0, Ink_1.label)(c, '玩法', 124, 203, 17, PAPER, true);
    grid(c, 205, 203, MUTED);
    (0, Ink_1.label)(c, '选游戏', 245, 203, 16, PAPER, true);
    toggle(c, 125, '声音', a.data.sound);
    toggle(c, 231, '振动', a.data.haptics);
    (0, Ink_1.plate)(c, 109, 287, 142, 40, 20, PANEL);
    for (let i = 0; i < 3; i++) {
        const h = 6 + i * 5;
        (0, Ink_1.plate)(c, 127 + i * 6, 315 - h, 3.6, h, 1.8, a.data.haptics && i <= a.data.hapticLevel ? GOLD : '#66666b');
    }
    (0, Ink_1.label)(c, '触感 · ' + Feedback_1.FEEL_LEVELS[a.data.hapticLevel], 194, 307, 15, a.data.haptics ? PAPER : '#b8b4ad');
}
function finish(c, a) {
    (0, Ink_1.label)(c, a.card.title, 180, 66, 17, MUTED);
    (0, Ink_1.label)(c, a.scene.result, 180, 116, 31, PAPER, true);
    (0, Ink_1.label)(c, a.scene.summary, 180, 157, 18, PAPER);
    const best = a.data.best[a.selected];
    if (best > 0) {
        (0, Ink_1.label)(c, (a.newRecord ? '新纪录 · ' : '') + (0, Arcade_1.recordText)(a.selected, best), 180, 189, 16, GOLD, true);
    }
    primary(c, a, '再玩一局', 239, 160, true);
    (0, Ink_1.plate)(c, 108, 269, 144, 42, 21, PANEL);
    (0, Ink_1.label)(c, '选游戏', 180, 290, 17, PAPER);
}
function paintBase(c, a, stamp) {
    if (a.screen === Arcade_1.Screen.Play) {
        a.scene.base(c, stamp);
        return;
    }
    const shade = c.createLinearGradient(0, 0, 0, 360);
    if (a.screen === Arcade_1.Screen.Home) {
        shade.addColorStop(0, 'rgba(4,5,8,0.4)');
        shade.addColorStop(0.23, 'rgba(4,5,8,0.02)');
        shade.addColorStop(0.39, 'rgba(4,5,8,0.04)');
        shade.addColorStop(0.57, 'rgba(6,7,10,0.78)');
        shade.addColorStop(0.74, '#0c0d10');
    }
    else if (a.screen === Arcade_1.Screen.Library) {
        shade.addColorStop(0, '#1b1b1e');
        shade.addColorStop(0.6, '#101114');
    }
    else {
        shade.addColorStop(0, 'rgba(12,13,16,0.62)');
        shade.addColorStop(0.35, 'rgba(12,13,16,0.94)');
        shade.addColorStop(0.68, '#101114');
    }
    shade.addColorStop(1, '#08090a');
    c.fillStyle = shade;
    c.fillRect(0, 0, 360, 360);
}
exports.paintBase = paintBase;
function paintFront(c, a, stamp) {
    switch (a.screen) {
        case Arcade_1.Screen.Home:
            home(c, a);
            break;
        case Arcade_1.Screen.Library:
            library(c, a, stamp);
            break;
        case Arcade_1.Screen.Guide:
            guide(c, a);
            break;
        case Arcade_1.Screen.Pause:
            pause(c, a);
            break;
        case Arcade_1.Screen.Finish:
            finish(c, a);
            break;
        case Arcade_1.Screen.Play:
            a.scene.paint(c, stamp);
            a.scene.paintFx(c);
            if (!a.scene.drawsOwnHud) {
                (0, Ink_1.label)(c, a.card.title, 173, 35, 17, PAPER, true);
                (0, Ink_1.label)(c, a.scene.status(), 180, 65, 16, GOLD, true);
                (0, Ink_1.label)(c, a.scene.tip(), 180, 300, 15.5, PAPER);
            }
            pauseIcon(c);
            break;
    }
}
exports.paintFront = paintFront;

},
"/graphics/HarborView":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.HarborView = void 0;
const HarborMap_1 = require("../game/HarborMap");
const Physics_1 = require("../game/Physics");
const Ink_1 = require("./Ink");
const WIDTH = 360;
const RAY_WIDTH = 3;
const RAYS = WIDTH / RAY_WIDTH;
const HORIZON = 164;
const LIGHT = '#fff9ef';
const GOLD = '#f4d298';
const UI = 'rgba(16,17,20,0.88)';
class HarborView {
    constructor() {
        this.depth = new Array(RAYS).fill(0);
        this.wall = new HarborMap_1.WallHit();
        this.stripe = new Ink_1.MaterialLayer(Ink_1.Surface.DockConcrete, 0, 0, 3, 1, 1);
        this.gun = new Ink_1.MaterialLayer(Ink_1.Surface.HarborGun, 0, 0, 155, 123, 1);
        this.guard = new Ink_1.MaterialLayer(Ink_1.Surface.HarborGuard, 0, 0, 1, 1, 1);
        this.dx = 0;
        this.dy = -1;
        this.horizon = HORIZON;
        this.shade = ['rgba(18,26,30,0.08)', 'rgba(24,30,35,0.24)'];
    }
    sky(c) {
        const sky = c.createLinearGradient(0, 0, 0, 260);
        sky.addColorStop(0, '#63747f');
        sky.addColorStop(0.38, '#a7adaa');
        sky.addColorStop(0.72, '#d6ba99');
        sky.addColorStop(1, '#b8a88d');
        c.fillStyle = sky;
        c.fillRect(0, 0, WIDTH, WIDTH);
    }
    skyline(c, yaw) {
        // A few far-off silhouettes rotate with the camera, beyond the customs wall.
        for (let i = 0; i < 6; i++) {
            const delta = (i * Math.PI) / 3 + 0.28 - yaw;
            if (Math.cos(delta) < 0.62) {
                continue;
            }
            const x = 180 + HarborMap_1.FOCUS * Math.tan(delta);
            const y = this.horizon - 92 + (i % 3) * 8;
            const metal = '#667372';
            (0, Ink_1.line)(c, x, y, x, this.horizon + 8, metal, 3);
            (0, Ink_1.line)(c, x + 5, y + 2, x + 5, this.horizon + 8, metal, 1);
            (0, Ink_1.line)(c, x - 12, y + 4, x + 64, y - 5, metal, 3.1);
            (0, Ink_1.line)(c, x, y - 10, x + 53, y - 5, metal, 1.1);
            (0, Ink_1.line)(c, x, y - 10, x - 12, y + 4, metal, 1.1);
            (0, Ink_1.line)(c, x + 46, y - 3, x + 46, y + 15, metal, 0.8);
            (0, Ink_1.plate)(c, x - 3, y + 1, 12, 6, 1, '#576667');
        }
    }
    ground(c, game) {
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
    floorLine(c, game, ax, ay, bx, by, color, weight) {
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
        (0, Ink_1.line)(c, 180 + (la * HarborMap_1.FOCUS) / da, this.horizon + (HarborMap_1.EYE * HarborMap_1.FOCUS) / da, 180 + (lb * HarborMap_1.FOCUS) / db, this.horizon + (HarborMap_1.EYE * HarborMap_1.FOCUS) / db, color, weight);
    }
    walls(c, game, stamp) {
        const s = this.stripe;
        const h = this.wall;
        s.sourceHeight = 256;
        s.w = RAY_WIDTH + 0.28;
        for (let i = 0; i < RAYS; i++) {
            const lateral = (((i + 0.5) / RAYS) * 2 - 1) * HarborMap_1.FOV_PLANE;
            (0, HarborMap_1.traceWall)(game.player.x, game.player.y, this.dx - this.dy * lateral, this.dy + this.dx * lateral, h);
            this.depth[i] = h.distance;
            const d = Math.max(0.12, h.distance);
            const height = h.material === 1 ? 2.8 : 1.59;
            s.surface =
                h.material === 1
                    ? Ink_1.Surface.DockConcrete
                    : h.material === 2
                        ? Ink_1.Surface.DockBlue
                        : Ink_1.Surface.DockRust;
            const u = h.side === 0 ? 1 - h.u : h.u;
            s.sourceWidth = (0, Physics_1.limit)(d * 3.6, 2, 20);
            s.sourceX = (0, Physics_1.limit)(u * 256 - s.sourceWidth / 2, 0, 256 - s.sourceWidth);
            s.x = i * RAY_WIDTH;
            s.y = this.horizon - ((height - HarborMap_1.EYE) * HarborMap_1.FOCUS) / d;
            s.h = (height * HarborMap_1.FOCUS) / d;
            stamp(c, s);
            c.fillStyle = this.shade[h.side];
            c.fillRect(s.x, s.y, s.w, s.h);
        }
    }
    forward(game, x, y) {
        return (x - game.player.x) * this.dx + (y - game.player.y) * this.dy;
    }
    horizontal(game, wx, wy, d) {
        return 180 + ((-(wx - game.player.x) * this.dy + (wy - game.player.y) * this.dx) * HarborMap_1.FOCUS) / d;
    }
    objective(c, game) {
        const d = this.forward(game, game.siteX, game.siteY);
        if (d < 0.28) {
            return;
        }
        const x = this.horizontal(game, game.siteX, game.siteY, d);
        if (x < 0 || x >= WIDTH || this.depth[Math.floor(x / RAY_WIDTH)] < d - 0.06) {
            return;
        }
        const y = this.horizon + (HarborMap_1.EYE * HarborMap_1.FOCUS) / d;
        const w = (0, Physics_1.limit)((HarborMap_1.FOCUS * 0.45) / d, 7, 80);
        const h = w * 0.42;
        (0, Ink_1.plate)(c, x - w * 0.64, y - 1.4, w * 1.28, h * 0.46, 2, 'rgba(24,26,21,0.5)');
        (0, Ink_1.plate)(c, x - w / 2, y - h, w, h, 2, '#444c43', '#e2c183');
        (0, Ink_1.line)(c, x - w * 0.22, y - h + 1, x - w * 0.22, y - 1, '#d4b775', Math.max(1, w * 0.08));
        (0, Ink_1.disk)(c, x + w * 0.22, y - h * 0.53, Math.max(1.5, w * 0.056), '#f39961');
        const by = y - h - 17;
        (0, Ink_1.poly)(c, [x, by - 9, x + 9, by, x, by + 9, x - 9, by], '#473b26', GOLD, 1);
        (0, Ink_1.label)(c, game.site, x, by + 0.5, 11, GOLD, true);
    }
    actor(c, game, guard, stamp) {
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
        const fade = guard.hp === 0 ? (0, Physics_1.limit)(guard.hitFlash / 0.22, 0, 1) : 1;
        row.h = (HarborMap_1.GUARD_HEIGHT * HarborMap_1.FOCUS) / d;
        row.w = (row.h * 122) / 300;
        row.x = x - row.w / 2;
        row.y = this.horizon + (HarborMap_1.EYE * HarborMap_1.FOCUS) / d - row.h + (1 - fade) * 9;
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
            (0, Ink_1.plate)(c, x - row.w * 0.44, row.y + row.h - 1.2, row.w * 0.88, Math.max(2, row.w * 0.13), 3, 'rgba(25,28,27,0.40)');
            stamp(c, row);
            if (guard.hp > 0 && guard.cooldown < 0.65 && guard.seesPlayer) {
                (0, Ink_1.poly)(c, [x, row.y - 9, x + 3.5, row.y - 3, x - 3.5, row.y - 3], '#f7a251');
            }
            if (guard.flash > 0) {
                (0, Ink_1.disk)(c, x + row.w * 0.29, row.y + row.h * 0.31, 3 + guard.flash * 21, '#ffe7a5');
                (0, Ink_1.line)(c, x + row.w * 0.29, row.y + row.h * 0.31, 186, 218, 'rgba(253,208,132,0.72)', 1.2);
            }
        }
        c.restore();
    }
    weapon(c, game, stamp) {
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
            (0, Ink_1.poly)(c, [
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
            ], '#ffc763');
            (0, Ink_1.disk)(c, x, y, 4.8, '#fff5d1');
        }
        stamp(c, gun);
        const gap = 4.1 + game.kicks;
        const color = game.hitMark > 0 ? '#ffce71' : '#faf6db';
        const y = HORIZON;
        for (let j = 0; j < 2; j++) {
            const thickness = j === 0 ? 3.4 : 1.4;
            const stroke = j === 0 ? '#29342e' : color;
            (0, Ink_1.line)(c, 180 - gap - 5, y, 180 - gap, y, stroke, thickness);
            (0, Ink_1.line)(c, 180 + gap, y, 180 + gap + 5, y, stroke, thickness);
            (0, Ink_1.line)(c, 180, y - gap - 5, 180, y - gap, stroke, thickness);
            (0, Ink_1.line)(c, 180, y + gap, 180, y + gap + 5, stroke, thickness);
        }
        if (game.hitMark > 0) {
            for (let i = 0; i < 4; i++) {
                const ax = i % 2 === 0 ? -1 : 1;
                const ay = i < 2 ? -1 : 1;
                (0, Ink_1.line)(c, 180 + ax * 5, y + ay * 5, 180 + ax * 9, y + ay * 9, '#ffce71', 1.9);
            }
        }
        if (game.damageGlow > 0) {
            (0, Ink_1.ring)(c, 180, 180, 166, 'rgba(236,113,77,0.66)', game.damageGlow * 19 + 1);
        }
    }
    controls(c, game) {
        (0, Ink_1.plate)(c, 53, 185, 58, 44, 22, game.autoWalk ? GOLD : UI);
        (0, Ink_1.label)(c, game.autoWalk ? '停步' : '前进', 82, 207, 15, game.autoWalk ? '#171410' : LIGHT, true);
        (0, Ink_1.disk)(c, 83, 257, 25, 'rgba(20,29,32,0.64)');
        (0, Ink_1.ring)(c, 83, 257, 24, '#a2b0ad', 1);
        for (let i = 0; i < 4; i++) {
            const a = (Math.PI / 2) * i;
            (0, Ink_1.line)(c, 83 + Math.cos(a) * 16, 257 + Math.sin(a) * 16, 83 + Math.cos(a) * 20, 257 + Math.sin(a) * 20, '#d7d7c9', 1.3);
        }
        (0, Ink_1.disk)(c, 83 + game.movingX * 11, 257 - game.movingY * 11, 9, game.walking ? '#e8c78c' : '#b0b6a9');
        (0, Ink_1.plate)(c, 104, 296, 152, 37, 18, UI);
        (0, Ink_1.line)(c, 121, 314, 129, 314, '#a7d6ba', 2.3);
        (0, Ink_1.line)(c, 125, 310, 125, 318, '#a7d6ba', 2.3);
        (0, Ink_1.label)(c, String(game.health), 147, 315, 15, LIGHT, true);
        (0, Ink_1.line)(c, 166, 306, 166, 322, '#6a756c', 0.8);
        for (let i = 0; i < 3; i++) {
            (0, Ink_1.line)(c, 177 + i * 3, 312, 177 + i * 3, 318, '#e2c789', 1.6);
        }
        (0, Ink_1.label)(c, game.reloading > 0 ? '换弹中' : game.ammo + ' / 12', 215, 315, 15, GOLD, true);
        if (game.canUse && game.between <= 0) {
            (0, Ink_1.plate)(c, 128, 226, 104, 40, 20, UI, GOLD);
            (0, Ink_1.label)(c, game.useRatio > 0 ? '正在拆包' : '按住拆包', 180, 245, 15, LIGHT, true);
            if (game.useRatio > 0) {
                (0, Ink_1.line)(c, 140, 257, 140 + 80 * game.useRatio, 257, GOLD, 2.5);
            }
        }
    }
    hud(c, game) {
        (0, Ink_1.plate)(c, 116, 24, 110, 34, 17, UI);
        (0, Ink_1.label)(c, String(game.wins), 133, 41, 17, '#b0d4cb', true);
        (0, Ink_1.label)(c, String(game.losses), 210, 41, 17, '#efb181', true);
        const secs = Math.ceil(game.remaining);
        (0, Ink_1.label)(c, '0:' + (secs < 10 ? '0' : '') + secs, 171, 41, 18, secs <= 10 ? '#ff9e78' : LIGHT, true);
        this.controls(c, game);
    }
    direction(c, game, showControls) {
        const vx = game.siteX - game.player.x;
        const vy = game.siteY - game.player.y;
        const turn = Math.atan2(-vx * this.dy + vy * this.dx, vx * this.dx + vy * this.dy);
        const angle = (0, Physics_1.limit)(turn, -Math.PI * 0.8, Math.PI * 0.8);
        c.save();
        if (!showControls) {
            c.translate(12, 47);
            c.scale(1.4, 1.4);
            c.translate(-141, -63);
        }
        (0, Ink_1.plate)(c, 141, 63, 78, 23, 11.5, UI);
        const arrowX = 155;
        const arrowY = 75;
        c.save();
        c.translate(arrowX, arrowY);
        c.rotate(angle);
        (0, Ink_1.poly)(c, [0, -5, 4.2, 4, 0, 2.3, -4.2, 4], GOLD);
        c.restore();
        (0, Ink_1.label)(c, game.site + ' 包点', 186, 75, 13, LIGHT, true);
        c.restore();
        if (game.between > 0) {
            (0, Ink_1.plate)(c, 73, 141, 214, 54, 10, 'rgba(20,27,27,0.94)', '#b29e76');
            (0, Ink_1.label)(c, game.verdict, 180, 168, 21, LIGHT, true);
        }
    }
    draw(c, game, stamp, showControls = true) {
        this.dx = Math.cos(game.yaw);
        this.dy = Math.sin(game.yaw);
        this.horizon = HORIZON + game.pitch;
        this.skyline(c, game.yaw);
        this.ground(c, game);
        this.walls(c, game, stamp);
        this.objective(c, game);
        const ordered = game.guards
            .slice()
            .sort((a, b) => this.forward(game, b.body.x, b.body.y) - this.forward(game, a.body.x, a.body.y));
        for (const guard of ordered) {
            this.actor(c, game, guard, stamp);
        }
        this.weapon(c, game, stamp);
        if (showControls) {
            this.hud(c, game);
        }
        this.direction(c, game, showControls);
    }
}
exports.HarborView = HarborView;

},
"/graphics/Ink":function(require,module,exports){
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.powerBar = exports.texture = exports.backdrop = exports.sphere = exports.label = exports.poly = exports.plate = exports.pathRound = exports.line = exports.ring = exports.disk = exports.GOLD = exports.SUBTLE = exports.IVORY = exports.TAU = exports.MaterialLayer = exports.Surface = void 0;
var Surface;
(function (Surface) {
    Surface[Surface["Felt"] = 0] = "Felt";
    Surface[Surface["Walnut"] = 1] = "Walnut";
    Surface[Surface["Night"] = 2] = "Night";
    Surface[Surface["Metal"] = 3] = "Metal";
    Surface[Surface["Enamel"] = 4] = "Enamel";
    Surface[Surface["Turf"] = 5] = "Turf";
    Surface[Surface["HarborGun"] = 6] = "HarborGun";
    Surface[Surface["HarborGuard"] = 7] = "HarborGuard";
    Surface[Surface["DockConcrete"] = 8] = "DockConcrete";
    Surface[Surface["DockBlue"] = 9] = "DockBlue";
    Surface[Surface["DockRust"] = 10] = "DockRust";
    Surface[Surface["Maple"] = 11] = "Maple";
    Surface[Surface["PoolCover"] = 12] = "PoolCover";
    Surface[Surface["SpaceCover"] = 13] = "SpaceCover";
    Surface[Surface["HockeyCover"] = 14] = "HockeyCover";
    Surface[Surface["PinCover"] = 15] = "PinCover";
    Surface[Surface["GolfCover"] = 16] = "GolfCover";
    Surface[Surface["TilesCover"] = 17] = "TilesCover";
    Surface[Surface["HarborCover"] = 18] = "HarborCover";
    Surface[Surface["GomokuCover"] = 19] = "GomokuCover";
    Surface[Surface["ReversiCover"] = 20] = "ReversiCover";
    Surface[Surface["BreakoutCover"] = 21] = "BreakoutCover";
})(Surface = exports.Surface || (exports.Surface = {}));
class MaterialLayer {
    constructor(surface, x, y, w, h, opacity, clip = []) {
        this.sourceX = 0;
        this.sourceWidth = 0;
        this.sourceHeight = 0;
        this.surface = surface;
        this.x = x;
        this.y = y;
        this.w = w;
        this.h = h;
        this.opacity = opacity;
        this.clip = clip;
    }
}
exports.MaterialLayer = MaterialLayer;
exports.TAU = Math.PI * 2;
exports.IVORY = '#fff2d6';
exports.SUBTLE = '#c3c7b7';
exports.GOLD = '#eac787';
function disk(c, x, y, r, color) {
    c.beginPath();
    c.arc(x, y, r, 0, exports.TAU);
    c.fillStyle = color;
    c.fill();
}
exports.disk = disk;
function ring(c, x, y, r, color, width = 1) {
    c.beginPath();
    c.arc(x, y, r, 0, exports.TAU);
    c.lineWidth = width;
    c.strokeStyle = color;
    c.stroke();
}
exports.ring = ring;
function line(c, x, y, ex, ey, color, w) {
    c.beginPath();
    c.moveTo(x, y);
    c.lineTo(ex, ey);
    c.strokeStyle = color;
    c.lineWidth = w;
    c.stroke();
}
exports.line = line;
function pathRound(c, x, y, w, h, r) {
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
exports.pathRound = pathRound;
function plate(c, x, y, w, h, r, color, edge = '') {
    pathRound(c, x, y, w, h, r);
    c.fillStyle = color;
    c.fill();
    if (edge.length > 0) {
        c.strokeStyle = edge;
        c.lineWidth = 1;
        c.stroke();
    }
}
exports.plate = plate;
function poly(c, pts, color, edge = '', w = 1) {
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
exports.poly = poly;
function label(c, s, x, y, size, color, bold = false) {
    c.font = (bold ? 'bold ' : '') + size + 'px sans-serif';
    c.textAlign = 'center';
    c.textBaseline = 'middle';
    c.fillStyle = color;
    c.fillText(s, x, y);
}
exports.label = label;
function sphere(c, x, y, r, body, dark) {
    disk(c, x + 1.4, y + 2.4, r + 0.3, 'rgba(0,0,0,0.34)');
    const g = c.createRadialGradient(x - r * 0.32, y - r * 0.43, r * 0.04, x + r * 0.12, y + r * 0.17, r * 1.15);
    g.addColorStop(0, '#fffae6');
    g.addColorStop(0.26, body);
    g.addColorStop(0.67, body);
    g.addColorStop(1, dark);
    c.beginPath();
    c.arc(x, y, r, 0, exports.TAU);
    c.fillStyle = g;
    c.fill();
    disk(c, x - r * 0.34, y - r * 0.41, r * 0.13, 'rgba(255,255,248,0.86)');
}
exports.sphere = sphere;
function backdrop(c, core, edge) {
    const g = c.createRadialGradient(158, 151, 24, 180, 180, 205);
    g.addColorStop(0, core);
    g.addColorStop(1, edge);
    c.fillStyle = g;
    c.fillRect(0, 0, 360, 360);
}
exports.backdrop = backdrop;
function texture(c, x, y, w, h, n, color) {
    let seed = 7523;
    c.fillStyle = color;
    for (let i = 0; i < n; i++) {
        seed = (seed * 16807) % 2147483647;
        const u = seed / 2147483647;
        seed = (seed * 16807) % 2147483647;
        c.fillRect(x + u * w, y + (seed / 2147483647) * h, 0.65 + (i % 3) * 0.28, 0.6);
    }
}
exports.texture = texture;
function powerBar(c, power, active, accent) {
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
exports.powerBar = powerBar;

}};
const modules=Object.create(null);
function include(id){
  if(modules[id])return modules[id].exports;
  const module={exports:{}};modules[id]=module;
  factories[id](relative=>{
    const parts=id.split('/');parts.pop();
    for(const word of relative.split('/')){
      if(word==='..')parts.pop();else if(word!=='.')parts.push(word);
    }
    return include(parts.join('/'));
  },module,module.exports);
  return module.exports;
}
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
