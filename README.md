# clipsnap

Automatically save every image you copy on macOS into a folder as a PNG. No hotkey, no dialog, and no dependencies.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./assets/overview-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="./assets/overview-light.svg">
  <img alt="clipsnap background LaunchAgent turning copied macOS images into PNG files on disk" src="./assets/overview-light.svg" width="100%">
</picture>

Copy a screenshot, a browser image, or a picture from a chat app, and clipsnap writes `clip-<timestamp>.png` straight to disk. It is roughly 70 lines of JavaScript for Automation (JXA) using only what ships with macOS.

## Install

```sh
git clone https://github.com/maloqab/clipsnap.git
cd clipsnap
./install.sh
```

Copy any image and check `~/Desktop/Clips`. To save somewhere else, pass a directory:

```sh
./install.sh ~/Pictures/Clipboard
```

> On first run, macOS may ask for permission to access Desktop, Documents, or another protected folder. Click **OK**.

## Why

macOS holds copied images on the clipboard, but Finder will not let you paste raw image data as a file. Clipboard managers let you re-paste into apps, not drop files into a folder. clipsnap handles that one job in the background.

## How it works

- A [LaunchAgent](https://developer.apple.com/library/archive/documentation/MacOSX/Conceptual/BPSystemStartup/Chapters/CreatingLaunchdJobs.html) starts the watcher at login and restarts it if it exits.
- The watcher checks `NSPasteboard.generalPasteboard.changeCount` once per second (an integer macOS increments on every copy) without reading clipboard payloads unless something changed.
- When a copy contains image data (`public.png` or `public.tiff`), it converts it to PNG via `NSBitmapImageRep` and saves `clip-<timestamp>.png`. Text and file copies are ignored.

## Configuration

| Setting | Location |
| --- | --- |
| Destination folder | `./install.sh <folder>` or edit `CLIP_SAVE_DIR` in `~/Library/LaunchAgents/com.clipsnap.watcher.plist` and reload |
| Logs | `~/Library/Logs/clipsnap.log` |

## Uninstall

```sh
./uninstall.sh
```

Your saved PNGs are left untouched.

## Requirements

macOS 10.14+ (uses JavaScript for Automation, built into macOS).

## License

[MIT](LICENSE)
