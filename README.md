# Pith

An open-source, extensible macOS notch platform. Hover over your Mac's notch and it opens into a small panel showing what's playing, your clipboard history, your AI usage, or anything a plugin adds.

Pith draws the notch window, its spring animations and its dark styling. Plugins supply the content. A plugin is a folder with a `manifest.json` plus any script or program that prints JSON, written in any language.

Pith ships with three built-in plugins: Media, Clipboard and AI Usage. They use the same plugin system as everyone else's, so contributors can copy them as templates.

> Pith is early. Only the notch window works so far. See [docs/architecture.md](docs/architecture.md) for the plan.

## Building from source

So far the app is the notch window with placeholder content.

You need macOS 15 or newer, Xcode, and [XcodeGen](https://github.com/yonaskolb/XcodeGen). Install XcodeGen with `brew install xcodegen`.

```sh
make project   # generate the Xcode project
make run       # build and open Pith
make test      # run the tests
```

## License

MIT
