# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

CasaControl is a mobile-first single-page family finance app delivered as a single `index.html` file. There is no build step, no bundler, and no backend — all state lives in memory and resets on page refresh. It runs by opening `index.html` directly in a browser or serving it with any static file server.

## Running locally

```bash
# Any static server works — pick whichever is available:
npx serve .
python -m http.server 8080
# Or just open index.html directly in a browser (file:// works)
```

To test mobile layout: open DevTools → Toggle Device Toolbar → pick any phone preset. The app is built exclusively for portrait mobile viewport.

## Architecture

Everything lives in `index.html` in three logical sections:

**CSS (lines 13–354)** — all styles are custom classes written in a `<style>` block. Tailwind CDN is used only for utility helpers; the visual language (glassmorphism, dark theme) is implemented via custom classes:
- `.glass` / `.glass-sm` — frosted card containers
- `.stat-card.[cyan|green|red|purple]` — dashboard stat cards with colored orb via `::before`
- `.btn`, `.btn-primary`, `.btn-success`, `.btn-ghost`, `.btn-danger` — button variants
- `.modal-overlay` / `.modal-sheet` — bottom-sheet modal system (CSS-animated, toggled via `.open` class)
- `.tx-row` — transaction list row layout
- `.fab` — floating action button, positioned above the bottom nav
- `.screen` / `.screen.active` — screen visibility (display none/block)
- `#bottom-nav` / `.nav-btn` / `.nav-btn.active` — fixed bottom navigation

**HTML (lines 356–658)** — flat list of elements, no component nesting beyond screens:
- Three modal overlays (`#modal-expense`, `#modal-income`, `#modal-invoice`) always present in DOM, shown/hidden via `.open`
- Five screens (`#screen-dashboard`, `#screen-expenses`, `#screen-incomes`, `#screen-scan`, `#screen-goals`) toggled via `.active`
- `#bottom-nav` with 5 buttons, center button (Scan) uses inline styles for the gradient pill

**JavaScript (lines 660–975)** — vanilla JS, no framework:
- `state` object holds all runtime data: `despesas[]`, `receitas[]`, `historico[]`, `contas[]`, `nextId`, `notaTemp`
- Each screen has a `render*()` function that rebuilds its inner HTML from state (`renderDashboard`, `renderExpenses`, `renderIncomes`, `renderScanHistory`)
- `showScreen(id)` handles navigation: hides all screens, shows the target, calls the relevant render function
- `openModal(id)` / `closeModal(id)` toggle `.open` on the overlay element
- `toast(msg, type)` shows a brief feedback message above the bottom nav
- `catColor(cat)` maps category strings to `{ bg, color }` objects used for icon backgrounds and progress fill colors
- `fmt(v)` formats numbers as BRL currency using `Intl`
- NFC-e flow: `processarNFCe()` simulates parsing → stores in `state.notaTemp` → `confirmarNota()` commits to `state.historico` and auto-creates a `🛒 Mercado` expense

## Key conventions

- Category strings include the emoji prefix: `'🛒 Mercado'`, `'💊 Saúde'`, etc. The emoji is split off for the icon (`cat.split(' ')[0]`) and the label is extracted with `.replace(/^\S+\s/, '')`. Keep this format consistent.
- All `render*()` functions are called after every state mutation — there is no reactive layer. Always call both the screen render and `renderDashboard()` after mutations so the dashboard stats stay in sync.
- The `state.nextId` counter is used for all new records regardless of type. Increment with `state.nextId++` when inserting.
- Data is **not persisted** — adding `localStorage` would be the natural next step.
- Icons are inline SVG only — no icon library dependency.
- `safe-area-inset-*` CSS env vars are used throughout for iPhone notch/home-bar support; preserve these when editing padding/margin on fixed elements.
