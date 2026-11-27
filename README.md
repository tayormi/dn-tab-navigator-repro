# dn_tab_navigator_repro

A minimal DartNative app (DartNative 1.10.0, iOS) that shows a bug:
**a push onto a tab's `Navigator` while the previous screen is still sliding
out leaves that tab blank.** Only the tab bar is drawn, and the tab stays
blank until the app is relaunched.

All the code is in [`lib/main.dart`](lib/main.dart): a `Scaffold` with a
`BottomNavigationBar` and an `IndexedStack` of two tabs, each with its own
`Navigator` (by `GlobalKey`) whose first route is a `PageRoute`.

## Steps

1. `dn pub get`, then `dn run -d <ios-simulator-id>`.
2. On the **Home** tab, tap **Open details**.
3. On Details, tap **Back, then push again in 300 ms (bug)**. This calls
   `navigator.pop()`, then pushes Details again 300 ms later, while the pop
   transition is still running.

**Expected:** Details slides back in over Home's first screen.

**Actual:** the Home tab is blank (only the tab bar), and stays blank.
Switching to Other and back doesn't bring it back. The other tab still works.

**Control:** **Back, then push again in 1000 ms (works)** does the same thing
after the pop has finished. Details comes back as expected.

| Before (Details) | After tapping "300 ms" |
|---|---|
| ![Details](screenshots/1-details.png) | ![Blank tab](screenshots/2-blank-tab.png) |

In a real app the same thing happens with ordinary quick taps: Back, then
immediately a button on the revealed screen that pushes another screen. Our
workaround is to hold any push until about 0.9 s after the last pop. On the
iOS 26 simulator, a push 0.50 s after a pop still blanked the tab, and one
0.63 s after did not.

## Licence key

DartNative apps need a licence. Set your key once with
`dn config --license-key dnk_...`, or pass it on each run:
`dn run --dart-define=DN_LICENSE_KEY=dnk_...`.
