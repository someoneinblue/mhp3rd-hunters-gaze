.psp
.relativeinclude on
CURRENT_TASK        equ 0x0A05E620
DE1_READ            equ 0x88e6180
DE1_NORMAL          equ 0x88e66f4
DE1_OFF             equ 0xe4d
LOAD_ADD            equ 0x0B100000
MONSTER_POINTER     equ 0x0A1B0AE0
HOOK                equ 0x088E79EC
RENDER_HOOK         equ 0x0A16A650
ViewMatrix          equ 0x09F4F120
sceGeListEnQueue    equ 0x08965990
crosshair_tex_ptr   equ 0x0Bfff360
RENDER_LOAD         equ 0x0B100130
TEX_OFFSET          equ 0x1910
ICON_TEX_OFFSET     equ 0x3d2700
CURSOR_TEX_ADD      equ 0x3a6ea0
CURSOR_CLUT_ADD     equ 0x3af0f0
GLOBAL_PTR          equ 0x8A2F958
PITCH_SITE          equ 0x88E6E54
PITCH_SITE_RET      equ 0x88E6E58
CAM_ENTRY           equ 0x088E5F38
ACTOR_SITE          equ 0x088E6064
ACTOR_V0_IMM        equ -0x2690
PITCH_FALLBACK      equ 1
.include "target_camera_v31.asm"
