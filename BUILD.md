# Building Hunter's Gaze

The mod is hand-written MIPS assembly, assembled with [armips](https://github.com/Kingcom/armips) into raw binaries, then converted into a CWCheat `.ini` by a small Python generator.

## Layout

```
work/
  hd_v31.asm
  psp_v31.asm
  target_camera_v31.asm
  gpu_macros.asm
  monster_icons.asm
  gen_cheat_v31.py
```

`hd_v31.asm` and `psp_v31.asm` are thin wrappers: they set the version constants (hooks, caves, task address) and include `target_camera_v31.asm`, which holds the whole mod. `target_camera_v31.asm` also includes `gpu_macros.asm` (GE helpers) and `monster_icons.asm` (species icon data).

## Build

From inside `work/` (create the output folder first if it does not exist):

```
mkdir -p ../bin
armips hd_v31.asm
```

This produces `bin/adds.bin`, `bin/target_cam.bin`, and `bin/RENDER.bin`. Rename them so the PSP build does not overwrite them:

```
mv bin/adds.bin bin/adds_hd.bin
mv bin/target_cam.bin bin/target_cam_hd.bin
mv bin/RENDER.bin bin/RENDER_hd.bin
```

Then assemble the PSP wrapper and rename the same way:

```
armips psp_v31.asm
mv bin/adds.bin bin/adds_psp.bin
mv bin/target_cam.bin bin/target_cam_psp.bin
mv bin/RENDER.bin bin/RENDER_psp.bin
```

Finally, generate the cheat sections (the last argument is the built-in FOV 21:9 address, HD first, then PSP):

```
python3 gen_cheat_v31.py bin/adds_hd.bin bin/target_cam_hd.bin bin/RENDER_hd.bin tc_v31_hd.txt 0x08969F74
python3 gen_cheat_v31.py bin/adds_psp.bin bin/target_cam_psp.bin bin/RENDER_psp.bin tc_v31_psp.txt 0x089652E4
```

The generated text is the `Hunter's Gaze` section of the released `.ini` files (renamed from "Target Camera" to "Hunter's Gaze" in the release file; the `_L` lines are the mod itself). The generator also writes the optional `Hunter's Gaze (R + D-Pad)` entry, off by default.

## Notes

- HD Ver. main hook `0x088E79EC`, render hook `0x0A16A650`, caves `0x0B100000` and `0x0B100130`. PSP main hook `0x088E5F8C`, render hook `0x09D63ADC`, caves `0x08800C00` and `0x08801600`.
- v1.1.1 adds two hooks that refresh the camera/player pointers every frame so lock engages right away: camera-update entry HD `0x088E5F38` / PSP `0x088E454C`, and actor site HD `0x088E6064` / PSP `0x088E4678`. Each stub replays both instructions overwritten by the hook (`j` + delay-slot `nop`) and returns to site+8.
- The generator asserts that `target_cam.bin` fits the gap before the render code; overflow would silently overwrite it.
- Licensed under GPL-3.0. Based on Kurogami2134's Target Camera (https://github.com/Kurogami2134/mhp3rd_hd_target_camera), with fixes and improvements. Made by blue with the help of Muse Spark (AI).
