# clipsnap

**Automatically save every image you copy into a folder on macOS.**

Copy an image — a screenshot, a picture from a web page, an image from a chat app — and clipsnap instantly writes it to a folder as a PNG. No hotkey, no dialog, no clicking. Just copy, and the file is there.

It's a tiny background agent (~70 lines of JavaScript for Automation) with no dependencies — it uses only what ships with macOS.

## Why

macOS keeps copied images on the clipboard, but there's no built-in way to turn "I copied an image" into "there's a file on disk." Finder won't even let you paste raw image data as a file. Clipboard managers can re-paste images into apps, but not drop them into a folder. clipsnap fills that gap.

## Install

```sh
git clone https://github.com/maloqab/clipsnap.git
cd clipsnap
./install.sh
```

That's it. Copy an image and look in `~/Desktop/Clips`.

To save somewhere else, pass a folder:

```sh
./install.sh ~/Pictures/Clipboard
```

> On first run, macOS may ask to allow access to the destination folder (Desktop/Documents/etc. are privacy-protected). Click **OK**.

## Uninstall

```sh
./uninstall.sh
```

Your saved images are left untouched.

## How it works

- A [LaunchAgent](https://developer.apple.com/library/archive/documentation/MacOSX/Conceptual/BPSystemStartup/Chapters/CreatingLaunchdJobs.html) runs the watcher at login and restarts it if it ever exits.
- The watcher polls `NSPasteboard.generalPasteboard.changeCount` once per second — an integer macOS bumps on every copy — so it knows when something new was copied without constantly re-reading the clipboard.
- When the clipboard changes, it checks for image data (`public.png` / `public.tiff`), normalizes it to PNG via `NSBitmapImageRep`, and writes `clip-<timestamp>.png` to the destination. Text and file copies are ignored.

## Configuration

| Setting | How |
| --- | --- |
| Destination folder | `./install.sh <folder>` (or edit `CLIP_SAVE_DIR` in `~/Library/LaunchAgents/com.clipsnap.watcher.plist` and reload) |
| Logs | `~/Library/Logs/clipsnap.log` |

## Requirements

macOS 10.14+ (uses JavaScript for Automation, included with macOS).

## License

MIT — see [LICENSE](LICENSE).
