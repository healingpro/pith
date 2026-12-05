# Pith

An open-source, extensible macOS notch platform. It works like SwiftBar or Raycast, but in the notch.

Pith draws the notch window, its spring animations and its dark styling. Plugins supply the content. A plugin is a folder with a `manifest.json` plus any script or program that prints JSON, written in any language.

Pith ships with three built-in plugins: Media, Clipboard and AI Usage. They use the same plugin system as everyone else's, so contributors can copy them as templates.

> Pith is early, and nothing works yet. See [docs/architecture.md](docs/architecture.md) for the plan.

## Building from source

You need macOS 15 or newer, Xcode, and [XcodeGen](https://github.com/yonaskolb/XcodeGen). Install XcodeGen with `brew install xcodegen`.

```sh
make project   # generate the Xcode project
make run       # build and open Pith
make test      # run the tests
```

## License

MIT
