# Pith

An open-source, extensible macOS notch platform: SwiftBar or Raycast, but for the notch.

Pith handles the window, the spring animations and the dark-mode polish. Plugins supply the content. A plugin is a folder with a `manifest.json` plus any script or program that prints JSON, written in whatever language you like.

Three built-in plugins (Media, Clipboard and AI Usage) work out of the box. They're built on the same plugin system as everyone else's, so they double as templates to copy.

> **Status:** early. Nothing works yet. See [docs/architecture.md](docs/architecture.md) for the plan.

## Building from source

You need macOS 15 or newer, Xcode, and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```sh
make project   # generate the Xcode project
make run       # build and open Pith
make test      # run the tests
```

## License

MIT
