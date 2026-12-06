# Contributing to Pith

Thanks for helping. Pith is early, so check [docs/architecture.md](docs/architecture.md) for the plan before starting something big, and open an issue or a discussion first for anything larger than a small fix.

## Setup

You need macOS 15 or newer, Xcode, and Homebrew.

```sh
brew install xcodegen swiftlint
make setup     # run the checks before every push
```

Once build step 1 lands, these build and open the app:

```sh
make project   # generate the Xcode project
make run       # build and open Pith
```

## Checks

| Command | What it does |
|---|---|
| `make format` | Fixes formatting with Apple's `swift format` |
| `make lint` | Runs SwiftLint |
| `make test` | Runs the tests |
| `make check` | Runs all three, the same way CI does |

CI runs `make check` on every pull request, and a pull request can't merge until it passes.

## Pull requests

- Keep each pull request to one change.
- Title it with a short sentence that starts with a verb, such as "Add clipboard plugin" or "Fix notch flicker on external displays". The title becomes the line in the history and in the release notes.
- Follow the rules in [AGENTS.md](AGENTS.md). They apply to people and AI tools alike.
- Macroscope, an AI reviewer, comments on pull requests. Its comments are advice: fix what's right and reply to what isn't.

## Writing a plugin

A plugin is a folder with a `manifest.json` and a script or program that prints JSON. The format is in [docs/architecture.md](docs/architecture.md#plugins). The built-in plugins in `Plugins/` are working examples to copy.

## AI coding tools

The maintainers use these skill packs with AI coding tools. They're optional, and they aren't stored in this repo:

```sh
npx skills add fayazara/macos-app-skills
npx skills add https://github.com/twostraws/swift-testing-agent-skill --skill swift-testing-pro
```

## Security

Report security problems privately. See [SECURITY.md](SECURITY.md).
