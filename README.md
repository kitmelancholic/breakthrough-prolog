# Breakthrough

Breakthrough game for the *Logical Programming* course.

## Stack

- **SWI-Prolog** — full game logic, AI, HTTP server, JSON API
- **HTML/CSS/Vanilla JavaScript** — graphical web interface only

## What is implemented in Prolog

- canonical game state
- initial position
- move generation
- move application
- capture handling
- terminal-state detection
- winner detection
- evaluation function
- Minimax
- Alpha-Beta pruning
- HTTP API

## What is implemented in the browser

- board rendering
- click handling
- move highlighting
- control panel
- move log
- autoplay for Prolog-vs-Prolog mode

## Project structure

```text
src/
  prolog/
  web/
```

## Requirements

- SWI-Prolog 9.x recommended
- A modern browser

## Run

From the repository root:

```bash
swipl -q -s src/prolog/server.pl -- 8080
```

Then open:

```text
http://localhost:8080/
```

## Difficulty levels

- Easy — 2 ply
- Medium — 4 ply
- Hard — 6 ply
- Very Hard — 8 ply

## Quick smoke test plan

1. Start the server.
2. Open the page.
3. Press **Нова гра**.
4. Click a white pawn and ensure legal destinations are highlighted.
5. Make a move.
6. In **Людина–Prolog**, the AI should respond automatically.
7. In **Prolog–Prolog**, autoplay should continue until a terminal state.

## AI Usage

LLM model was used to generate whole Web UI and Prolog code for API. The game rules and AI logic were implemented manually by Kostyk Oleksii.
