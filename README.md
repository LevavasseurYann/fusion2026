# ФУЗИОН 2026 — Festival Program

> Single-file progressive web app for the Fusion Festival 2026 program.
> 404 acts · June 24–28 · Lärz Airfield, Germany

---

## Overview

A fully standalone HTML app to browse, filter, and track acts at Fusion Festival 2026. No server, no build step, no dependencies — one file you can open locally, share, or drop on any static host.

Designed for mobile-first use in the field.

---

## Features

| Feature | Details |
|---|---|
| **Full-text search** | Real-time (120ms debounce), searches act names |
| **Type filters** | 16 act types (Band, DJ, Performance, Theater…) |
| **Music genre filters** | 26 genres with color coding |
| **Liked acts** | Star any act, view them in a dedicated tab, persisted in `localStorage` |
| **Visited tracking** | Tracks which acts you've opened, with visual attenuation |
| **Card expansion** | Long descriptions expand in-place with `▾ more` |
| **PWA / Add to Home Screen** | Installable on Android (Chrome) and iOS (Safari) |
| **Offline** | 100% self-contained — works with no network once loaded |
| **Easter egg** | Something lurks in the filter list. Look carefully. |

---

## Architecture

**Single-file app.** Everything is inlined:

```
fusion2026.html  (362 KB)
├── CSS           — styles, animations, responsive layout
├── JavaScript    — filtering, rendering, localStorage persistence
├── JSON data     — 404 acts embedded as const D = [...]
└── Base64 image  — easter egg asset embedded directly
```

No framework. No bundler. No CDN calls. Works on `file://` and any static host.

---

## File structure

```
fusion2026/
├── fusion2026.html     # The app — deploy this
├── fusion_clean.json   # Source data — 404 acts
├── benjix.jpg          # Easter egg image source
├── .gitignore
└── README.md
```

`fusion_clean.json` and `benjix.jpg` are source files. The app is fully contained in `fusion2026.html` — they're kept here to allow rebuilds if the data changes.

---

## Data format

`fusion_clean.json` is an array of act objects:

```json
{
  "n": "Act Name",
  "g": "Band",
  "m": ["Techno", "Experimental & Avantgarde"],
  "d": "Description text (may be truncated at ~250 chars)",
  "link": "https://...",
  "link_type": "website" | "fusion" | "search"
}
```

| Field | Type | Description |
|---|---|---|
| `n` | string | Act name (used as unique identifier) |
| `g` | string | Act type — one of 16 values in `TO` array |
| `m` | string[] | Music genres — zero or more |
| `d` | string | Description (optional) |
| `link` | string | External link |
| `link_type` | string | `website` (green), `fusion` (yellow), `search` (grey) |

---

## Deployment

**Netlify** — drag and drop `fusion2026.html` into a new site. Done.

**Local** — open `fusion2026.html` directly in any browser.

**Any static host** — upload `fusion2026.html` as the only file. No server configuration needed.

---

## Rebuilding the HTML

If `fusion_clean.json` changes, update the embedded data:

1. Minify / format `fusion_clean.json` as needed
2. In `fusion2026.html`, replace the content of `const D = [...]` (line ~245) with the new array
3. To re-embed the easter egg image: provide `benjix.jpg` locally (not tracked in git), compress to 600px wide at 72% JPEG quality, base64-encode it, replace the three `src="data:image/jpeg;base64,..."` occurrences in the `#clown-modal` HTML. The image is already embedded in the current `fusion2026.html` — this step is only needed if you rebuild from scratch.

---

## Browser support

Chrome 90+, Firefox 90+, Safari 14+, Edge 90+. Any recent mobile browser.

`-webkit-line-clamp` is used for description truncation — supported everywhere that matters.

---

## Filter state persistence

The following state survives page reload via `localStorage` (key prefix `ff26`):

| Key | Stores |
|---|---|
| `ff26` | Liked act names (JSON array) |
| `ff26_vi` | Visited act names (JSON array) |
| `ff26_ven` | Visited tracking enabled (`1`/`0`) |
| `ff26_fopen` | Filter panel open/closed state (`1`/`0`) |

Clear `localStorage` to reset all state.
