# MetaTFT for macOS: releases

Download page for **MetaTFT for macOS**, an unofficial native-feeling macOS client for the [MetaTFT](https://www.metatft.com) Teamfight Tactics meta tools: comps, units, items, traits, augments, trends, and an always-on-top Mini mode for use while playing.

This repository only hosts the release builds and release notes. The source code is not public.

## Install
**Terminal** (installs or updates, no security prompt):
```
curl -fsSL https://raw.githubusercontent.com/anbui0211/metatft-macos-releases/master/install.sh | bash
```

**Manual:**
1. Open the [latest release](https://github.com/anbui0211/metatft-macos-releases/releases/latest) and download `MetaTFT-vX.Y.Z-macos-arm64.dmg`.
2. Open the DMG and drag `MetaTFT.app` into **Applications**.
3. First launch: the app is not notarized, so allow it once in **System Settings → Privacy & Security → Open Anyway**.

Requirements: Apple silicon Mac (M1 or later), macOS 12 or later.

## Updates
From v1.2.0 on, the app checks this repository for new versions. It shows a notice when one is available, and **About** lists what's new. **Update now** downloads the new version, verifies it, and restarts the app. Versions before 1.2.0 must be updated once with the Terminal command or the manual steps above.

---
Personal project. Not affiliated with or endorsed by MetaTFT or Riot Games.
