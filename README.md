# MetaTFT for macOS: releases

Download page for **MetaTFT for macOS**, an unofficial native-feeling macOS client for the [MetaTFT](https://www.metatft.com) Teamfight Tactics meta tools: comps, units, items, traits, augments, trends, and an always-on-top Mini mode for use while playing.

This repository only hosts the release builds and release notes. The source code is not public.

## Install
1. Open the [latest release](https://github.com/anbui0211/metatft-macos-releases/releases/latest) and download `MetaTFT-vX.Y.Z-macos-arm64.dmg`.
2. Open the DMG and drag `MetaTFT.app` into **Applications**.
3. First launch: macOS warns that it can't verify the app, because it is ad-hoc signed and not notarized. Click **Done**, then open **System Settings → Privacy & Security**, scroll to **Security**, click **Open Anyway** next to "MetaTFT was blocked", and confirm. You only do this once.
   Prefer Terminal? `xattr -dr com.apple.quarantine /Applications/MetaTFT.app` does the same (works on any macOS version).

Requirements: Apple silicon Mac (M1 or later), macOS 12 or later.

## Updates
From v1.2.0 on, the app checks this repository for new versions. It shows a notice when one is available, and **About** lists what's new. **Update now** downloads the new version, verifies it, and restarts the app. Older versions must be updated by hand once, following the steps above.

---
Personal project. Not affiliated with or endorsed by MetaTFT or Riot Games.
