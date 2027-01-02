# Vena

Vena is a native macOS window switcher written in [Blood](https://blood-lang.org/). Hold Command and tap Tab to view recent windows. Keep Command down and type part of an app name or window title to filter the list. Release Command to switch to the selected window. Press and release ⌘Tab quickly to switch back to the previous window without showing the list.

<img src="docs/recent.png" width="718" alt="Window titles and app names in separate columns with numbered shortcuts">

The switcher, search, and sidebar use native Liquid Glass on macOS 26 and later and the system menu material on macOS 15. Reduce Transparency or Increase Contrast makes the panel opaque.

## Quick start

Build Vena from source on an Apple silicon Mac with macOS 15 or later. Install Xcode Command Line Tools with Apple Clang 17 or later and [Blood v0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30). The `Makefile` checks `~/.blood/toolchains/v0.0.30/blood` first, then `blood` on `PATH`. Set `BLOOD` to override the compiler path.

From a fresh clone, run tests, build `dist/Vena.app`, and open the app.

```sh
make test
make app
open dist/Vena.app
```

With Xcode 26 or later selected, `make app` compiles the layered Icon Composer artwork and a compatible icon for macOS 15. With only Command Line Tools, it uses the SVG fallback.

By default, `make app` signs the bundle ad hoc and verifies the build. If you have an Apple Development certificate, pass `SIGN` instead. Keep the same signing identity and app path across rebuilds so macOS keeps Accessibility permission.

```sh
make app SIGN="Apple Development"
```

- `make preview` opens a five-second preview without a keyboard hook.
- `make verify` checks `Info.plist` metadata and verifies the code signature.
- `./vena --diagnose` prints permission status, entry and window counts, and scan time without window titles.

## Permissions

After Vena starts, look for two overlapping rectangles in the menu bar.

1. Click **Allow Accessibility Access…** in the menu bar, or open **System Settings → Privacy & Security → Accessibility**.
2. Turn on Vena in the Accessibility list.

Before you grant Accessibility permission, **Show List** in the menu bar lets you click running apps. Terminal and Finder launches can hold separate Accessibility permissions. Vena does not need Screen Recording permission.

**Open at Login** is opt-in. Move `Vena.app` to a permanent folder such as `/Applications` before you turn it on.

## Switching and filtering

| Keys | Action |
|---|---|
| ⌘Tab / ⇧⌘Tab | Select the next or previous window |
| ⌘ + grave accent / ⇧⌘ + grave accent | Cycle windows of the front app |
| ⌘1 through ⌘9 | Jump to a numbered row before you type a filter |
| ↑ / ↓, ← / →, scroll, or hover | Move the selection |

Two inward arrows mark a minimized window. A crossed-out eye marks a hidden app.

When the recent list or search overlay is open, Command and the grave accent key step backward.

### Direct filtering

1. Hold Command and press Tab.
2. Keep Command down and type part of an app name or window title, such as `bl` for Blood.
3. Release Command to switch to the selected window, or press Esc to cancel.

While you hold Command, Vena adds each letter to the filter. After the first letter, Vena adds digits to the filter. Press Delete to remove a character, or press Shift-Delete to clear the filter and return to the full list. Hold Command, press the grave accent key, and type to filter windows of the front app.

### Search overlay

To search without holding Command, press ⌃Space. Type a query, then press Return or click a result to switch. Press Esc or ⌃Space to close the overlay. Press Delete to remove a character, or press ⌘Delete to clear the query.

<img src="docs/search.png" width="718" alt="Vena highlights the letters bl in two window titles">

Search ignores spaces and checks both app names and window titles. Ranking favors word initials and consecutive letters. For queries of up to three characters, Vena remembers your choice during the current session.

### Window actions

While you hold Command to cycle or filter windows, letter keys type into the filter. Hold Option as well to act on the selected window.

| Keys | Action |
|---|---|
| ⌥⌘W | Close the selected window |
| ⌥⌘M | Minimize the selected window |
| ⌥⌘H | Hide the selected app |
| ⌥⌘Q | Request a normal quit of the selected app |

When you open search with ⌃Space, you can omit Option and press ⌘W, ⌘M, ⌘H, or ⌘Q. Vena never forces a quit, so apps with unsaved work can still prompt. After a window action during a Command hold, release Command to close the overlay without switching windows.

### Sidebar and menu bar options

Hold the pointer at the right edge of a display to open an alphabetical window sidebar. Click a row to switch, or move the pointer away to close it.

<img src="docs/right.png" width="304" alt="Compact Vena right edge sidebar with windows grouped by app">

Use the menu bar to move the sidebar to the left edge or turn it off. You can also switch the modifier key from Command to Option, pause Vena, or turn on **Open at Login**.

To search with one hold, turn on **Fast Search with Fn** in the menu bar. Hold Fn, press a supported text key to start a query, and release Fn to switch. Because macOS reserves several Fn combinations, Vena ignores those keys.

## Privacy

Vena keeps window titles and recent search choices in memory until you quit. Vena saves only local preferences in `NSUserDefaults` and makes no network requests.

Vena reads only window layer, process ID, and bounds from Core Graphics for ordering hints. It never requests Screen Recording access. The `./vena --diagnose` command omits window titles. All screenshots in `docs/` use sample titles.

## Limitations

Vena tracks window changes through Accessibility notifications and refreshes affected apps the next time you open the switcher. The list stays fixed while you switch. Apps that miss notifications can take up to eight seconds to refresh on a subsequent opening.

Vena lists only windows that each app exposes through the macOS Accessibility API. Slow or inaccessible apps appear as app-only entries without individual windows.

A window on another Space might not appear, or it might stay on its current Space. Behavior depends on the app and macOS [Mission Control settings](https://support.apple.com/guide/mac-help/work-in-multiple-spaces-mh14112/mac).

The overlay opens only on the display under the pointer. Vena does not include per-Space grouping, simultaneous overlays on all displays, or trackpad corner gestures.

After an ad hoc rebuild with `make app`, macOS can require you to grant Accessibility permission again.

## License

[MIT License](LICENSE)
