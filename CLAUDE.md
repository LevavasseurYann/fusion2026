# ФУЗИОН 2026 — Festival Program App

> Context for Claude Code. Read automatically when this directory is opened.

---

## What this is

Single-file HTML app for the Fusion Festival 2026 program (404 acts, June 24–28, Lärz Airfield).
No framework, no bundler, no CDN calls — works on `file://` and any static host.

---

## File roles

| File | Role |
|---|---|
| `fusion2026.html` | The app — edit this, but deploy the built version |
| `fusion_clean.json` | Source data (404 acts) — do not embed directly into HTML without the build step |
| `benjix.jpg` | Easter egg image source — **NOT tracked in git**, place locally when needed |
| `build.ps1` | Injects `benjix.jpg` → `fusion2026.deploy.html` (the true deploy artifact) |
| `fusion2026.deploy.html` | Output of build — upload this to Netlify |

## Deployment

```powershell
# With easter egg (production build)
.\build.ps1
# → produces fusion2026.deploy.html — upload this to Netlify

# Without easter egg (debug / quick share)
# Just open fusion2026.html directly — benjix.jpg slots are left empty
```

---

## Architecture constraints

- **No framework** — vanilla JS only. No imports, no bundler, no CDN links.
- **Single file** — everything (CSS, JS, data, base64 image) is inlined in `fusion2026.html`.
- **Data** is embedded as `const D = [...]` around line ~245 in the HTML.
- **Easter egg image** uses `src="" data-inject="benjix"` as placeholder; `build.ps1` replaces it with a base64 string.
- **State persists via `localStorage`** — key prefix `ff26` (liked acts, visited, filter panel state).

---

## Data format (fusion_clean.json)

```json
{
  "n": "Act Name",          // unique identifier
  "g": "Band",              // one of 16 act types (TO array)
  "m": ["Techno"],          // music genres, zero or more
  "d": "Description...",    // optional, may be truncated at ~250 chars
  "link": "https://...",
  "link_type": "website" | "fusion" | "search"
}
```

---

## Key JS globals (inside fusion2026.html)

- `D` — acts array (404 items)
- `TO` — act types array (16 values)
- `GENRE_COLORS` — genre → CSS color mapping
- `ff26` localStorage key prefix

---

## Conventions

- Edit `fusion2026.html` for code/style changes
- If data changes: update `const D = [...]` in the HTML (line ~245), source from `fusion_clean.json`
- Never commit `benjix.jpg` or `fusion2026.deploy.html`
- Browser support target: Chrome 90+, Firefox 90+, Safari 14+, Edge 90+
