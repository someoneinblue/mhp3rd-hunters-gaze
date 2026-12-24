import struct, sys

def w32(data):
    return [struct.unpack('<I', data[i:i+4])[0] for i in range(0, len(data)-3, 4)]

def write_once(out, addr, data):
    words = w32(data)
    out.append(f"_L 0xE{len(words):03X}{words[0]&0xFFFF:04X} 0x1{addr-0x8800000:07X}")
    for i, w in enumerate(words):
        if w == 0xDEADBEEF: continue
        out.append(f"_L 0x2{addr+4*i-0x8800000:07X} 0x{w:08X}")

def write_words(out, addr, words):
    for i, w in enumerate(words):
        if w == 0xDEADBEEF: continue
        out.append(f"_L 0x2{addr+4*i-0x8800000:07X} 0x{w:08X}")

def gen(adds_path, tcam_path, render_path, out_path, fov_addr=None):
    adds = open(adds_path,'rb').read()
    load_add, hook, main, render_main, render_hook, task = struct.unpack('6I', adds[:0x18])
    out = []
    out.append("_C0 Target Camera 1/3")
    tcam_full = open(tcam_path,'rb').read()
    # audit A2 (2026-12-01): target_cam.bin must fit the gap before RENDER;
    # overflow would silently overwrite the render code start
    gap = render_main - load_add
    assert len(tcam_full) <= gap, \
        f"target_cam.bin is {len(tcam_full)} bytes but the gap before RENDER is only {gap} bytes"
    tcam = tcam_full[4:]
    write_once(out, load_add+4, tcam)
    write_words(out, hook, [0x0A000000 | (main//4), 0])
    if len(adds) >= 0x20:
        pitch_site, pitch_gate = struct.unpack('2I', adds[0x18:0x20])
        write_words(out, pitch_site, [0x0A000000 | (pitch_gate//4)])
    if len(adds) >= 0x30:
        cam_entry_site, cam_entry, actor_site, actor_entry = struct.unpack('4I', adds[0x20:0x30])
        write_words(out, cam_entry_site, [0x08000000 | (cam_entry//4), 0])
        write_words(out, actor_site, [0x08000000 | (actor_entry//4), 0])
    out.append("_C0 Target Camera 2/3")
    la = f"{load_add-0x8800000:08X}"
    out.append("_L 0xD0000000 0x10000110")
    out.append(f"_L 0x{la} 0x00000001")
    out.append("_L 0xD0000000 0x10000140")
    out.append(f"_L 0x{la} 0x00000000")
    out.append("_C0 Target Camera 3/3")
    var = load_add + 1
    add2 = f"{var-0x8800000+2:07X}"
    # selection now handled in asm (enabled-gated); keep entry harmless
    out.append(f"_L 0x0{add2} 0x00000000")
    out.append("_C0 Target Camera UI 1/2")
    write_once(out, render_main, open(render_path,'rb').read())
    out.append("_C0 Target Camera UI 2/2")
    out.append(f"_L 0xE0026167 0x0{task-0x8800000:07X}")
    write_words(out, render_hook, [0x0A000000 | (render_main//4), 0])
    # built-in FOV 21:9 (blue, 2026-12-04): identical line to MTH/DN; idempotent when combined
    if fov_addr is not None:
        out.append(f"_L 0x2{fov_addr-0x8800000:07X} 0x4017B426")
    # optional R + D-Pad combos (blue, 2026-12-03): L stays the default in 2/3;
    # this entry ships OFF (_C0), enabling it adds R+Up=on / R+Down=off alongside L
    out.append("_C0 Hunter's Gaze (R + D-Pad)")
    out.append("_L 0xD0000000 0x10000210")
    out.append(f"_L 0x{la} 0x00000001")
    out.append("_L 0xD0000000 0x10000240")
    out.append(f"_L 0x{la} 0x00000000")
    open(out_path,'w').write("\n".join(out)+"\n")

if __name__ == "__main__":
    gen(sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4],
        int(sys.argv[5], 16) if len(sys.argv) > 5 else None)
