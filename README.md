<div align="center">

<img src="resources/logo/nicossidescreen-icon.png" alt="NicosSideScreen" width="128"/>

<h1>NicosSideScreen</h1>

<p><em>A quieter, menu-bar-only build of <a href="https://github.com/tranvuongquocdat/SideScreen">Side Screen</a>: turn an Android tablet into a second display for your Mac.</em></p>

</div>

---

## What this is

NicosSideScreen is a personal fork of **[Side Screen](https://github.com/tranvuongquocdat/SideScreen)** by **[@tranvuongquocdat](https://github.com/tranvuongquocdat)**. Side Screen does all the hard work: it creates the virtual display, captures it, encodes it as H.265 and streams it to the tablet over USB-C or Wi‑Fi, with touch input. None of that is mine.

This fork only changes how the Mac app *lives* on your Mac. Once it is set up, you never need to look at it again: it sits in the menu bar, and the Dock stays clean.

If you want the real thing, with releases, auto-updates and support, use the original: **[sidescreen.dev](https://sidescreen.dev)** · **[GitHub](https://github.com/tranvuongquocdat/SideScreen)**. If you find it useful, consider [supporting its developer](https://sidescreen.dev/donate.html).

## What's different from Side Screen

| | Side Screen | NicosSideScreen |
|---|---|---|
| **Dock icon** | Always there while the app runs | Only while the Settings window is open |
| **Menu bar** | Start/Stop, connection mode, Settings, Quit | Same |
| **Settings window** | Frosted cards, follows system appearance | System Settings–style layout, always dark |
| **Pages** | Overview, Display, Audio, Connection, General, About | Overview, Display, Connection, General |
| **Pro-only placeholders** | Shown, locked | Removed |
| **Auto-update** | Yes (Sparkle) | No, you build it yourself |
| **App icon** | Pastel | Dark slate recolour of the same drawing |
| **Bundle ID** | `com.sidescreen.app` | `com.nicoserenade.nicossidescreen`, so both can be installed side by side |

The streaming engine, the protocol and the Android app are untouched, so the **official Side Screen Android app** works with this Mac app as it is.

## Requirements

- A Mac with macOS 13 or later
- **Xcode** (from the App Store). The Command Line Tools alone can't build it: on recent SDKs, SwiftUI's `@State` is a macro whose compiler plugin only ships with Xcode.
- `adb` for USB mode: `brew install --cask android-platform-tools`
- On the tablet: the official [Side Screen Android app](https://play.google.com/store/apps/details?id=com.sidescreen.app), plus USB debugging for USB mode

## Build and install

```bash
git clone https://github.com/NicoSerenade/NicosSideScreen.git
cd NicosSideScreen

# once: make sure the build uses Xcode
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer

# once: a local code-signing certificate (see below)
bash scripts/setup_signing.sh

# every time you want to build
bash scripts/build_local.sh
```

`build_local.sh` builds the Mac app, signs it, installs it to `/Applications/NicosSideScreen.app` and opens it. Build products go to `~/Library/Caches/NicosSideScreen`, not into the repository.

### Why a local certificate?

macOS ties permissions such as Screen Recording to an app's code signature. An ad-hoc signature changes with every build, so macOS would treat each rebuild as a new app and ask for every permission again. `setup_signing.sh` creates a self-signed certificate in your login keychain, trusted on your Mac only for signing code, so every build is signed by the same identity and keeps its permissions.

## How the Dock behaviour works

Side Screen sets `NSApp.setActivationPolicy(.regular)` at launch, which puts it in the Dock no matter what `Info.plist` says. This fork starts the app as `.accessory` (menu bar only), and a small observer, [`DockIconPolicy.swift`](MacHost/Sources/DockIconPolicy.swift), switches it to `.regular` only while a normal window is open or minimized, then back when the last one closes. That way the settings window still comes to the front, keeps its Edit menu (⌘C / ⌘V) and can be minimized.

## Changed files

- `MacHost/Sources/main.swift`: start as a menu-bar app; no About / Check for Updates
- `MacHost/Sources/DockIconPolicy.swift`: new, the Dock icon logic above
- `MacHost/Sources/SettingsWindow.swift`: native-style layout; Audio, About and Pro placeholders removed
- `MacHost/Sources/AppDelegate.swift`: naming
- `MacHost/Resources/AppIcon.*`: dark icon
- `scripts/setup_signing.sh`, `scripts/build_local.sh`: new, local build and signing

The original README is kept as [`README.upstream.md`](README.upstream.md).

## License and credit

MIT, same as Side Screen. The original copyright notice is kept in [`LICENSE`](LICENSE). All credit for Side Screen itself goes to [@tranvuongquocdat](https://github.com/tranvuongquocdat) and its contributors. This fork is not affiliated with or endorsed by the Side Screen project.
