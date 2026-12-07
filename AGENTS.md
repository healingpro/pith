# Pith

An open-source, extensible macOS notch platform. Hovering over the notch opens a panel filled by plugins. Pith draws the notch window, its animations and its dark styling. Plugins provide the content. The full design is in [docs/architecture.md](docs/architecture.md). Read the section you're working on before you build it.

## Stack

- Swift and SwiftUI, for macOS 15 and newer.
- The Xcode project is generated from `project.yml` by XcodeGen. Never hand-edit `Pith.xcodeproj`. Edit `project.yml`, then run `make project`.

## Commands

- `make project`: regenerate the Xcode project.
- `make run`: build and open Pith.
- `make test`: run the automatic checks. Run this before saying you're done, and report what it printed.

## Rules

- **Never wait on plugins.** Opening the notch shows each plugin's last result right away. Running a plugin, reading files and calling the network all happen off the main thread.
- **Keep resource use low.**
  - Pith uses near-zero CPU when idle and stays well under 50 MB of memory.
  - No timers or animations run while nobody can see them.
  - Disabled plugins are stopped completely.
  - Treat any increase in resource use as a bug.
- **Open on the next frame.** The notch starts opening on the next frame after the pointer arrives, and animations hold the display's full refresh rate.
- **Built-in plugins use only the public plugin system.** They live in `Plugins/` as standalone Swift packages (separate from `project.yml`) and never import `App` or `PithKit`, and `App/` never hardcodes logic or settings for any specific plugin. If a built-in needs something the plugin system can't do, change the plugin system, then document it in `docs/architecture.md`.
- **Add a UI building block only when a real plugin needs it.**
- **Keep the docs shrinking.** When a piece gets built, turn its rules in `docs/architecture.md` into tests or folder structure where possible, then delete that prose.
