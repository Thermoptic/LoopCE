# LoopCE

Port of Loop 1.2.0 (MrKai77/Loop, GPL v3) to macOS 10.15 Catalina.

- All code must compile with **Swift 5.3** (Xcode 12.4) and run on **macOS 10.15**. No async/await, no `if let x {`
  shorthand, no if/switch expressions, no implicit Double/CGFloat conversion, explicit `self.` in escaping closures.
- No dependencies. `Defaults` is a small local stand-in (`Utilities/Defaults.swift`).
- Newer APIs only behind `#available`, with a 10.15 fallback.
- Build: `bash scripts/build.sh`. Lint: `bash scripts/check-swift53.sh`.
- `LoopCE --snapshot <folder>` runs the self-check and draws the settings pages.
