# Craft-style look — changelog

Newest first. This folder is the fork's own layer; AFFiNE's files stay untouched except the single import line in `../index.ts`.

## 2026-12-02 — pass 1: base tokens
- **What:** added `tokens.css` — system font, 16px body with more line spacing, bolder headings, 820px reading column, rounder corners, warm off-white app background, softer layered shadows, softer dark mode.
- **Why:** these values change the whole app's feel at once and are the base the card and block passes build on.
- **Where the old version lives:** nothing replaced. AFFiNE's original values are still in `@toeverything/theme`; removing the import line in `../index.ts` restores them exactly.
