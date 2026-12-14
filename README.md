# ScrollTune

**Reverse your mouse wheel and keep your trackpad natural.** ScrollTune lives in the macOS menu bar. Flip vertical and horizontal scrolling independently, pause with a click, or launch at login.

[Website and demo](https://scrolltune.web.app) · [Download the Mac preview](https://github.com/hiumonday/ScrollTune-Releases/releases/tag/v0.1.0) · [Report an issue](https://github.com/hiumonday/ScrollTune/issues/new/choose) · [Contribute](CONTRIBUTING.md)

## Install

The [0.1.0 preview](https://github.com/hiumonday/ScrollTune-Releases/releases/download/v0.1.0/ScrollTune-0.1.0-arm64.dmg) is for Apple silicon Macs running macOS 14 or later. It has an ad hoc signature and Apple has not notarized it. macOS may block it from opening.

1. Open the DMG, drag ScrollTune into Applications, and eject the disk image.
2. Open ScrollTune from Applications and choose **Allow Accessibility Access…** in the menu bar.
3. Enable ScrollTune in **System Settings → Privacy & Security → Accessibility**. Leave **Reverse Vertical** on to reverse your wheel relative to the macOS setting.

## How it works

A [CoreGraphics event tap](app/Sources/ScrollTune/TapWorker.swift) listens for scroll wheel events. The [scroll engine](app/Sources/ScrollCore/ScrollEngine.swift) reverses line-based deltas on the selected axes, including their fractional values. It passes pixel scrolling, gestures and momentum through unchanged. Some smooth-scrolling mouse drivers send pixel events and will also pass through.

The app processes events locally. It does not record input, send data over the network or change your system scroll settings.

## Build from source

Use Swift 6 with Xcode or the Command Line Tools on macOS.

```sh
git clone https://github.com/hiumonday/ScrollTune.git
cd ScrollTune/app
./scripts/test.sh
./scripts/build.sh
open dist/ScrollTune.app
```

See the [app guide](app/README.md) for setup, testing and DMG packaging. The [benchmark guide](app/Benchmarks/README.md) explains how to reproduce the synthetic comparison with [UnnaturalScrollWheels](https://github.com/ther0n/UnnaturalScrollWheels), which inspired this project.

## Help improve ScrollTune

If ScrollTune works well on your Mac, a star helps other users find it. To contribute, start with the [contribution guide](CONTRIBUTING.md) or [open an issue](https://github.com/hiumonday/ScrollTune/issues). Reports from different mouse models and drivers are especially useful.

## macOS design and distribution

ScrollTune is a native Mac menu bar app. Prefer Swift, AppKit or SwiftUI, macOS controls, system typography, keyboard navigation, VoiceOver and system appearance settings. Use public Apple frameworks for permissions, login items and input handling. Keep the scroll callback lightweight and preserve trackpad gestures.

Ship a versioned Finder disk image with a draggable app and an Applications shortcut. Keep the bundle identifier and signing identity consistent across releases. For production builds, use Developer ID signing, hardened runtime, a secure timestamp, notarization and a stapled ticket. Verify Gatekeeper assessment and test an upgrade from the previous build on a clean Mac. Clearly label ad hoc builds as previews.

## License

ScrollTune is available under the [MIT License](LICENSE). The optional benchmark fetches UnnaturalScrollWheels separately from its [GPL-3.0 repository](https://github.com/ther0n/UnnaturalScrollWheels/blob/1.4.2/LICENSE). The app does not include that benchmark or upstream code.
