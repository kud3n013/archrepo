# Screenshot a packaged GUI app without a user session

Use a throwaway headless KWin, which draws real server-side decorations (good for title-bar checks). A cloud VM has no user session and may have no GPU. Do not attach to a live desktop.

On the maintainer's machine only: the Hyprland session may have the window off-screen or be in use; don't focus or move those windows.

1. Session script that records its bus and idles:
   `echo "$DBUS_SESSION_BUS_ADDRESS" > $TMPDIR/kwin-bus.txt; sleep 600`
2. Start KWin with `--no-lockscreen` (the virtual session otherwise auto-locks after idle). Force software rendering on a cloud VM or when there is no GPU:
   `LIBGL_ALWAYS_SOFTWARE=1 KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 WAYLAND_DISPLAY= dbus-run-session -- kwin_wayland --virtual --no-lockscreen --socket wayland-test --width 1400 --height 900 --exit-with-session $TMPDIR/sess.sh`
3. Give each app its own `HOME` and `--user-data-dir`. Launch from `pkg/<pkg>/opt/...` (no install needed): `env HOME=$TMPDIR/home WAYLAND_DISPLAY=wayland-test DBUS_SESSION_BUS_ADDRESS=$(cat kwin-bus.txt) LIBGL_ALWAYS_SOFTWARE=1 setsid -f <bin> --ozone-platform=wayland --user-data-dir=$TMPDIR/ud`, wait ~14 s. If Electron still fails to draw, add `--disable-gpu` for the test only. In a container, add `--no-sandbox` for tests only; never ship `--no-sandbox` or `--disable-gpu`.
4. Capture: `busctl --user call org.kde.KWin /org/kde/KWin/ScreenShot2 org.kde.KWin.ScreenShot2 CaptureWorkspace 'a{sv}h' 0 3 3>o.raw` (prints width/height/stride; format 16 = RGBX8888), convert with PIL `Image.frombuffer('RGBX',(w,h),data,'raw','RGBX',stride,1)` using /usr/bin/python3. grim needs wlr-screencopy (not on KWin); busctl writing the fd to a file is the working capture path.
5. Inspect page state:
   - Antigravity accepts `--remote-debugging-port=9333`. Use a node script (`fetch http://127.0.0.1:9333/json`, global WebSocket, `Runtime.evaluate` with `awaitPromise`). `window.electronNative.customWindowControls` must be undefined.
   - Cursor refuses `--remote-debugging-port`. To inspect its page, append test code to `resources/app/archrepo-bootstrap.js` in a scratch copy of the built package and call `webContents.executeJavaScript`. Its page blocks `insertAdjacentHTML`; use `createElement`.
   - Claude Desktop: same KWin screenshot path. Confirm the WM title bar and that `.dframe-chrome-bar` is not leaving a 120px caption gap.
6. Cursor has three interfaces. Test all of them: `--classic <folder>` for the editor, `--glass` for the Agents window, and the newer "Molten" Agents window (`resources/app/molten`, CommonJS, its main window is a `BaseWindow`). Molten opens only for signed-in accounts that have it, so a plain signed-out `--glass` run never shows it. Force it in a scratch copy of the built package: in `out/main.js`, find the async function that returns `` `no ${..} read for the signed-in account yet` `` and make it start with `return{kind:"molten",state:{requestedMode:"molten",decidedBy:"gate",setting:null},reason:"test"};`, then run `--glass`. `main.log` must say `Agents Window opens Molten`. The editor's sign-in overlay is `.onboarding-v2-overlay`; remove it to see the title bar.
7. Test a pop-out window too: `window.open('about:blank', undefined, 'popup=yes,width=600,height=300')`. Electron creates those itself, by a separate path in the bootstrap.
8. Start each app once with its opt-out variable (`CURSOR_CSD=1`, `CLAUDE_DESKTOP_CSD=1`, `ANTIGRAVITY_CSD=1`). If that looks the same as the patched run, the test proves nothing.
9. Between runs `pkill -9 -x <binary>` and remove `<ud>/Singleton*`: close-to-tray apps ignore SIGTERM, and a surviving instance makes the next launch hand off to it (you'd screenshot the old mode). Never `pkill -f <path>` — it matches your own shell command.
10. In `env` wrappers pass only VAR=value args; a stray label argument becomes the command.
11. Kill the background KWin process and delete $TMPDIR artifacts when done. Take screenshots promptly. Do not commit screenshots.

Pass: the window manager draws the title bar, and the page has no minimize, maximize or close buttons and no empty gap where they were. Without an account, only the sign-in screens and Cursor's editor are visible, so the PR must say what was not seen.

If `kwin_wayland` cannot run, do not claim a visual result. Title the PR with `[not runtime-tested]` and say why (no KWin, no software GL, compositor failed to start).

## Static checks on minified bundles

For minified files, use a small Node script that prints text around each match. `grep -o` with long context ran past a 60-second limit on Cursor's 40 MB bundles.
