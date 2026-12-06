---
title: AGENTS.md rules
input: full_diff
conclusion: neutral
---

Check this pull request against the project rules below.

@/AGENTS.md

Flag each change that breaks one of these rules with one inline comment that names the rule and suggests a fix. Pay most attention to:

- Work on the main thread that could delay the notch opening, such as running a plugin, reading files, or calling the network.
- Timers, polling, or animations that keep running while the notch is closed or a plugin is disabled.
- Code in `Plugins/` that imports app code instead of using the plugin system.
- New UI building blocks that no plugin uses.
- Hand edits to `Pith.xcodeproj`.

Report success if no rule is broken.
