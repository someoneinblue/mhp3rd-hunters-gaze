# Hunter's Gaze - MHP3rd (PPSSPP)

A CWCheat mod for Monster Hunter Portable 3rd (PSP `ULJM05800` and HD Ver. `NPJB40001`) that lets you lock the camera onto a monster and switch targets with the D-Pad.

Based on Kurogami2134's Target Camera, with fixes and improvements. Made by blue with the help of Muse Spark (AI).

## What it does

- Press **L + D-Pad Up** to turn target lock on. Press **L** to snap the camera to the target.
- Press **L + D-Pad Left / Right** to switch to another monster in the area. You can switch targets while holding R and moving.
- Press **L + D-Pad Down** to turn target lock off.
- When the locked monster dies, the lock moves to another monster in the area automatically.
- While locked, the camera height adjusts automatically to the monster's height, so flying monsters stay in frame. D-Pad Up/Down does not move the camera manually while locked; your own camera level is restored when you unlock.
- Monster icons show above the HUD while lock is on, so you can see which monsters you can switch to.

There is also an optional entry, `Hunter's Gaze (R + D-Pad)`, off by default. Enabling it adds R + D-Pad Up to turn lock on and R + D-Pad Down to turn it off, alongside L. L stays the default.

## Install

1. Download the `.ini` for your version (PSP or HD Ver.).
2. Copy it into PPSSPP's Cheats folder, replacing the old file if there is one. Keep the exact filename (`ULJM05800.ini` or `NPJB40001.ini`) - do not rename it.
3. Enable "Hunter's Gaze" in PPSSPP's cheat menu.
4. Start the game fresh. Do not load an old savestate.

Please do not toggle cheats in the middle of a quest. Toggle them at the title screen or after saving.

## Notes

- Target mode does not work with bow, Light Bowgun, or Heavy Bowgun. After aiming with R, the camera stops following the target on ranged weapons, so target mode is off for those weapons to avoid disturbing play.
- PSP only: do not use together with LunaMoo's HP Display or Kurogami2134's damage numbers - their code space overlaps on PSP. On HD Ver. they do not clash.
- This is a CWCheat file for PPSSPP. It is not an mhp3reload mod.

## Credits

- Kurogami2134 - original Target Camera: https://github.com/Kurogami2134/mhp3rd_hd_target_camera
- Made by blue with the help of Muse Spark (AI) - this modified version.

## Source & license

Source code is included in this repo. Licensed under the GNU General Public License v3.0 (see `LICENSE`).
