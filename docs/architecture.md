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
  demo/              shows every UI block, for eyeballing visuals, Debug and tests only
  hello-shell/       minimal zsh example for contributors, Debug and tests only
docs/
```

`PithKit` has no UI, so tests can cover parsing, running and caching without a screen.

`media`, `clipboard` and `ai-usage` stay in `Plugins/` as standalone Swift packages outside `project.yml`. Each has a `Package.swift` file and a `manifest.json` file, so it cannot import `App` or `PithKit`. Contributors can copy any of them as a template for a standalone marketplace repo. Release builds of `Pith.app` exclude `demo` and `hello-shell`.

## The notch window

- **Switching plugins:** small icons or tabs along the top switch between plugins, and Pith remembers the last one used.
- **Display:** the user picks which display it appears on in settings.

## Plugins

### Where they live

- User plugins live in `~/Library/Application Support/Pith/Plugins/<plugin-id>/`. Users install them through the marketplace or drop folders in by hand. Pith's menu has an "Open Plugins Folder" item.
- Built-ins ship inside the Release app bundle and use the same format. Pith trusts them without asking. Debug and test builds also bundle `demo` and `hello-shell`.
- When a plugin with the same `id` exists in both the app bundle and `Application Support`, a marketplace override wins only when its version is newer than the bundled version. Once a Pith update ships an equal or newer built-in, Pith loads the bundled copy again. A folder dropped in by hand always overrides the bundled copy for local development.
- Turning off a built-in in Settings stops its process and hides it from the notch. Pith never modifies its own signed app bundle. Users can delete plugins in `Application Support`, and deleting an override restores the bundled built-in.

### manifest.json

This is a draft. Fields added later for the marketplace must not break existing plugins.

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
- Optional `settings` lists per-plugin preferences that Pith renders under that plugin in Settings, so `App/` never hardcodes plugin UI. Version 1 supports only boolean toggles, such as `{"key": "showPasswords", "type": "bool", "label": "Show passwords", "default": false}`. Add other input types only when a real plugin needs them. Pith stores setting values per plugin ID outside the plugin folder, so toggling a setting never alters plugin files or triggers the Allow prompt. Pith passes values through `PITH_SETTING_<KEY>` environment variables and restarts stream plugins when a value changes.
- The local runtime runs any executable that prints JSON, including Swift, shell, Python and Go programs.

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

- Installing a plugin from the marketplace shows its declared permissions and "Verified ✓" badge. Confirming the install counts as allowing that exact version, with no second prompt.
- A plugin dropped in by hand, or any installed plugin whose files change later, triggers the "Allow this plugin?" prompt. The prompt lists declared permissions and shows "Verified ✓" or "Not reviewed ⚠️". Pith remembers the answer.

## Built-in plugins

All three are compiled standalone Swift packages outside `project.yml`, for fast startup and no external dependencies. `hello-shell` is the simple script example for contributors.

### Media (stream)

- **Source:** wraps the bundled [`mediaremote-adapter`](https://github.com/ungive/mediaremote-adapter) and uses its `stream` output. Since macOS 15.4, apps without Apple's entitlement can't read "now playing", and this adapter is the workaround other notch apps use. It hasn't been confirmed to work on macOS 27 yet, so test it first.
- **Shows:** artwork, title, artist, progress, and previous / play-pause / next, for any app.
- **If the adapter stops working:** show "Media info unavailable". There's no other fallback in version 1.

### Clipboard (stream)

- **Watching:** macOS keeps only the current clipboard item, so history needs a long-running watcher. The plugin checks the clipboard's change counter and reads the contents only when the counter changes. Checking the counter costs almost no CPU and doesn't trigger macOS's clipboard privacy alert. Plan for a permission step anyway.
- **History:** the last 50 items, text and images, stored only on this Mac. Clicking an item copies it back.
- **Passwords:** items that password managers mark as concealed are hidden by default. The plugin declares a boolean setting in `manifest.json` to show them.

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
- Per-plugin settings from each plugin's `manifest.json`
- Which display the notch appears on
- Open Plugins Folder

## Build order

1. **Plugin system:** runner, cache, blocks, plugin settings, bundled and `Application Support` override rules, and the `demo` and `hello-shell` plugins.
2. Media.
3. AI Usage.
4. Clipboard.
5. Allow prompt and settings window.

Each step ends with `make test` passing and a manual look at the real app. The Marketplace tab and `pith-registry` follow once steps 1 through 5 work and `apiVersion` 1 is stable.

## Later (not version 1)

- **Distribution:** an Apple Developer account, signing and notarization, Sparkle updates, and a Homebrew cask. Pith's top-right menu bar menu and Settings both offer "Check for Updates..." to update `Pith.app` and its built-ins. macOS shows Gatekeeper warnings for unsigned apps, and Homebrew is removing unsigned apps from its main cask list.
- **Plugin marketplace:**
  - Pith Settings has a Marketplace tab to install and update community plugins, extra official plugins and built-in hotfixes.
  - The marketplace reads from a separate `pith-registry` GitHub repo. Each entry stores plugin metadata, a pinned git commit and a SHA-256 hash for a plugin hosted in its own GitHub repo.
  - The marketplace accepts only Swift packages and dependency-free `/bin/zsh` scripts. Merging a reviewed pull request runs `pith-registry` CI to compile Swift plugins into universal macOS binaries, package the verified archive, and publish an updated static `index.json`.
  - "Verified ✓" means a reviewer approved that exact commit and `pith-registry` CI built and hashed the archive. Pith checks the SHA-256 hash on download. Any later file change drops verification and triggers the Allow prompt again.
