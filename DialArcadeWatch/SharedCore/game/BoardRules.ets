// 0 empty, 1 black, 2 white. Intersections in gomoku, cells in reversi.
const THREATS: number[] = [0, 1, 15, 165, 3600, 1100000];
const DX: number[] = [1, 0, 1, 1, -1, 0, -1, -1];
const DY: number[] = [0, 1, 1, -1, 0, -1, -1, 1];
function inside(n: number, x: number, y: number): boolean {
  return x >= 0 && y >= 0 && x < n && y < n;
}

export function captures(board: number[], n: number, at: number, who: number): number[] {
  const take: number[] = [];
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
export function choices(board: number[], n: number, who: number, reversi: boolean): number[] {
  const moves: number[] = [];
  for (let i = 0; i < board.length; i++) {
    if (board[i] === 0 && (!reversi || captures(board, n, i, who).length > 0)) {
      moves.push(i);
    }
  }
  return moves;
}
export function fiveLine(board: number[], n: number, at: number, who: number): number[] {
  for (let d = 0; d < 4; d++) {
    const line: number[] = [at];
    for (let sign = -1; sign <= 1; sign += 2) {
      let x = (at % n) + sign * DX[d];
      let y = Math.floor(at / n) + sign * DY[d];
      while (inside(n, x, y) && board[y * n + x] === who) {
        if (sign < 0) {
          line.unshift(y * n + x);
        } else {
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
function threat(board: number[], n: number, at: number, who: number): number {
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
function reversiWeight(n: number, cell: number, board: number[]): number {
  const x = cell % n,
    y = Math.floor(cell / n);
  const edgeX = Math.min(x, n - 1 - x),
    edgeY = Math.min(y, n - 1 - y);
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
export function chooseWhite(board: number[], n: number, moves: number[], reversi: boolean): number {
  let best = -Infinity,
    chosen = -1;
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
        counter = Math.max(
          counter,
          reversiWeight(n, other, copy) + captures(copy, n, other, 1).length
        );
      }
      value =
        reversiWeight(n, cell, board) +
        flipped.length * (moves.length > 3 ? 0.8 : 2) -
        counter * 0.7 -
        reply.length * 2;
    } else {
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
