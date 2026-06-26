# JSON Viewer

A single-file, offline-capable JSON viewer. Drop a `.json` file on the window
and explore it as a collapsible, color-coded tree. No build step, no install —
and **no external/CDN dependencies**, so it works fully offline from the first
load.

Hosted from this repo's `gh-pages`-style `main` branch — `index.html` is the
whole app. The service worker (`sw.js`) caches the page so it keeps working
offline.

Built as a sibling to [`markdown-viewer`](https://github.com/dx0ne/markdown-viewer):
same working loop, same PWA plumbing, same ten color schemes.

## Using it

Four ways to open a document:

- **Drag-and-drop** a JSON file (or a whole folder) onto the window.
- **Open…** button (or `Ctrl+O`) — file picker.
- **Folder…** button — browse every JSON file under a directory (Chrome/Edge).
- **Paste** JSON into the page with `Ctrl+V`.

Then explore:

- **Click a key** to copy its path (`$.author.email`, `$.scores[2]`).
- **Click a value** to copy the value itself.
- **Hover any row** and click the ⧉ button to copy that node (and its subtree)
  as formatted JSON.
- **Search** (`Ctrl+F`) filters the tree to matching keys/values, expands the
  ancestors, and highlights the hits.
- **Expand all / Collapse all** (`]` / `[`).
- **Raw** toggles a syntax-highlighted, pretty-printed view of the whole file.
- **Copy** copies the entire formatted JSON.
- `Ctrl+S` exports a standalone HTML file — a self-contained, **zero-JS**
  collapsible tree built from native `<details>` elements.
- `Ctrl+B` toggles the sidebar; `?` opens the shortcut list.

The sidebar has two sections: a **Files** list (when a folder is open) and an
**Outline** of the document's top-level keys/indices with a live scrollspy.

### Formats & tolerance

`.json` is the core format, but the viewer is forgiving:

- **JSONC / JSON5-ish** — if strict parsing fails, it retries after stripping
  `//` and `/* */` comments and trailing commas, and tells you it repaired.
- **NDJSON / JSON Lines** (`.ndjson`, `.jsonl`, or any file that's one JSON
  value per line) is parsed into an array of records.
- Invalid JSON shows a parse-error panel with the message and a pointer to the
  offending line and column.

Color-coding is type-aware and re-skins with every theme: keys, strings,
numbers, booleans, and `null` each get their own hue.

## The `.cmd` / `.ps1` launcher trick

`jsonviewer.cmd` and `jsonviewer.ps1` let you open a local `.json` file in the
viewer straight from Explorer, the Run dialog, or another script — without
spinning up a local web server.

```cmd
jsonviewer.cmd "C:\path\to\data.json"
```

Drop `jsonviewer.cmd` (or both files) somewhere on your `PATH`, or right-click →
"Open with…" → set as the default handler for `.json`. The script:

1. Reads the file as bytes (max 1.5 MB — browsers get unreliable past that for
   what comes next).
2. Encodes it as URL-safe base64 (`+/` → `-_`, padding stripped).
3. Opens `file:///…/index.html#json=<base64>&name=<escaped-filename>` in Chrome
   (`--app=` mode), falling back to Edge, then the default browser.

### URL-hash protocol

The viewer reads two params off `location.hash`:

| Param  | Value                                                              |
|--------|-------------------------------------------------------------------|
| `json` | URL-safe base64 of the raw JSON bytes (UTF-8). Padding stripped.   |
| `name` | `encodeURIComponent`'d filename — shown in the title bar.          |

Example: `index.html#json=eyJhIjoxfQ&name=data.json`

The data lives entirely in the fragment, so it never hits the network — and
since the viewer runs from `file://`, no server is involved. Anything that can
build that URL can drive the viewer; the PowerShell launcher is just one option.

## Files

| File              | Purpose                                                 |
|-------------------|---------------------------------------------------------|
| `index.html`      | The entire app (HTML + CSS + JS), zero dependencies.    |
| `sw.js`           | Service worker — caches the app for offline use.        |
| `manifest.json`   | PWA manifest (installable, file-handler registration).  |
| `jsonviewer.cmd`  | Windows shim → `jsonviewer.ps1`.                         |
| `jsonviewer.ps1`  | Builds the `#json=…` URL, launches Chrome/Edge in app mode. |
| `sample.json`     | Loaded by the **Sample** button (also bundled inline).  |
| `icon-*.png`      | PWA icons.                                               |

## Updating the service worker cache

`sw.js` pins assets by a `CACHE` version string. **Bump it whenever
`index.html` (or any cached asset) changes**, otherwise returning users keep
the stale copy until they hard-reload.
