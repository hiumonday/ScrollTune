# ScrollTune 0.1.0

ScrollTune is a macOS menu bar utility for reversing a mouse wheel while keeping trackpad gestures and momentum intact. It uses Swift 6, AppKit and CoreGraphics, with no third-party dependencies. Requires macOS 14 or later.

## Build and run

Install the Swift 6 Command Line Tools or Xcode. From the `app` directory, run

```sh
./scripts/test.sh
./scripts/build.sh
open dist/ScrollTune.app
```

The build script produces a local app for the current Mac architecture. For daily use, quit any running copy and move the app to Applications before granting access or enabling launch at login. Keep it in one location. The default signature is ad hoc. After rebuilding you may need to remove and re-add ScrollTune in Accessibility. Set the SIGN_IDENTITY environment variable to use a local signing identity.

## Use

1. Quit other scroll direction utilities to avoid reversing twice.
2. Click the exclamation mark in the menu bar and choose **Allow Accessibility Access…**. Enable ScrollTune under **System Settings → Privacy & Security → Accessibility**. If missing, use the plus button to select the app.
3. The menu bar icon changes to a mouse when connected. If permission takes more than a minute, reopen the menu to check again.
4. **Reverse Vertical** starts on. **Reverse Horizontal** starts off. Each reverses the direction relative to the macOS setting. Changes are saved immediately.
5. **Pause ScrollTune** temporarily removes the event tap. Resume from the menu or relaunch the app. Turning both directions off also removes the tap.
6. **Launch at Login** is opt-in. If macOS requests approval, use **Approve Launch at Login…** to open Login Items.

ScrollTune only requests scroll wheel events. It does not record input, change system scroll preferences or modify pointer acceleration. The tap runs on a dedicated thread and returns the original event after editing the selected axes. A session event tap avoids requiring root privileges.

## Device support

Event properties are a heuristic. The app handles line-based wheel events without a gesture or momentum phase. Continuous pixel events pass through, including those from some high-resolution wheels, Magic Mouse and vendor smooth-scroll drivers. There are no device-specific overrides in 0.1.

## Verification

The test suite uses synthetic CoreGraphics events and an AppKit menu. To check real input after granting access, compare the following with Pause enabled and disabled.

- Scroll slowly and quickly with a physical wheel. Only the selected directions should change.
- Try two-finger trackpad gestures and let momentum finish. Both should remain unchanged.
- Test independent axes in a wide spreadsheet with a horizontal wheel.
- Sleep and wake the Mac, then verify scrolling resumes. Use Retry Connection if the tap cannot be restored.
- Check that the app starts on the next login only when enabled.

## Build the drag-and-drop disk image

Run `./scripts/package-dmg.sh` from the app directory after building ScrollTune.app. The script uses Python 3 to set up dmgbuild in an isolated virtual environment inside .build, draws 1× and 2× artwork with Swift, and produces a versioned DMG in dist. The app inside retains the original signature. The disk image contains a preview build until Developer ID signing and notarization are complete. Published disk images and checksums are available on [GitHub Releases](https://github.com/hiumonday/ScrollTune-Releases/releases).

Edit `scripts/dmg/Artwork.swift` to change the mascot, colors, arrow and wording. The 680 × 440 Finder window and live icon positions are configured in `scripts/dmg/settings.py`. The generated `.build/installer/preview.png` is an approximation. Finder draws its own labels and icons.
