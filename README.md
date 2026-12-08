<div align="center">

<img src="resources/logo/nicossidescreen-icon.png" alt="NicosSideScreen icon" width="128"/>

<h1>NicosSideScreen</h1>

<p><strong>Turn an Android tablet into a second display for your Mac, from a quiet menu bar app.</strong></p>

<p>A redesigned Mac app for <a href="https://github.com/tranvuongquocdat/SideScreen">Side Screen</a>. It works with the official Side Screen Android app, over USB-C or Wi‑Fi.</p>

<p>
  <img src="https://img.shields.io/badge/macOS-13%2B-1f2937?style=flat-square&logo=apple&logoColor=white" alt="macOS 13+"/>
  <img src="https://img.shields.io/badge/Swift-SwiftUI%20%2B%20AppKit-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift"/>
  <img src="https://img.shields.io/badge/license-MIT-3b82f6?style=flat-square" alt="MIT License"/>
</p>

<img src="resources/screenshots/nicossidescreen/overview.png" alt="NicosSideScreen settings window, Overview page" width="720"/>

</div>

---

## About

NicosSideScreen is a fork of **[Side Screen](https://github.com/tranvuongquocdat/SideScreen)** by **[@tranvuongquocdat](https://github.com/tranvuongquocdat)**. Side Screen does the heavy lifting: it creates a virtual display on the Mac, captures it, encodes it and streams it to the tablet with low latency, with touch input coming back.

This fork keeps that engine as it is and rebuilds how the Mac app looks and behaves:

- **Lives in the menu bar.** No Dock icon while it runs; the icon appears only while the Settings window is open.
- **A System Settings–style window**, always dark, with grouped sections and native macOS controls.
- **A new About page** with a step-by-step setup guide.
- **A new app icon**, and a matching menu bar icon.
- **Windows come back when you stop.** Stopping the stream moves every window on the tablet back to the Mac before its display goes away, so nothing gets stranded on a screen you can't see.
- **Its own identity** (`com.nicoserenade.nicossidescreen`), signed with a local certificate so macOS keeps its permissions between builds.

The streaming protocol is unchanged, so the **official Side Screen Android app** connects to it as it is.

## Screenshots

<table>
  <tr>
    <td><img src="resources/screenshots/nicossidescreen/display.png" alt="Display page: resolution, orientation, refresh rate and streaming settings"/></td>
    <td><img src="resources/screenshots/nicossidescreen/about.png" alt="About page with the setup guide"/></td>
  </tr>
  <tr>
    <td align="center"><sub><b>Display</b>: resolution, orientation, refresh rate, streaming</sub></td>
    <td align="center"><sub><b>About</b>: the built-in setup guide</sub></td>
  </tr>
</table>

## How to use

1. **Install Side Screen on your tablet.** Get the official app from [Google Play](https://play.google.com/store/apps/details?id=com.sidescreen.app).
2. **Build and install NicosSideScreen on your Mac** (see [below](#build-and-install)). It opens in the menu bar.
3. **Allow Screen Recording.** The first time you start streaming, macOS asks for it (and for Local Network, in Wi‑Fi mode). Allow it, then choose **Quit & Reopen** when macOS offers it.
4. **Connect:**
   - **USB:** turn on USB debugging on the tablet, install `adb` on the Mac and plug the tablet in. In the menu bar icon choose **Connection Mode › USB**, click **Start Streaming**, then tap **Connect** on the tablet.
   - **Wi‑Fi:** put both on the same network (5 GHz works best). Choose **Connection Mode › Wireless** and click **Start Streaming**. On the tablet, open the **Wireless** tab, tap **Scan QR Code** and scan the QR on the Connection page. It reconnects on its own after that.
5. **Use it.** The tablet shows up as another display: drag windows onto it, and set its position with **Arrange Displays…** on the Display page.
6. **Before you take the tablet away, click Stop Streaming.** Its windows move back to the Mac.

> [!TIP]
> Give NicosSideScreen the **Accessibility** permission too (System Settings › Privacy & Security › Accessibility). It enables touch control from the tablet and lets Stop bring the tablet's windows back to the Mac.

> [!NOTE]
> Quit the official Side Screen Mac app before using this one: both use the same port.

## Build and install

**You need:**

- A Mac with macOS 13 or later
- **Xcode**, from the App Store. The Command Line Tools alone are not enough: on recent SDKs SwiftUI's `@State` is a macro whose compiler plugin only ships with Xcode.
- For USB mode: `adb`, via `brew install --cask android-platform-tools`

**Steps:**

```bash
git clone https://github.com/NicoSerenade/NicosSideScreen.git
cd NicosSideScreen

# Once: build with Xcode's toolchain and accept its license
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -license accept

# Once: create the local code-signing certificate
bash scripts/setup_signing.sh

# Every time you want to build
bash scripts/build_local.sh
```

`build_local.sh` builds the app, signs it, installs it to `/Applications/NicosSideScreen.app` and opens it. Build products go to `~/Library/Caches/NicosSideScreen`, never into the repository.

**To update**, pull the latest changes and build again:

```bash
git pull && bash scripts/build_local.sh
```

<details>
<summary><strong>Why a local certificate?</strong></summary>

macOS ties permissions such as Screen Recording to an app's code signature. An ad-hoc signature changes with every build, so macOS would see each rebuild as a new app and ask for every permission again. `setup_signing.sh` creates a self-signed certificate in your login keychain, trusted on your Mac only for signing code, so every build has the same identity and keeps its permissions.
</details>

## How it works

| Piece | What it does |
|---|---|
| [`DockIconPolicy.swift`](MacHost/Sources/DockIconPolicy.swift) | The app starts as a menu bar app (`.accessory`). This observer switches it to `.regular` only while a normal window is open or minimized, so Settings still comes to the front, keeps ⌘C / ⌘V and can be minimized. |
| [`WindowGatherer.swift`](MacHost/Sources/WindowGatherer.swift) | On Stop, moves each window on the tablet's display to the same relative spot on the Mac's main display, through the Accessibility API, before the virtual display is removed. |
| [`SettingsWindow.swift`](MacHost/Sources/SettingsWindow.swift) | The settings window: a few System Settings–style building blocks (`SettingsSection`, `SettingsRow`, …) and the five pages built from them. |
| [`MenuBarIcon.swift`](MacHost/Sources/MenuBarIcon.swift) | The menu bar icon, drawn as a template image so macOS tints it for light and dark menu bars. |
| [`scripts/make_icon.swift`](scripts/make_icon.swift) | Draws the app icon with Core Graphics at every size and builds `AppIcon.icns`. |
| [`scripts/build_local.sh`](scripts/build_local.sh) | Builds, bundles, signs and installs the app. |

Everything else, from the virtual display to the encoder, the server and the Android client, is Side Screen's code. Its original README is kept as [`README.upstream.md`](README.upstream.md).

## Made by Nicoserenade

<p>
  <a href="https://nicoserenade.com"><img src="https://img.shields.io/badge/Website-nicoserenade.com-34465F?style=for-the-badge&logo=googlechrome&logoColor=white" alt="Website"/></a>
  <a href="https://www.youtube.com/@nicoserenade"><img src="https://img.shields.io/badge/YouTube-@nicoserenade-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="YouTube"/></a>
  <a href="https://nicoserenade.substack.com"><img src="https://img.shields.io/badge/Substack-nicoserenade-FF6719?style=for-the-badge&logo=substack&logoColor=white" alt="Substack"/></a>
  <a href="https://github.com/NicoSerenade"><img src="https://img.shields.io/badge/GitHub-NicoSerenade-181717?style=for-the-badge&logo=github&logoColor=white" alt="GitHub"/></a>
</p>

## Credits and license

**Side Screen** is created by **[@tranvuongquocdat](https://github.com/tranvuongquocdat)** and its contributors: the virtual display, streaming engine and Android app are their work. Visit **[sidescreen.dev](https://sidescreen.dev)**, and if Side Screen is useful to you, consider [supporting its developer](https://sidescreen.dev/donate.html).

Released under the [MIT License](LICENSE). Copyright © 2025 Side Screen; NicosSideScreen modifications © 2026 Nicoserenade. This fork is not affiliated with or endorsed by the Side Screen project.
