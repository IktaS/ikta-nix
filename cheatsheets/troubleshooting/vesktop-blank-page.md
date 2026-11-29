# Vesktop blank page (Discord window stays empty)

## Symptom
Vesktop opens, the window appears (title `Discord`, class `vesktop`) but the
whole client is blank/black. The app is not frozen: it logs normally and may
even connect to the Discord gateway, but nothing is painted.

## Root cause (seen 2026-11-29)
A **stale extracted Vencord bundle** was being loaded from the user config:

- `~/.config/vesktop/sessionData/vencordFiles/` contained files dated
  **Oct 20** (old Vencord), while the bundled Vesktop was `1.6.5`.
- That old Vencord patcher is incompatible with Discord's current web build
  (`web.<hash>.js`). It throws:

  ```
  Uncaught TypeError: i.A is not a constructor
      at <module> (https://discord.com/assets/web.<hash>.js)
      at JS (file:///VencordDesktopRenderer)
  ```

  The exception happens while Discord's webpack modules are initialised,
  **before** React mounts, so `#app-mount` stays empty and the window is blank.

This is **not** a GPU/NVIDIA problem and **not** caused by the flake. The same
blank page occurred with `--disable-gpu`, `--ozone-platform=x11`, and on both
`canary` and `stable` Discord branches — because the failure is in Vencord, not
in rendering.

## Fast fix
Delete the stale bundle so Vesktop re-extracts its own (current) Vencord on the
next launch:

```bash
# Quit Vesktop first (it holds a SingleInstance lock)
pkill -x electron
rm -rf ~/.config/vesktop/sessionData/vencordFiles
rm -f  ~/.config/vesktop/Singleton*      # optional, clears stale lock/socket
```

Then relaunch Vesktop. The `vencordFiles/` directory is repopulated with fresh
files (new timestamps) and the client renders. No rebuild required.

Optional backup before deleting:

```bash
cp -a ~/.config/vesktop/sessionData/vencordFiles /tmp/vencordFiles.stale.bak
```

## How to diagnose (reusable)
The window being blank does not mean the page is empty. Inspect the actual DOM
with Chrome DevTools Protocol:

```bash
# Launch with remote debugging (quit any running instance first)
vesktop --remote-debugging-port=9222
```

```bash
# Confirm the loaded page
curl -s http://127.0.0.1:9222/json
```

```js
// node cdp.mjs  (Node 22+ has a global WebSocket)
const page = (await (await fetch('http://127.0.0.1:9222/json')).json())
  .find(x => x.type === 'page');
const ws = new WebSocket(page.webSocketDebuggerUrl);
await new Promise(r => ws.addEventListener('open', r));
const send = (id, method, params = {}) =>
  ws.send(JSON.stringify({ id, method, params }));
ws.addEventListener('message', e => {
  const m = JSON.parse(e.data);
  if (m.id === 1)
    console.log('app-mount:', m.result.result.value);
});
send(1, 'Runtime.evaluate', {
  returnByValue: true,
  expression: `JSON.stringify({
    url: location.href,
    ready: document.readyState,
    mountChildren: (document.querySelector('#app-mount')||{}).childElementCount,
    bodyText: document.body.innerText.slice(0,120)
  })`,
});
```

Interpretation:

- `mountChildren: 0` + empty `bodyText` → Discord never mounted (this bug).
- Then enable `Runtime`/`Log` and reload to capture the exception stack.
- To prove it is user config, relaunch with a clean profile:
  `XDG_CONFIG_HOME=/tmp/vclean vesktop`. If the clean profile renders, the
  problem is in `~/.config/vesktop` (usually `vencordFiles`).

Useful context commands:

```bash
grim -g "<x>,<y> <w>x<h>" shot.png          # screenshot a window region
hyprctl clients -j | jq -r '.[] | [.class,.title] | @tsv'
```

## Things that do NOT fix it
- `--disable-gpu` (Vencord still fails before render)
- `--ozone-platform=x11` / forcing XWayland
- Changing `discordBranch` (`canary` ⇄ `stable`)
- Touching `profiles/nvidia` or driver options

## Notes
- App settings live in `~/.config/vesktop/settings.json` (includes
  `discordBranch`, `hardwareAcceleration`).
- Vencord plugin settings live in `~/.config/vesktop/settings/settings.json`.
- If the blank page returns after a Discord update, repeat the Fast fix first.
- If it still fails after refreshing `vencordFiles`, the bundled Vencord itself
  is too old — update `vesktop` (flake/nixpkgs) and rebuild.
