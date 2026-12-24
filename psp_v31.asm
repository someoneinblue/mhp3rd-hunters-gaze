.psp
.relativeinclude on
CURRENT_TASK        equ 0x09C57CA0
DE1_READ            equ 0x88e4794
DE1_NORMAL          equ 0x88e4d08
DE1_OFF             equ 0xde1
LOAD_ADD            equ 0x08800C00
MONSTER_POINTER     equ 0x09DA9860
HOOK                equ 0x088e5f8c
RENDER_HOOK         equ 0x09D63ADC
ViewMatrix          equ 0x09B486B0
sceGeListEnQueue    equ 0x08960CF8
crosshair_tex_ptr   equ 0x09FFF360
RENDER_LOAD         equ 0x08801600
TEX_OFFSET          equ 0xAED0
ICON_TEX_OFFSET     equ 0x2cbcc0
CURSOR_TEX_ADD      equ 0x2a0460
CURSOR_CLUT_ADD     equ 0x2A86B0
GLOBAL_PTR          equ 0x8A29198
PITCH_SITE          equ 0x88E5470
PITCH_SITE_RET      equ 0x88E5474
CAM_ENTRY           equ 0x088E454C
ACTOR_SITE          equ 0x088E4678
ACTOR_V0_IMM        equ -0x7340
PITCH_FALLBACK      equ 0
.include "target_camera_v31.asm"
