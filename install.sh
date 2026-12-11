#!/usr/bin/env bash
# MetaTFT for macOS: install or update to the latest release.
#   curl -fsSL https://raw.githubusercontent.com/anbui0211/metatft-macos-releases/master/install.sh | bash
# Source of truth: scripts/install.sh in the source repo (scripts/release.sh syncs it to the
# public releases repo). Everything runs inside main(), so a truncated download runs nothing.
set -euo pipefail

REPO="anbui0211/metatft-macos-releases"
APP="MetaTFT.app"

say() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# Version of an .app bundle, from its Info.plist.
app_version() { /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$1/Contents/Info.plist" 2>/dev/null || true; }

main() {
  [[ "$(uname -s)" == "Darwin" ]] || die "this installer is for macOS"
  [[ "$(uname -m)" == "arm64" ]] || die "MetaTFT is built for Apple silicon (M1 or later) only"

  # Where to install: keep an existing copy where it is, else /Applications (or ~/Applications
  # when that is not writable). METATFT_INSTALL_DIR overrides, mainly for testing.
  local dir="${METATFT_INSTALL_DIR:-}"
  if [[ -z "$dir" ]]; then
    if [[ -d "/Applications/$APP" ]]; then dir=/Applications
    elif [[ -d "$HOME/Applications/$APP" ]]; then dir="$HOME/Applications"
    elif [[ -w /Applications ]]; then dir=/Applications
    else dir="$HOME/Applications"; fi
  fi
  mkdir -p "$dir"
  local target="$dir/$APP"

  say "Looking for the latest release"
  local json url tag version
  json="$(curl -fsSL -H 'User-Agent: MetaTFT-installer' "https://api.github.com/repos/$REPO/releases/latest")" \
    || die "could not reach GitHub (check your connection)"
  url="$(printf '%s' "$json" | grep -o '"browser_download_url": *"[^"]*\.dmg"' | head -1 | sed -E 's/.*"(https[^"]*)"/\1/')"
  tag="$(printf '%s' "$json" | grep -o '"tag_name": *"[^"]*"' | head -1 | sed -E 's/.*"([^"]*)"$/\1/')"
  [[ -n "$url" && -n "$tag" ]] || die "no downloadable release found"
  version="${tag#v}"

  local current=""
  [[ -d "$target" ]] && current="$(app_version "$target")"
  if [[ "$current" == "$version" ]]; then
    say "MetaTFT $version is already installed in $dir"
    return 0
  fi

  local work mnt
  work="$(mktemp -d)"
  mnt="$work/mnt"
  # double quotes: expand now, because the locals are gone when the trap fires after main returns
  trap "hdiutil detach -quiet -force '$mnt' >/dev/null 2>&1 || true; rm -rf '$work'" EXIT

  say "Downloading MetaTFT $version"
  curl -fL --progress-bar -o "$work/update.dmg" "$url" || die "download failed"

  say "Checking the download"
  mkdir -p "$mnt"
  hdiutil attach -nobrowse -readonly -noautoopen -quiet -mountpoint "$mnt" "$work/update.dmg" || die "could not open the disk image"
  [[ -d "$mnt/$APP" ]] || die "the disk image does not contain $APP"
  ditto "$mnt/$APP" "$work/$APP"
  hdiutil detach -quiet "$mnt" || true
  codesign --verify --deep --strict "$work/$APP" || die "the app's signature is invalid"
  [[ "$(app_version "$work/$APP")" == "$version" ]] || die "the app's version does not match release $tag"

  # Replacing an installed copy: that copy (matched by its path, never other MetaTFT apps) must be closed first.
  local exe="$target/Contents/MacOS/MetaTFT"
  if [[ -d "$target" ]] && pgrep -f "$exe" >/dev/null 2>&1; then
    say "Quitting MetaTFT"
    osascript -e "tell application \"$target\" to quit" >/dev/null 2>&1 || true
    for _ in $(seq 1 50); do pgrep -f "$exe" >/dev/null 2>&1 || break; sleep 0.2; done
    pgrep -f "$exe" >/dev/null 2>&1 && die "MetaTFT is still running; quit it and run this again"
  fi

  say "Installing to $dir"
  rm -rf "$target.new" "$target.old"
  ditto "$work/$APP" "$target.new" || { rm -rf "$target.new"; die "could not write to $dir"; }
  [[ -d "$target" ]] && mv "$target" "$target.old"
  if ! mv "$target.new" "$target"; then
    [[ -d "$target.old" ]] && mv "$target.old" "$target"
    die "could not replace $APP"
  fi
  rm -rf "$target.old"
  xattr -dr com.apple.quarantine "$target" 2>/dev/null || true

  if [[ -n "$current" ]]; then say "Updated $current -> $version"; else say "Installed MetaTFT $version"; fi
  [[ -n "${METATFT_INSTALL_DIR:-}" ]] || open "$target"
}

main "$@"
