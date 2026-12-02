# Craft-style look — changelog

Newest first. This folder is the fork's own layer; AFFiNE's files stay untouched except the single import line in `../index.ts`.

## 2026-12-02 — moved onto AFFiNE's stable release
- **What:** the `phoenix` branch is now AFFiNE **v0.27.4** (latest stable) plus this layer, made by `.github/phoenix/update-from-affine.sh`. A weekly job (`.github/workflows/phoenix-update.yml`) repeats this for each new stable release and opens a pull request for approval.
- **Why:** the fork was copied from AFFiNE's in-progress `canary` branch; stable releases are tested.
- **Where the old version lives:** the canary-based work is unchanged on the `craft-look` branch.

## 2026-12-02 — passes 2–6: cards, blocks, page, sidebar, motion
- **What:** added `cards.css` (page links, bookmarks, attachments as soft lifted cards), `blocks.css` (headings, quotes, callouts, code, dividers), `page.css` (big bold title), `sidebar.css` (open page as a rounded pill), `motion.css` (gentle page fade-in, off when the device asks for reduced motion). `index.css` loads all of them; the import line in `../index.ts` now points to `index.css` instead of `tokens.css`.
- **Why:** the Craft feel asked for: card and block looks, overall calm polish. AFFiNE's behaviour is unchanged; only looks.
- **Where the old version lives:** nothing replaced. Pass 1's direct `tokens.css` import is in commit `7a9dffb` on `craft-look`.

## 2026-12-02 — pass 1: base tokens
- **What:** added `tokens.css` — system font, 16px body with more line spacing, bolder headings, 820px reading column, rounder corners, warm off-white app background, softer layered shadows, softer dark mode.
- **Why:** these values change the whole app's feel at once and are the base the card and block passes build on.
- **Where the old version lives:** nothing replaced. AFFiNE's original values are still in `@toeverything/theme`; removing the import line in `../index.ts` restores them exactly.
