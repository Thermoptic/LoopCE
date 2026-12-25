<img src="Resources/menubarIconx3.png" width="32" alt="">

# LoopCE (Loop Catalina Edition)

So you want [Rectangle](https://github.com/rxhanson/Rectangle), but with more features? Good news: there is [Loop](https://github.com/MrKai77/Loop), with a radial menu and everything.

But wait. You're on **Catalina**? Ouch. Loop wants macOS 13 or later.

Don't worry, I fixed it. Here you go: **LoopCE**, an unofficial port of Loop to macOS 10.15, with a few extra toys that wandered in along the way.

> **Status: early version.** Developed and tried on macOS 11. It has not yet been tested on Catalina itself, which we admit is a bit funny for a Catalina Edition.

## New in LoopCE

Things that Loop 1.2.0, which this is based on, doesn't have:

**Placements** (Settings → Placements)
- Save exact positions and sizes, in pixels or percent, and give them their own keys or a direction in the radial menu.
- **Copy From Window…** takes the numbers from a window that is already where you want it.
- Choose what each direction of the radial menu does.

**Reserved area** (Settings → Placements)
- Keep a strip free at the top, bottom, left or right, like a menu bar of your own.
- Windows that get there some other way (the green button, dragging) are moved out just afterwards.

**Themes** (Settings → Appearance)
- Standard, **Dusk**, **Porcelain**, **Ember**, **Mint**, **Sunset**, **Tangerine** and **Frost**.
- Each theme animates in its own way, depending on what you are aiming at. Completely unnecessary. Highly recommended.

**Radial menu**
- The whole hole in the middle now chooses the center, and a dot shows that you have it.
- Adjustable size of that dot.

**Everyday things**
- **All at once** slider for all the padding values.
- Option to let Maximize fill only the space that no other window covers.
- Export and import of settings, keybinds and placements, rewritten for Catalina.

## How to use it

Hold the trigger key (**fn** by default) and either move the cursor in the direction you want, or press a key:

| Keys while holding the trigger | Result |
|---|---|
| ← → ↑ ↓ | Half of the screen. Press again for a third, then two thirds |
| Two arrows together | A quarter |
| Space | Maximize |
| Return | Center |
| Esc | Cancel |

Let go of the trigger key to move the window. All of this can be changed in Settings.

**No Apple keyboard?** Then fn usually doesn't work. Choose another trigger key under Settings → Keybinds, such as Right ⌘.

X and Y of a placement are measured from the top left corner of the free screen area: below the menu bar, beside the Dock and outside the reserved area. Pixel placements ignore the padding setting.

## Install

1. Download the zip from [Releases](../../releases) and unzip it. It is built for Intel Macs.
2. Move it to Applications. The first time, right-click it and choose **Open**, since it isn't notarized by Apple.
3. Turn on LoopCE under System Preferences → Security & Privacy → Privacy → **Accessibility**. It starts working within a second.

## Build it yourself on Catalina

You need the Command Line Tools for Xcode 12.4 (`xcode-select --install`), not all of Xcode.

```bash
git clone https://github.com/Thermoptic/LoopCE.git
cd LoopCE
bash scripts/setup-signing.sh   # once; keeps the Accessibility permission between builds
bash scripts/build.sh
ditto build/LoopCE.app /Applications/LoopCE.app
open /Applications/LoopCE.app
```

If the build fails, the lines with `error:` say why.

## What is different from Loop

Based on **Loop 1.2.0** (December 2024). Later versions rely more heavily on Swift and macOS features that Catalina lacks.

**Kept:** radial menu, preview, keybinds, cycles, custom sizes, snapping, padding, undo, several screens, excluded apps, window animations.

**Rewritten:**

| Loop | LoopCE |
|---|---|
| Settings window built on Luminare (macOS 13) | New, plainer settings window |
| `MenuBarExtra`, SwiftUI app | `NSStatusItem`, `NSApplication` |
| `SMAppService` login item | LaunchAgent |
| SF Symbols | Images built into AppKit, and key symbols as text |
| Defaults package | Small built-in replacement |
| Event taps left behind after each use | Removed after use, and restarted if macOS turns them off |

Windows are always resized in the order size, position, size, as [Rectangle](https://github.com/rxhanson/Rectangle) does. No Rectangle code is included.

**Left out:** automatic updates (they would install a version that can't run on Catalina), Stage Manager and macOS 15 tiling, wallpaper colors, alternative icons, translations, and features added after 1.2.0 such as stashing and trackpad gestures.

## License

GNU GPL v3, see [LICENSE](LICENSE). Loop is made by [Kai Azim](https://github.com/MrKai77) and [contributors](https://github.com/MrKai77/Loop/graphs/contributors). The app icon and menu bar icon are from Loop. Changes for Catalina were made in December 2026.

Please don't report problems with LoopCE to the original project.
