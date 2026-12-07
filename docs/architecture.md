# Pith architecture

This is the build plan, settled before any code existed. When a piece gets built, its rules move into tests or folder structure, and that piece's section here gets deleted. The doc should shrink as the app grows.

## Goals

- **Plugins describe, Pith draws.** Pith draws the notch window, its size and position, its spring animations and its dark styling. Plugins only describe what to show.
- **Fastest notch app available.** The notch opens on the next frame and never waits for a plugin.
- **Lightest notch app available.** Pith uses near-zero CPU when idle, stays well under 50 MB of memory, and does no work that nobody can see.
- **Three built-ins and nothing more.** Media, Clipboard and AI Usage use the public plugin system, so contributors can copy them as templates.

## Platform

- Swift and SwiftUI, for macOS 15 Sequoia and newer.

## Planned layout

```
PithKit/             UI-free core: manifest + output parsing, plugin runner, cache
Plugins/
  media/             built-in, standalone Swift package
  clipboard/         built-in, standalone Swift package
  ai-usage/          built-in, standalone Swift package
  demo/              shows every UI block, for eyeballing visuals (dev/test only)
  hello-shell/       minimal zsh example for contributors (dev/test only)
docs/
```

`PithKit` has no UI, so tests can cover parsing, running and caching without a screen.

`media`, `clipboard` and `ai-usage` stay permanently in `Plugins/` as standalone Swift packages (`Package.swift` + `manifest.json`) separate from `project.yml`, so they cannot import `App` or `PithKit` and double as copy-paste templates for standalone Marketplace repos. `demo` and `hello-shell` stay for tests, Debug builds and contributor examples, and are excluded from Release `Pith.app` bundles.

## The notch window

- **Switching plugins:** small icons or tabs along the top switch between plugins, and Pith remembers the last one used.
- **Display:** the user picks which display it appears on in settings.

## Plugins

### Where they live

- User plugins: `~/Library/Application Support/Pith/Plugins/<plugin-id>/` (installed via the Marketplace or dropped in manually). Pith's menu has an "Open Plugins Folder" item.
- Built-ins (`media`, `clipboard`, `ai-usage`) ship inside the Release app bundle and use the same format. Pith trusts them without asking. (`demo` and `hello-shell` are included only in Debug/test builds.)
- **Overrides:** if a plugin with the same `id` exists in both the app bundle and `Application Support`, a Marketplace-installed override wins only when its version is newer than the bundled version (falling back to the bundled copy once a Pith update catches up). Manually dropped local folders always override for development.
- **Disabling vs. uninstalling:** bundled built-ins are disabled via Settings (zero process, hidden from the notch) without modifying the signed `.app` bundle. User and Marketplace plugins in `Application Support` can be deleted outright; deleting an override reverts to the bundled copy.

### manifest.json

This is a draft. Fields added later for the store must not break existing plugins.

```json
{
  "apiVersion": 1,
  "id": "com.example.weather",
  "name": "Weather",
  "version": "1.0.0",
  "icon": "cloud.sun",
  "command": "./weather.sh",
  "mode": "interval",
  "interval": 300,
  "permissions": ["network"]
}
```

- `mode` is either `"interval"` or `"stream"`.
  - **Interval:** Pith runs `command` every `interval` seconds, reads the JSON it prints, and the program exits.
  - **Stream:** Pith starts `command` once and keeps it running. Each line it prints is a complete JSON update. Media and Clipboard use this mode.
- `permissions` declares what the plugin touches: `network`, `files`, `clipboard`. Pith shows the list but can't enforce it, and the Allow prompt says so.
- Optional `settings` declares per-plugin preferences rendered automatically under that plugin in Settings so `App/` never hardcodes plugin-specific UI. Starts with boolean toggles only (e.g. `{"key": "showPasswords", "type": "bool", "label": "Show passwords", "default": false}`); add other input types only when a real plugin needs them. Pith stores values per plugin ID outside the plugin folder (so toggling a setting never alters plugin files or re-triggers the Allow prompt) and passes them via `PITH_SETTING_<KEY>` environment variables, restarting stream plugins on change.
- **Languages:** the local runtime runs any executable that prints JSON (Swift, shell, Python, Go, etc.).

### Output

Each update is one JSON object: `{"apiVersion": 1, "view": <block>}`. Blocks nest.

Version 1 blocks:

| Block | Purpose |
|---|---|
| `text` | label or paragraph |
| `icon` | SF Symbol name |
| `image` | file path or base64 |
| `list` | rows of other blocks |
| `progress` | bar with value, label and optional reset time |
| `button` | label plus an action id |
| `media` | artwork, title, artist, elapsed and duration, previous / play-pause / next |

Pith animates the `media` progress bar itself from elapsed time and duration, so the plugin doesn't have to send an update every second.

### Actions

When a button is clicked:
- **Interval plugins:** Pith runs `command action <action-id>`.
- **Stream plugins:** Pith writes `{"action": "<action-id>"}` as a line to the plugin's input.

### Speed and resource use

- **Caching:** Pith keeps each plugin's last good output and draws it the moment the notch opens. A new result replaces it when it arrives.
- **Battery:** interval plugins refresh less often while the notch is closed and the Mac is on battery.
- **Timeouts:** an interval run that goes past its timeout is killed. A stream plugin that crashes is restarted with a growing delay.
- **Disabled plugins:** they get no process at all.
- **Broken JSON:** it shows a small error state for that plugin and never crashes Pith.

### Trust

- Confirming a Marketplace install shows the plugin's declared permissions and `"Verified ✓"` badge and counts as allowing that exact version (no immediate second prompt).
- Manually dropped plugins—or any installed plugin whose files change later—trigger the `"Allow this plugin?"` prompt, listing declared permissions and `"Verified ✓"` or `"Not reviewed ⚠️"`, and remembering the answer.

## Built-in plugins

All three are tiny standalone Swift packages (`Package.swift` + `manifest.json`) built independently of `project.yml`, for the fastest startup, compile-time isolation from `App` and `PithKit`, and zero dependencies. `hello-shell` is the simple script example for contributors.

### Media (stream)

- **Source:** wraps the bundled [`mediaremote-adapter`](https://github.com/ungive/mediaremote-adapter) and uses its `stream` output. Since macOS 15.4, apps without Apple's entitlement can't read "now playing", and this adapter is the workaround other notch apps use. It hasn't been confirmed to work on macOS 27 yet, so test it first.
- **Shows:** artwork, title, artist, progress, and previous / play-pause / next, for any app.
- **If the adapter stops working:** show "Media info unavailable". There's no other fallback in version 1.

### Clipboard (stream)

- **Watching:** macOS keeps only the current clipboard item, so history needs a long-running watcher. The plugin checks the clipboard's change counter and reads the contents only when the counter changes. Checking the counter costs almost no CPU and doesn't trigger macOS's clipboard privacy alert. Plan for a permission step anyway.
- **History:** the last 50 items, text and images, stored only on this Mac. Clicking an item copies it back.
- **Passwords:** items that password managers mark as concealed are hidden by default, toggled via a boolean setting declared in the plugin's `manifest.json`.

### AI Usage (interval)

For each tool, show progress bars for the 5-hour and weekly limits, plus reset times.

- **Claude Code:** read limits from `api.anthropic.com/api/oauth/usage`, the undocumented read-only endpoint that the claude-usage and cship tools use. Read token counts from the local logs in `~/.claude/projects/*.jsonl`.
- **Codex:** call the `account/rateLimits/read` method of `codex app-server`, which ships with the Codex CLI. Fall back to the logs in `~/.codex/sessions`.
- **Antigravity (experimental):** the same approach as CodexBar.
  - Find the running Antigravity language-server process, read its local pass-code from its launch arguments, and ask it locally for quota.
  - It only works while the Antigravity app is open. When the app is closed, show "Open Antigravity to see usage".
  - Never use Antigravity's login tokens. Posts on Google's AI developer forum say the terms allow account suspension for that.
  - Google may break this approach with any update.
  - Don't assume Antigravity's files live in `~/.gemini`. `GEMINI_CLI_HOME` overrides that folder, and apps that install Antigravity for you keep it elsewhere. T3 Code, for example, puts it under `~/.t3/tools/antigravity-acp` and `~/.t3/userdata/providers/antigravity`. Find the running process first, and check those folders for any file reads.

## Settings (version 1)

- Launch at login
- Turn plugins on and off, and reorder them
- Per-plugin settings rendered automatically from each plugin's `manifest.json`
- Which display the notch appears on
- Open Plugins Folder

## Build order

1. **Plugin system:** runner, cache, blocks, declarative plugin settings, bundled vs. `Application Support` override precedence, and the `demo` and `hello-shell` plugins.
2. Media.
3. AI Usage.
4. Clipboard.
5. Allow prompt and settings window.

Each step ends with `make test` passing and a manual look at the real app. The Marketplace tab and `pith-registry` follow once Steps 1–5 are solid and `apiVersion: 1` is proven.

## Later (not version 1)

- **Distribution:** an Apple Developer account, signing and notarization, then Sparkle auto-updates (`"Check for Updates..."` in Pith's top-right menu bar menu and Settings for updating `Pith.app` and its bundled defaults) and a Homebrew cask. macOS shows Gatekeeper warnings for unsigned apps, and Homebrew is removing unsigned apps from its main cask list.
- **Plugin marketplace:**
  - An in-app **Marketplace** tab in Pith Settings for browsing, installing, and updating community plugins, extra official plugins, and urgent hotfix overrides for built-in plugins.
  - Backed by a lightweight **`pith-registry`** GitHub repo storing plugin metadata, pinned git commits, and SHA-256 hashes pointing to plugins that live in their own separate GitHub repos.
  - Verified Marketplace submissions are restricted to **Swift** (compiled from the reviewed commit by `pith-registry` CI into zero-dependency universal macOS binaries) and **dependency-free stock macOS shell scripts** (`/bin/zsh`). Merging a reviewed PR builds and publishes the verified archive and updates a static `index.json`.
  - `"Verified ✓"` means a reviewer approved that exact commit and `pith-registry` CI built and hashed the archive; Pith verifies the SHA-256 on download, and any later file change drops verification and re-triggers the Allow prompt.
