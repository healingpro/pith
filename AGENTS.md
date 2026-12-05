# Pith

An open-source macOS notch platform, like SwiftBar or Raycast but for the notch. Pith handles the window, the animations and the visual polish. Plugins provide the content. The full design is in [docs/architecture.md](docs/architecture.md). Read the section you're working on before you build it.

The owner is not a developer. Explain results in plain language, without jargon.

## Stack

- Swift and SwiftUI, for macOS 15 and newer.
- The Xcode project is generated from `project.yml` by XcodeGen. Never hand-edit `Pith.xcodeproj`. Edit `project.yml`, then run `make project`.

## Commands

- `make project`: regenerate the Xcode project.
- `make run`: build and open Pith.
- `make test`: run the automatic checks. Run this before saying you're done, and report what it printed.

## Rules

- **Never wait on plugins.** Opening the notch shows each plugin's last result right away. Running a plugin, reading files and calling the network all happen off the main thread.
- **Lightweight is a feature.**
  - Pith uses near-zero CPU when idle and stays well under 50 MB of memory.
  - No timers or animations run while nobody can see them.
  - Disabled plugins are stopped completely.
  - Treat any increase in resource use as a bug.
- **Speed.** The notch starts opening on the next frame after the pointer arrives, and animations hold the display's full refresh rate.
- **Built-in plugins use only the public plugin system.** They live in `Plugins/` and never import app code. If a built-in needs something the plugin system can't do, change the plugin system, then document it in `docs/architecture.md`.
- **Add a UI building block only when a real plugin needs it.**
- **Skills first.** Use the installed Swift and macOS skills for their topics: `build`, `notch-ui`, `macos-patterns`, `swift-testing-pro` and `settings-ui`.
- **Context7 for everything else.** Before writing code that uses a third-party library, framework or API that the skills don't cover, look it up with Context7. Never rely on memory for APIs, setup or config. If Context7 has no match, say so before guessing.
- **Keep the docs shrinking.** When a piece gets built, turn its rules in `docs/architecture.md` into tests or folder structure where possible, then delete that prose.
