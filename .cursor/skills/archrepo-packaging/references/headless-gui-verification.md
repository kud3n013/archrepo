# Screenshot a packaged GUI app without touching the user's session

The user's Hyprland session may have the window off-screen (scrolling layout) or be in use; don't focus/move their windows. Use a throwaway headless KWin, which also draws real server-side decorations (good for title-bar checks).

1. Session script that records its bus and idles:
   `echo "$DBUS_SESSION_BUS_ADDRESS" > $TMPDIR/kwin-bus.txt; sleep 600`
2. Start it with terminal(background=true):
   `KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 WAYLAND_DISPLAY= dbus-run-session -- kwin_wayland --virtual --socket wayland-test --width 1400 --height 900 --exit-with-session $TMPDIR/sess.sh`
3. Launch the app from `pkg/<pkg>/opt/...` (no install needed): `env WAYLAND_DISPLAY=wayland-test DBUS_SESSION_BUS_ADDRESS=$(cat kwin-bus.txt) setsid -f <bin> --ozone-platform=wayland --user-data-dir=$TMPDIR/ud --remote-debugging-port=9333`, wait ~14 s.
4. Capture: `busctl --user call org.kde.KWin /org/kde/KWin/ScreenShot2 org.kde.KWin.ScreenShot2 CaptureWorkspace 'a{sv}h' 0 3 3>o.raw` (prints width/height/stride; format 16 = RGBX8888), convert with PIL `Image.frombuffer('RGBX',(w,h),data,'raw','RGBX',stride,1)` using /usr/bin/python3. grim needs wlr-screencopy (not on KWin); busctl writing the fd to a file is the working capture path.
5. Inspect page state over CDP with a node script (`fetch http://127.0.0.1:9333/json`, global WebSocket, `Runtime.evaluate` with `awaitPromise`).
6. Between runs `pkill -9 -x <binary>` and remove `<ud>/Singleton*`: close-to-tray apps ignore SIGTERM, and a surviving instance makes the next launch hand off to it (you'd screenshot the old mode). Never `pkill -f <path>` — it matches your own shell command.
7. In `env` wrappers pass only VAR=value args; a stray label argument becomes the command.
8. Kill the background KWin process and delete $TMPDIR artifacts when done. The virtual session auto-locks after idle; take screenshots promptly.
