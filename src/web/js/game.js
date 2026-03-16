import { Api } from './api.js';
import { renderBoard } from './board.js';
import { createShell, mountControls, renderStatus, renderLog } from './ui.js';

const difficultyToPly = {
  easy: 2,
  medium: 4,
  hard: 6,
  'very-hard': 8
};

const state = {
  gameState: null,
  mode: 'human-human',
  difficulty: 'medium',
  selected: null,
  pieceMoves: [],
  log: [],
  busy: false,
  autoplayTimer: null,
  finished: false,
  notice: null
};

const shell = createShell();
const appMount = document.getElementById('app');
appMount.innerHTML = '';
appMount.appendChild(shell.root);

mountControls(shell, {
  mode: state.mode,
  difficulty: state.difficulty,
  onModeChange: (value) => {
    state.mode = value;
    updateStatusLine();
    maybeScheduleAutoplay();
  },
  onDifficultyChange: (value) => {
    state.difficulty = value;
    updateStatusLine();
  },
  onNewGame: () => startNewGame(),
  onSurrender: () => surrenderCurrent(),
  onEndGame: () => endGame(),
  onExit: () => exitApp()
});

function currentTurn() {
  return state.gameState?.turn ?? 'white';
}

function updateStatusLine(extra = '') {
  if (!state.gameState) {
    if (state.notice) {
      renderStatus(shell, state.notice.main, state.notice.sub);
    } else {
      renderStatus(shell, 'Готовий до гри', 'Натисніть «Нова гра».');
    }
    return;
  }

  if (state.finished) {
    const last = state.log[state.log.length - 1] || 'Партію завершено.';
    renderStatus(shell, 'Партію завершено', last);
    return;
  }

  const turn = currentTurn() === 'white' ? 'білих' : 'чорних';
  const modeLabel = {
    'human-human': 'Людина–людина',
    'human-prolog': 'Людина–Prolog',
    'prolog-prolog': 'Prolog–Prolog'
  }[state.mode];
  const diffLabel = difficultyToPly[state.difficulty];
  renderStatus(shell, `Хід ${turn}`, `${modeLabel}, depth: ${diffLabel} півходів${extra ? ` · ${extra}` : ''}`);
}

function render() {
  renderBoard(shell.boardHost, state.gameState, state.selected, state.pieceMoves, onCellClick);
  renderLog(shell, state.log);
  updateStatusLine();
}

function clearSelection() {
  state.selected = null;
  state.pieceMoves = [];
}

function belongsToCurrentPlayer(row, col) {
  if (!state.gameState) return false;
  const source = currentTurn() === 'white' ? state.gameState.white : state.gameState.black;
  return source.some(([r, c]) => r === row && c === col);
}

function isHumanTurn() {
  if (!state.gameState || state.finished) return false;
  if (state.mode === 'human-human') return true;
  if (state.mode === 'human-prolog') return currentTurn() === 'white';
  return false;
}

async function startNewGame() {
  stopAutoplay();
  clearSelection();
  state.log = [];
  state.finished = false;
  state.notice = null;
  state.busy = true;
  updateStatusLine('Запуск нової гри...');
  try {
    const response = await Api.newGame();
    if (!response?.state || !Array.isArray(response.state.white) || !Array.isArray(response.state.black)) {
      throw new Error('Сервер не повернув коректний стартовий стан гри.');
    }
    state.gameState = response.state;
    state.notice = null;
    state.finished = false;
    state.log.push('Нова партія розпочата.');
    render();
    maybeScheduleAutoplay();
  } catch (error) {
    state.notice = { main: 'Помилка', sub: error.message };
  } finally {
    state.busy = false;
    render();
  }
}

async function onCellClick(row, col) {
  if (!state.gameState || state.busy || !isHumanTurn()) {
    return;
  }

  const move = state.pieceMoves.find((item) => item.to[0] === row && item.to[1] === col);
  if (move) {
    await applyMove(move);
    return;
  }

  if (!belongsToCurrentPlayer(row, col)) {
    clearSelection();
    render();
    return;
  }

  state.busy = true;
  updateStatusLine('Пошук допустимих ходів...');
  try {
    const response = await Api.pieceMoves(state.gameState, [row, col]);
    state.selected = [row, col];
    state.pieceMoves = response.moves;
  } catch (error) {
    state.notice = { main: 'Помилка', sub: error.message };
  } finally {
    state.busy = false;
    render();
  }
}

async function applyMove(move, options = {}) {
  const { triggeredByAi = false } = options;
  state.busy = true;
  updateStatusLine(triggeredByAi ? 'Prolog виконує хід...' : 'Застосування ходу...');
  try {
    const response = await Api.applyMove(state.gameState, move);
    const beforeTurn = currentTurn();
    const actor = beforeTurn === 'white' ? 'Білі' : 'Чорні';
    state.gameState = response.state;
    state.log.unshift(`${actor}: [${move.from.join(',')}] → [${move.to.join(',')}] (${move.kind})`);
    clearSelection();
    if (response.status === 'finished') {
      finishWithWinner(response.winner, response.reason);
    } else {
      await refreshStatus();
    }
  } catch (error) {
    state.notice = { main: triggeredByAi ? 'Помилка AI' : 'Помилка', sub: error.message };
  } finally {
    state.busy = false;
    render();
    if (!state.finished) {
      maybeScheduleAutoplay();
      if (!triggeredByAi && state.mode === 'human-prolog' && currentTurn() === 'black') {
        setTimeout(() => {
          runAiTurn().catch((error) => {
            state.notice = { main: 'Помилка AI', sub: error.message };
            render();
          });
        }, 120);
      }
    }
  }
}

async function refreshStatus() {
  const status = await Api.status(state.gameState);
  if (status.status === 'finished') {
    finishWithWinner(status.winner, status.reason);
  }
}

async function runAiTurn() {
  if (!state.gameState || state.busy || state.finished) {
    return;
  }

  state.busy = true;
  updateStatusLine('Prolog обмірковує позицію...');
  try {
    const algorithm = 'alphabeta';
    const response = await Api.bestMove(state.gameState, algorithm, difficultyToPly[state.difficulty]);
    state.busy = false;
    await applyMove(response.move, { triggeredByAi: true });
  } catch (error) {
    state.notice = { main: 'Помилка AI', sub: error.message };
    state.busy = false;
    render();
  }
}

function finishWithWinner(winner, reason = '') {
  state.finished = true;
  stopAutoplay();
  const label = winner === 'white' ? 'Білі' : winner === 'black' ? 'Чорні' : 'Ніхто';
  const suffix = reason ? ` (${reason})` : '';
  state.log.unshift(`Перемога: ${label}${suffix}`);
  state.notice = null;
  renderStatus(shell, `Перемога: ${label}`, reason || 'Партію завершено.');
}

async function surrenderCurrent() {
  if (!state.gameState || state.finished || state.busy) {
    return;
  }

  state.busy = true;
  try {
    const player = currentTurn();
    const response = await Api.surrender(state.gameState, player);
    state.finished = true;
    stopAutoplay();
    state.log.unshift(`${player === 'white' ? 'Білі' : 'Чорні'} здалися.`);
    renderStatus(shell, `Перемога: ${response.winner === 'white' ? 'Білі' : 'Чорні'}`, 'Гравець здався.');
  } catch (error) {
    state.notice = { main: 'Помилка', sub: error.message };
  } finally {
    state.busy = false;
    render();
  }
}

function endGame() {
  stopAutoplay();
  state.gameState = null;
  state.finished = true;
  clearSelection();
  state.log.unshift('Партію завершено вручну.');
  render();
}

function exitApp() {
  window.close();
  setTimeout(() => {
    alert('Браузер не дав закрити вкладку автоматично. Закрийте її вручну.');
  }, 150);
}

function stopAutoplay() {
  if (state.autoplayTimer) {
    clearInterval(state.autoplayTimer);
    state.autoplayTimer = null;
  }
}

function maybeScheduleAutoplay() {
  stopAutoplay();
  if (state.mode !== 'prolog-prolog' || !state.gameState || state.finished) {
    return;
  }

  state.autoplayTimer = setInterval(async () => {
    if (state.busy || state.finished || !state.gameState) {
      return;
    }
    await runAiTurn();
  }, 500);
}

async function init() {
  try {
    await Api.ping();
    state.notice = { main: 'Сервер доступний', sub: 'Запускаю нову партію…' };
    render();
    await startNewGame();
  } catch (_error) {
    state.notice = { main: 'Сервер недоступний', sub: 'Запустіть SWI-Prolog сервер і перезавантажте сторінку.' };
    render();
  }
}

init();
