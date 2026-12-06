<div align="center">

# 🎮 playscope

### One Steam launch option. Every game in gamescope, with HDR and VRR that just work.

Put `playscope %command%` in a game's launch options and it runs inside fullscreen **gamescope** at your screen's real resolution, with **adaptive sync** on and **HDR** on whenever your desktop is in HDR. No per-game flag soup, no resolution guessing, no washed-out colours.

![Linux](https://img.shields.io/badge/Linux-gaming-fcc624?logo=linux&logoColor=black)
![Steam](https://img.shields.io/badge/Steam-launch%20option-1b2838?logo=steam&logoColor=white)
![gamescope](https://img.shields.io/badge/gamescope-nested-6f42c1)
![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6-1d99f3?logo=kde&logoColor=white)
![HDR](https://img.shields.io/badge/HDR-auto-ff9800)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow)

</div>

---

## ✨ What it does

- 🌈 **HDR follows your desktop.** Turn HDR on in Plasma and every game launched through playscope comes up in HDR. Turn it off and they go back to SDR. Nothing to change per game.
- 🖥️ **Real pixels, not logical ones.** With fractional scaling (say 125%) Proton's Wayland mode sees the *scaled* size and renders blurry or at the wrong resolution. playscope reads the screen's **physical** mode and hands that to gamescope.
- ⚡ **VRR for the game only.** gamescope runs fullscreen, so KWin's adaptive sync set to *Automatic* kicks in for the game and stays off on the desktop. No *Always* mode flickering your desktop.
- 🎯 **Mouse aim that feels right.** Nested gamescope makes the mouse wildly over-sensitive in many games. playscope always grabs the cursor, which fixes it.
- 📐 **Pixel-perfect on super-ultrawides.** Set `GAME_RES=3840x2160` and a 7680×2160 screen shows the game as crisp, centred 4K with black bars, not stretched and not blurry.
- 🧯 **An escape hatch.** A game that misbehaves in gamescope? `playscope --plain %command%` runs it the classic way.
- 🧩 **Plays nice with what you have.** Uses `gamemoderun` and CachyOS's `game-performance` if they're installed, and skips them if they aren't. NTSYNC is on for Proton.

> **Before:** `LD_PRELOAD="" PROTON_USE_NTSYNC=1 gamemoderun gamescope -f -W 7680 -H 2160 -w 3840 -h 2160 -S fit --force-grab-cursor --hdr-enabled -- env PROTON_ENABLE_HDR=1 DXVK_HDR=1 %command%`
>
> **After:** `playscope %command%`

---

## 🧠 How it works

```mermaid
flowchart LR
    S["Steam<br/>playscope %command%"] --> K{"kscreen-doctor<br/>HDR on?"}
    K -->|yes| H["gamescope --hdr-enabled<br/>+ PROTON_ENABLE_HDR=1"]
    K -->|no| N["gamescope (SDR)"]
    H --> G["🎮 fullscreen at the<br/>screen's physical resolution"]
    N --> G
    style G fill:#1d99f3,stroke:#0b76c4,color:#fff
```

A gamescope window nested inside KWin can only show HDR when KWin itself drives the screen in HDR, so following the desktop is exactly the right switch. playscope reads the primary screen's current mode and HDR state from `kscreen-doctor`, builds the gamescope command and gets out of the way with `exec`.

---

## 📦 Installation

```bash
git clone https://github.com/geodro/playscope.git
cd playscope
./install.sh
```

This copies `playscope` into `~/.local/bin`, which Steam already has on its PATH. Then, for each game:

**Steam → right-click the game → Properties → Launch Options:**

```
playscope %command%
```

Uninstall with `./uninstall.sh`.

**Needs:** `gamescope`. **Recommended:** KDE Plasma 6 on Wayland for HDR and resolution auto-detection; `gamemode`.

---

## ⚙️ Configuration

All optional. Create `~/.config/playscope.conf`:

```sh
# Render the game at 4K, centred on a wider screen (default: the screen's own resolution)
GAME_RES=3840x2160

# Only needed outside KDE, where the screen size can't be detected
SCREEN_RES=2560x1440
```

| Launch option | What it does |
|---|---|
| `playscope %command%` | gamescope, fullscreen, HDR if the desktop has it |
| `playscope --hdr %command%` | force HDR on (for desktops where it can't be detected) |
| `playscope --plain %command%` | no gamescope at all, for games that don't like it |

---

## 🖥️ Other desktops

The gamescope part works anywhere. **HDR and resolution detection are KDE-only** (via `kscreen-doctor`). On GNOME, Hyprland and others:

- set `SCREEN_RES` in the config, otherwise gamescope picks a size itself;
- use `--hdr` on the games you want in HDR, if your compositor supports HDR for nested gamescope.

---

## 🩹 Troubleshooting

- **Colours look washed out or oversaturated in HDR.** In *System Settings → Display*, set *SDR color intensity* to 0% and run the HDR calibration. On the monitor, turn off any dynamic tone mapping, which fights with the desktop's.
- **The game isn't in HDR.** Check that HDR is enabled on the desktop (`kscreen-doctor -o | grep HDR`) and that the game's own HDR option is on.
- **The mouse escapes to another monitor / alt-tab is weird.** That's the cursor grab. It's the price of correct aim. Use `--plain` for that game if it bothers you.
- **A game won't start.** Try `--plain`. If it runs that way, the game doesn't like gamescope.

Run the tests with `tests/run.sh`. They use fake `gamescope`/`kscreen-doctor`, so no GPU is needed.

---

## 🤝 Companions

Made for the same setup as these KWin scripts:

- [**Fullscreen to New Desktop**](https://github.com/geodro/kde-fullscreen-spaces) gives every fullscreen game its own macOS-style Space, and it knows how to follow gamescope's window.
- [**Game Dim**](https://github.com/geodro/kde-game-dim) blacks out everything around a game that doesn't fill the screen.

## 📄 License

[MIT](LICENSE) © George Dumitrescu
