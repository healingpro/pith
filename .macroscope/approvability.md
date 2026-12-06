---
mode: strict
conclusion: neutral
neverApprove:
  - ".macroscope/**"
  - "AGENTS.md"
  - "CLAUDE.md"
  - ".github/**"
  - ".githooks/**"
  - "Makefile"
  - "project.yml"
  - "PithKit/**"
---

Hold for a human any change to how Pith starts, runs, trusts, or stops plugins, wherever that code lives.
Hold for a human any change that adds a network call, reads files outside a plugin's own folder, or reads the clipboard.
