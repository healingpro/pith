# Pith architecture

This is the build plan, settled before any code existed. When a piece gets built, its rules move into tests or folder structure, and that piece's section here gets deleted. The doc should shrink as the app grows.

## Goals

- **Plugins describe, Pith draws.** Pith draws the notch window, its size and position, its spring animations and its dark styling. Plugins only describe what to show.
- **Fastest notch app available.** The notch opens on the next frame and never waits for a plugin.
- **Lightest notch app available.** Pith uses near-zero CPU when idle, stays well under 50 MB of memory, and does no work that nobody can see.
- **Three built-ins and nothing more.** Media, Clipboard and AI Usage use the public plugin system, so contributors can copy them as templates.

## Platform

- Swift and SwiftUI, for macOS 15 Sequoia and newer.
- XcodeGen generates the Xcode project from `project.yml`. Git ignores the generated `Pith.xcodeproj`.
- Tests use Swift Testing.

## Planned layout

```
project.yml          XcodeGen project description
Makefile             make project / run / test
App/                 The Pith app: notch window, animation, rendering, settings
PithKit/             UI-free core: manifest + output parsing, plugin runner, cache
Plugins/
  media/             built-in, Swift
  clipboard/         built-in, Swift
  ai-usage/          built-in, Swift
  demo/              shows every UI block, for eyeballing visuals
  hello-shell/       minimal zsh example for contributors
Tests/               Swift Testing, mostly against PithKit
docs/
```

`PithKit` has no UI, so tests can cover parsing, running and caching without a screen.

## The notch window

- **Notch Macs:** read the notch size from `NSScreen`'s `safeAreaInsets`, `auxiliaryTopLeftArea` and `auxiliaryTopRightArea`.
- **Older Macs and external displays:** when `auxiliaryTopLeftArea` is nil, the screen has no notch, so draw a black fake-notch pill at the top center that behaves the same way.
- **Opening and closing:** hovering grows the notch open with a spring animation, and moving away closes it. Clicking pins it open.
- **Switching plugins:** small icons or tabs along the top switch between plugins, and Pith remembers the last one used.
- **Display:** the user picks which display it appears on in settings.

## Plugins

### Where they live

- User plugins: `~/Library/Application Support/Pith/Plugins/<plugin-id>/`. Pith's menu has an "Open Plugins Folder" item.
- Built-ins ship inside the app bundle and use the same format. Pith trusts them without asking.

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

- The first time a community plugin runs, Pith asks "Allow this plugin?", lists its declared permissions, and remembers the answer.
- If the plugin's files change, Pith asks again.

## Built-in plugins

All three are tiny compiled Swift programs, for the fastest startup and no dependencies. `hello-shell` is the simple script example for contributors.

### Media (stream)

- **Source:** wraps the bundled [`mediaremote-adapter`](https://github.com/ungive/mediaremote-adapter) and uses its `stream` output. Since macOS 15.4, apps without Apple's entitlement can't read "now playing", and this adapter is the workaround other notch apps use. It hasn't been confirmed to work on macOS 27 yet, so test it first.
- **Shows:** artwork, title, artist, progress, and previous / play-pause / next, for any app.
- **If the adapter stops working:** show "Media info unavailable". There's no other fallback in version 1.

### Clipboard (stream)

- **Watching:** macOS keeps only the current clipboard item, so history needs a long-running watcher. The plugin checks the clipboard's change counter and reads the contents only when the counter changes. Checking the counter costs almost no CPU and doesn't trigger macOS's clipboard privacy alert. Plan for a permission step anyway.
- **History:** the last 50 items, text and images, stored only on this Mac. Clicking an item copies it back.
- **Passwords:** items that password managers mark as concealed are hidden by default. A settings switch shows them.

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
- Which display the notch appears on
- Show passwords in clipboard history
- Open Plugins Folder

## Build order

1. **Notch window:** real and fake notch, hover and spring animation, placeholder content.
2. **Plugin system:** runner, cache, blocks, and the `demo` and `hello-shell` plugins.
3. Media.
4. AI Usage.
5. Clipboard.
6. Allow prompt and settings window.

Each step ends with `make test` passing and a manual look at the real app.

## Later (not version 1)

- **Distribution:** an Apple Developer account, signing and notarization, then Sparkle auto-updates and a Homebrew cask. macOS shows Gatekeeper warnings for unsigned apps, and Homebrew is removing unsigned apps from its main cask list.
- **Plugin store:**
  - A separate public GitHub repo. Plugins are submitted there and reviewers check the code.
  - "Verified" means a reviewer approved one exact version, and Pith checks a fingerprint of the files. Any update drops the badge until it's reviewed again.
  - Pith still shows the Allow prompt for every community plugin, labeled "Verified ✓" or "Not reviewed ⚠️".
