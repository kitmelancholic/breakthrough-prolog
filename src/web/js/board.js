function positionKey(row, col) {
  return `${row}:${col}`;
}

function pieceMap(state) {
  const map = new Map();
  for (const [row, col] of state.white) {
    map.set(positionKey(row, col), 'white');
  }
  for (const [row, col] of state.black) {
    map.set(positionKey(row, col), 'black');
  }
  return map;
}

export function renderBoard(container, state, selection, moves, onCellClick) {
  container.innerHTML = '';

  const board = document.createElement('div');
  board.className = 'board';

  const pieces = state ? pieceMap(state) : new Map();
  const selectedKey = selection ? positionKey(selection[0], selection[1]) : null;
  const targetKeys = new Map();

  for (const move of moves || []) {
    const key = positionKey(move.to[0], move.to[1]);
    targetKeys.set(key, move.kind);
  }

  const size = state?.size ?? 8;

  for (let row = size - 1; row >= 0; row -= 1) {
    for (let col = 0; col < size; col += 1) {
      const cell = document.createElement('button');
      const light = (row + col) % 2 === 0;
      const key = positionKey(row, col);
      cell.type = 'button';
      cell.className = `cell ${light ? 'light' : 'dark'}`;

      if (selectedKey === key) {
        cell.classList.add('selected');
      }

      if (targetKeys.has(key)) {
        cell.classList.add(targetKeys.get(key) === 'capture' ? 'capture' : 'target');
      }

      const label = document.createElement('span');
      label.className = 'cell-label';
      label.textContent = `${row},${col}`;
      cell.appendChild(label);

      const piece = pieces.get(key);
      if (piece) {
        const token = document.createElement('div');
        token.className = `piece ${piece}`;
        cell.appendChild(token);
      }

      cell.addEventListener('click', () => onCellClick(row, col));
      board.appendChild(cell);
    }
  }

  container.appendChild(board);
}
