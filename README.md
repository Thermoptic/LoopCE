<p align="center">
  <img src="Resources/logo.png" width="360" alt="LoopCE logo: an orange ring">
</p>

# LoopCE (Loop Catalina Edition)

So you want [Rectangle](https://github.com/rxhanson/Rectangle), but with more features? Good news: there is [Loop](https://github.com/MrKai77/Loop), with a radial menu and everything.

But wait. You're on **Catalina**? Ouch. Loop wants macOS 13 or later.

Don't worry, I fixed it. Here you go: **LoopCE**, an unofficial port of Loop to macOS 10.15, with a few extra toys that wandered in along the way.

> **Status: early version.** Developed on macOS 11, and built and tried on Catalina.

**[⬇ Download LoopCE 0.11.4](https://github.com/Thermoptic/LoopCE/raw/main/downloads/LoopCE-0.11.4.zip)** (Intel Macs, macOS 10.15 or later)

## New in LoopCE

Things that Loop 1.2.0, which this is based on, doesn't have:

**Placements** (Settings → Placements)
- Save exact positions and sizes, in pixels or percent, and give them their own keys or a direction in the radial menu.
- **Copy From Window…** takes the numbers from a window that is already where you want it.
- Choose what each direction of the radial menu does.

**Reserved area** (Settings → Placements)
- Keep a strip free at the top, bottom, left or right, like a menu bar of your own.
- Windows that get there some other way (the green button, dragging) are moved out just afterwards.

**Themes** (Settings → Themes)
- **Standard** (a glossy ring in your macOS accent color), **Dusk**, **Porcelain**, **Ember**, **Mint**, **Sunset**, **Tangerine**, **Frost**, **Wheel**, **Orb** and **Prism**.
- Each theme animates in its own way, depending on what you are aiming at. Completely unnecessary. Highly recommended.

**Radial menu**
- The whole hole in the middle now chooses the center, and a dot shows that you have it.
- Adjustable size of that dot.
- The ring shows the direction also for actions that don't move the window anywhere, such as Minimize.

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

## A tour of the settings

The windows below are from LoopCE 0.9.0. The Standard theme has been redesigned since then.

### Keybinds

<p align="center">
  <img src="Resources/screenshots/keybinds.png" width="720" alt="The Keybinds page, with the trigger key options and the list of keybinds">
</p>

This is where you decide how Loop is opened and what the keys do.

- **Trigger key:** the key you hold to open Loop. You can also trigger on a double-click of it, or by dragging with the middle mouse button, and add a short delay.
- **Keybinds:** one row per action, with its keys on the left and what it does in the menu. **Add** makes a new one and **Restore Defaults…** starts over.
- **Cycles:** rows set to Cycle step through several sizes each time you press the key again. **Edit** changes the steps.

### Placements

<p align="center">
  <img src="Resources/screenshots/placements.png" width="720" alt="The Placements page, showing Reserved area and Radial menu directions">
</p>

For those who want a window in exactly the same spot, down to the pixel.

- **My placements** (above the part shown here): your own positions and sizes, with keys of their own.
- **Reserved area:** the number of pixels along each edge that windows must stay out of. In the picture, 30 pixels are kept free at the bottom.
- **Radial menu directions:** what each of the eight directions and the center do. Here, up maximizes and the center does Almost Maximize.

### Themes

<p align="center">
  <img src="Resources/screenshots/themes.png" width="720" alt="The Themes page with radial menu themes, Sunset selected">
</p>

Eleven looks for the radial menu (the picture shows the first eight). **Standard** follows the accent color of macOS. Click one to use it; the chosen one gets a frame around it. It moves on its own, and the others come to life when you point at them.

The other pages are **Behavior**, **Appearance**, **Advanced** and **About**.

## Install

1. Download **[LoopCE-0.11.4.zip](https://github.com/Thermoptic/LoopCE/raw/main/downloads/LoopCE-0.11.4.zip)** and unzip it. It is built for Intel Macs.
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
| Settings window built on Luminare (macOS 13) | New settings window, written for Catalina |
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
