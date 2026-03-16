function button(className, text, onClick) {
  const el = document.createElement('button');
  el.type = 'button';
  el.className = className;
  el.textContent = text;
  el.addEventListener('click', onClick);
  return el;
}

function select(options, selectedValue, onChange) {
  const el = document.createElement('select');
  for (const option of options) {
    const node = document.createElement('option');
    node.value = option.value;
    node.textContent = option.label;
    if (option.value === selectedValue) {
      node.selected = true;
    }
    el.appendChild(node);
  }
  el.addEventListener('change', (event) => onChange(event.target.value));
  return el;
}

export function createShell() {
  const root = document.createElement('div');
  root.className = 'layout';

  root.innerHTML = `
    <section class="card board-card">
      <h1 class="page-title">Breakthrough</h1>
      <p class="subtitle">Prolog керує правилами, а браузер відображає стан гри.</p>
      <div class="board-wrap">
        <div id="board-host"></div>
        <div class="legend">
          <span><i class="dot selected"></i> вибрана фігура</span>
          <span><i class="dot target"></i> звичайний хід</span>
          <span><i class="dot capture"></i> взяття</span>
        </div>
      </div>
    </section>
    <aside class="card sidebar">
      <section class="group">
        <h2 class="group-title">Режим</h2>
        <div id="mode-host"></div>
      </section>

      <section class="group">
        <h2 class="group-title">Складність</h2>
        <div id="difficulty-host"></div>
      </section>

      <section class="toolbar">
        <div class="row" id="buttons-host"></div>
      </section>

      <section class="status-box">
        <div class="status-main" id="status-main">Готовий до служби.</div>
        <div class="status-sub" id="status-sub">Натисніть «Нова гра».</div>
      </section>

      <section class="group">
        <h2 class="group-title">Журнал ходів</h2>
        <div class="log" id="log-host"></div>
      </section>

      <section class="footer-note">
        У браузері кнопка «Вийти» може бути заблокована політикою вкладки або самим браузером.
      </section>
    </aside>
  `;

  return {
    root,
    boardHost: root.querySelector('#board-host'),
    modeHost: root.querySelector('#mode-host'),
    difficultyHost: root.querySelector('#difficulty-host'),
    buttonsHost: root.querySelector('#buttons-host'),
    statusMain: root.querySelector('#status-main'),
    statusSub: root.querySelector('#status-sub'),
    logHost: root.querySelector('#log-host')
  };
}

export function mountControls(shell, config) {
  const modeOptions = [
    { value: 'human-human', label: 'Людина–людина' },
    { value: 'human-prolog', label: 'Людина–Prolog' },
    { value: 'prolog-prolog', label: 'Prolog–Prolog' }
  ];

  const difficultyOptions = [
    { value: 'easy', label: 'Easy — 2 півходи' },
    { value: 'medium', label: 'Medium — 4 півходи' },
    { value: 'hard', label: 'Hard — 6 півходів' },
    { value: 'very-hard', label: 'Very Hard — 8 півходів' }
  ];

  shell.modeHost.appendChild(select(modeOptions, config.mode, config.onModeChange));
  shell.difficultyHost.appendChild(select(difficultyOptions, config.difficulty, config.onDifficultyChange));

  shell.buttonsHost.append(
    button('primary', 'Нова гра', config.onNewGame),
    button('warning', 'Здатися', config.onSurrender),
    button('', 'Завершити гру', config.onEndGame),
    button('danger', 'Вийти', config.onExit)
  );
}

export function renderStatus(shell, main, sub) {
  shell.statusMain.textContent = main;
  shell.statusSub.textContent = sub;
}

export function renderLog(shell, items) {
  shell.logHost.innerHTML = '';
  if (!items.length) {
    const empty = document.createElement('div');
    empty.className = 'log-item';
    empty.textContent = 'Ходи ще не зроблені.';
    shell.logHost.appendChild(empty);
    return;
  }

  items.forEach((item) => {
    const line = document.createElement('div');
    line.className = 'log-item';
    line.textContent = item;
    shell.logHost.appendChild(line);
  });
}
