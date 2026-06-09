# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

CasaControl is a mobile-first single-page family finance app delivered as a single `index.html` file. No build step, no bundler. Runs by opening `index.html` in a browser or any static server. Data syncs across devices in real-time via Firebase Firestore; without a Firebase config it falls back to localStorage (local mode).

## Running locally

```bash
# Any static server — pick whichever is available:
npx serve .
python -m http.server 8080
# Or open index.html directly (file:// works, but Firebase auth needs HTTPS or localhost)
```

Test mobile layout via browser DevTools → Device Toolbar → any phone preset (portrait only).

## Firebase setup (required for multi-device sync)

1. Create a project at firebase.google.com (free tier)
2. Add a Web app (`</>`)
3. Copy the `firebaseConfig` object into the `FIREBASE_CONFIG` constant at the top of the `<script>` block
4. In Firebase console: enable **Authentication → Anonymous** sign-in
5. Enable **Firestore Database** (start in test mode or apply the rules below)

**Recommended Firestore security rules** (allows any anonymous authenticated user):
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Architecture

Everything lives in `index.html` in three sections:

### CSS (top `<style>` block)
Custom class system — Tailwind CDN is only used for utility helpers. Key classes:
- `.glass` / `.glass-sm` — frosted glassmorphism cards
- `.stat-card.[cyan|green|red|purple]` — dashboard stat cards (colored orb via `::before`)
- `.btn`, `.btn-primary`, `.btn-success`, `.btn-ghost`, `.btn-danger` — button variants
- `.modal-overlay` / `.modal-sheet` — bottom-sheet modal (CSS-animated, toggled via `.open` class)
- `.tx-row` — transaction list row
- `.bill-card` / `.bill-card.pago` / `.bill-card.atrasado` — bills display variants
- `.fab` — floating action button, positioned above bottom nav
- `.screen` / `.screen.active` — screen visibility toggle
- `#bottom-nav` / `.nav-btn.active` — fixed bottom navigation

### HTML (body)
Flat structure. Always-present elements (never removed from DOM, only shown/hidden):
- `#config-warning` — shown when `FIREBASE_CONFIG` still has placeholder values
- `#loading-screen` — shown during Firebase auth check
- `#setup-screen` — shown on first use (name + avatar selection)
- 5 modals: `#modal-expense`, `#modal-income`, `#modal-conta`, `#modal-invoice`, `#modal-moradores`
- 5 screens: `#screen-dashboard`, `#screen-expenses`, `#screen-incomes`, `#screen-scan`, `#screen-contas`
- `#bottom-nav` — hidden until login completes

### JavaScript (`<script>` block)

**Startup flow:**
```
iniciarFirebase()
  → config is placeholder → show #config-warning
  → Firebase OK → auth.onAuthStateChanged
      → user exists in moradores collection → iniciarApp()
      → user not found → initSetupScreen()
  → usarSemFirebase() → load from localStorage → iniciarApp()

iniciarApp()
  → if Firebase: attach onSnapshot listeners for all 5 collections
  → if local: load from localStorage
  → showScreen('dashboard')
```

**State object** — single source of truth, populated by Firestore listeners (or localStorage):
```js
state = {
  despesas: [],   // { id, descricao, valor, data, categoria, adicionadoPor }
  receitas: [],   // { id, fonte, valor, data, categoria, adicionadoPor }
  contas: [],     // { id, nome, valor, vence, pago, pagoPor, pagoEm }
  historico: [],  // { id, mercado, total, data, produtos, adicionadoPor }
  moradores: [],  // { uid, nome, avatar, cor }
  notaTemp: null, // temporary NFC-e parse result
}
```

**Render functions** — each rebuilds its screen's innerHTML from `state`. Always call `renderDashboard()` after any state mutation to keep the summary stats in sync:
- `renderDashboard()` — stats, category bars, bills summary, recent transactions, moradores dots
- `renderExpenses(list?)` — accepts a filtered list; defaults to `state.despesas`
- `renderIncomes()` — income list
- `renderContas()` — splits into pending / paid sections; calls `billCard(c)` for each
- `renderScanHistory()` — NFC-e scan list
- `renderMoradoresDots()` — avatar circles in header
- `renderMoradoresList()` — modal list of all family members

**CRUD pattern** — every mutation checks `modoLocal`:
- Local mode: mutate `state` array → `salvarLocal(key, data)` → call render functions
- Firebase mode: write to Firestore only; `onSnapshot` listener triggers re-render automatically

**Bills (contas) payment tracking:**
- `pagarConta(id)` — sets `pago: true`, `pagoPor: currentUser.nome`, `pagoEm: serverTimestamp()`
- `despagarConta(id)` — resets those three fields
- `diasRestantes(dateStr)` — returns signed integer (negative = overdue), used for color-coding

**Key conventions:**
- Category strings include emoji prefix: `'🛒 Mercado'`. Emoji extracted with `.split(' ')[0]`, label with `.replace(/^\S+\s/, '')`. Keep this format.
- `currentUser` shape: `{ uid, nome, avatar, cor }`. Always attach `adicionadoPor: currentUser?.nome` when writing records.
- `modoLocal` flag controls which persistence path is used — check it in every async CRUD function.
- `localId` counter provides IDs in local mode (`localId++` on each insert, prefixed by type: `'dep-'`, `'rec-'`, `'ct-'`, `'h-'`).
- In Firebase mode, `id` comes from the Firestore document ID (`d.id`); in local mode it's set manually before pushing to state.
- Icons are inline SVG only — no external icon library.
- `env(safe-area-inset-*)` is used on all fixed elements — preserve when editing padding/margin.
