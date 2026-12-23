# Screenshot a packaged GUI app without touching the user's session

The user's Hyprland session may have the window off-screen (scrolling layout) or be in use; don't focus/move their windows. Use a throwaway headless KWin, which also draws real server-side decorations (good for title-bar checks).

1. Session script that records its bus and idles:
   `echo "$DBUS_SESSION_BUS_ADDRESS" > $TMPDIR/kwin-bus.txt; sleep 600`
2. Start KWin with `--no-lockscreen` (the virtual session otherwise auto-locks after idle):
   `KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 WAYLAND_DISPLAY= dbus-run-session -- kwin_wayland --virtual --no-lockscreen --socket wayland-test --width 1400 --height 900 --exit-with-session $TMPDIR/sess.sh`
3. Give each app its own `HOME` and `--user-data-dir`. Launch from `pkg/<pkg>/opt/...` (no install needed): `env HOME=$TMPDIR/home WAYLAND_DISPLAY=wayland-test DBUS_SESSION_BUS_ADDRESS=$(cat kwin-bus.txt) setsid -f <bin> --ozone-platform=wayland --user-data-dir=$TMPDIR/ud`, wait ~14 s. In a container, add `--no-sandbox` for tests only; never ship that flag.
4. Capture: `busctl --user call org.kde.KWin /org/kde/KWin/ScreenShot2 org.kde.KWin.ScreenShot2 CaptureWorkspace 'a{sv}h' 0 3 3>o.raw` (prints width/height/stride; format 16 = RGBX8888), convert with PIL `Image.frombuffer('RGBX',(w,h),data,'raw','RGBX',stride,1)` using /usr/bin/python3. grim needs wlr-screencopy (not on KWin); busctl writing the fd to a file is the working capture path.
5. Inspect page state:
   - Antigravity accepts `--remote-debugging-port=9333`. Use a node script (`fetch http://127.0.0.1:9333/json`, global WebSocket, `Runtime.evaluate` with `awaitPromise`). `window.electronNative.customWindowControls` must be undefined.
   - Cursor refuses `--remote-debugging-port`. To inspect its page, append test code to `resources/app/archrepo-bootstrap.js` in a scratch copy of the built package and call `webContents.executeJavaScript`. Its page blocks `insertAdjacentHTML`; use `createElement`.
6. Cursor has two interfaces. Test both: `--classic <folder>` for the editor and `--glass` for the Agents window. The editor's sign-in overlay is `.onboarding-v2-overlay`; remove it to see the title bar.
7. Test a pop-out window too: `window.open('about:blank', undefined, 'popup=yes,width=600,height=300')`. Electron creates those itself, by a separate path in the bootstrap.
8. Start each app once with its opt-out variable (`CURSOR_CSD=1`, `CLAUDE_DESKTOP_CSD=1`, `ANTIGRAVITY_CSD=1`). If that looks the same as the patched run, the test proves nothing.
9. Between runs `pkill -9 -x <binary>` and remove `<ud>/Singleton*`: close-to-tray apps ignore SIGTERM, and a surviving instance makes the next launch hand off to it (you'd screenshot the old mode). Never `pkill -f <path>` — it matches your own shell command.
10. In `env` wrappers pass only VAR=value args; a stray label argument becomes the command.
11. Kill the background KWin process and delete $TMPDIR artifacts when done. Take screenshots promptly.

Pass: the window manager draws the title bar, and the page has no minimize, maximize or close buttons and no empty gap where they were. Without an account, only the sign-in screens and Cursor's editor are visible, so the PR must say what was not seen.

## Static checks on minified bundles

For minified files, use a small Node script that prints text around each match. `grep -o` with long context ran past a 60-second limit on Cursor's 40 MB bundles.
