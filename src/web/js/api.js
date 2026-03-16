const jsonHeaders = { 'Content-Type': 'application/json' };

async function request(path, payload = undefined, method = 'POST') {
  const options = {
    method,
    headers: method === 'GET' ? undefined : jsonHeaders
  };

  if (payload !== undefined) {
    options.body = JSON.stringify(payload);
  }

  const response = await fetch(path, options);
  let data = null;
  try {
    data = await response.json();
  } catch (error) {
    throw new Error(`Не вдалося прочитати JSON-відповідь для ${path}`);
  }

  if (!response.ok || data?.ok === false) {
    const message = data?.error?.message || `HTTP ${response.status}`;
    throw new Error(message);
  }

  return data;
}

export const Api = {
  ping() {
    return request('/api/ping', undefined, 'GET');
  },

  newGame() {
    return request('/api/new-game', undefined, 'GET');
  },

  pieceMoves(state, from) {
    return request('/api/piece-moves', { state, from });
  },

  applyMove(state, move) {
    return request('/api/apply-move', { state, move });
  },

  bestMove(state, algorithm, plyDepth) {
    return request('/api/best-move', { state, algorithm, plyDepth });
  },

  status(state) {
    return request('/api/status', { state });
  },

  surrender(state, player) {
    return request('/api/surrender', { state, player });
  }
};
