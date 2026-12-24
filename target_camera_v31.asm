.psp
CROSSHAIR_DURATION  equ 0x7FFF
icon_size           equ 28
icon_x              equ 0
icon_y              equ 225
BODY_CENTER_OFFSET  equ 80
LOOKAT_BASE_OFFSET  equ 170
PITCH_COOLDOWN_FRAMES equ 15
.include "gpu_macros.asm"
.macro lih,dest,value
	lui			at, value / 0x10000
	lh			dest, value & 0xFFFF(at)
.endmacro
.macro lib,dest,value
	lui			at, value / 0x10000
	lb			dest, value & 0xFFFF(at)
.endmacro
.macro sih,orig,value
	lui			at, value / 0x10000
	sh			orig, value & 0xFFFF(at)
.endmacro
.createfile "adds.bin", 0x0
    .word   LOAD_ADD
    .word   HOOK
    .word   main
    .word   render
    .word   RENDER_HOOK
    .word   CURRENT_TASK
    .word   PITCH_SITE
    .word   pitch_gate
    .word   CAM_ENTRY
    .word   cam_entry_stub
    .word   ACTOR_SITE
    .word   actor_entry_stub
.close
.createfile "target_cam.bin", LOAD_ADD
enabled:
    .byte   0
selected_monster:
    .byte   0
.align 4
.func main
    lw      v0, 0x74(s5)
    lbu     a2, 0x8F(s1)
    li      t0, cam_ptr
    sw      s1, 0x0(t0)
    ; player_ptr = aktor pemain s5, BUKAN a0: di situs hook utama a0 adalah
    ; sisa jal pemeriksa keadaan (bisa aktor, bisa byte kecil), bukan pemain.
    sw      s5, 0x4(t0)
    sw      s5, 0x8(t0)
    lbu     t0, DE1_OFF(s3)
    li      at, aimed
    sb      t0, 0x0(at)
    li      t0, enabled
    lb      t0, 0x0(t0)
    beq     t0, zero, return
    nop
    lib     t0, ranged
    bne     t0, zero, return
    nop
    b       find_angle
    nop
return:
    li      a1, 0
    li      v1, 1
    lbu     a2, 0x8F(s1)
    j       HOOK+8
    li      a3, 0
.endfunc
.func get_angle
    lv.s    s000, 0x80(a0)
    lv.s    s001, 0x88(a0)
    lv.s    s002, 0x80(a1)
    lv.s    s003, 0x88(a1)
    vsub.p  c000, c002, c000
    vmul.p  c002, c000, c000
    vfad.p  s003, c002
    vsqrt.s s003, s003
    vdiv.s  s003, s000, s003
    vasin.s s003, s003
    vsgn.s  s001, s001
	vmul.s  s003, s003, s001
    vzero.s s002
    vsge.s  s000, s001, s002
    lui     a1, 0x4000
    mtv     a1, s002
    vadd.s  s003, s003, s002
    vmul.s  s002, s000, s002
    vadd.s  s003, s003, s002
    li      a1, 0x467fff00
    mtv     a1, s002
    vmul.s  s000, s002, s003
    vf2in.s s000, s000, 0
    mfv     a1, s000
    slti    at, a1, 0x0
    beq     at, zero, no_flip
    li      a2, 0xffff
    addu    a1, a1, a2
no_flip:
    andi    v0, a1, 0xFFFF
    jr      ra
    nop
.endfunc
.close
.createfile "RENDER.bin", RENDER_LOAD
.func render
    addiu       sp, sp, -0x4
    sw          ra, 0x00(sp)
    li          a3, actor_ptr
    lw          a3, 0x0(a3)
    beq         a3, zero, @ranged_done
    nop
    lbu         t0, 0x62(a3)
    sltiu       t0, t0, 9
    xori        t0, t0, 1
    bne         t0, zero, @ranged_set
    nop
    lib         t0, aimed
@ranged_set:
    li          a3, ranged
    sb          t0, 0x0(a3)
    bne         t0, zero, @disabled
    nop
@ranged_done:
    lib         t0, enabled
    beq         t0, zero, @disabled
    nop
    li          t0, GLOBAL_PTR
    lw          t0, 0x0(t0)
    beq         t0, zero, @pitch_skip
    nop
    lib         at, pitch_saved
    bgez        at, @pitch_write
    nop
    lbu         at, 0x14(t0)
    li          a2, pitch_saved
    sb          at, 0x0(a2)
@pitch_write:
    lib         at, pitch_level
    sb          at, 0x14(t0)
@pitch_skip:
    jal         build_chain
    nop
    jal         resolve_selection
    nop
    li          a3, cam_ptr
    lw          a3, 0x0(a3)
    beq         a3, zero, @snap_done
    nop
    lhu         a2, 0x84(a3)
    li          a1, prev_pad
    lw          v0, 0x0(a1)
    sw          a2, 0x0(a1)
    nor         v0, v0, zero
    and         v0, v0, a2
    andi        at, v0, 0x80
    beq         at, zero, @no_left
    nop
    li          a1, chain_count
    lw          a2, 0x0(a1)
    beq         a2, zero, @no_left
    nop
    lib         t1, selected_monster
    srl         t1, t1, 2
    bne         t1, zero, @left_dec
    nop
    move        t1, a2
@left_dec:
    addiu       t1, t1, -1
    li          a1, selected_monster
    sll         at, t1, 2
    sb          at, 0x0(a1)
    li          a1, chain_list
    addu        a1, a1, at
    lw          at, 0x0(a1)
    li          a1, selected_ptr
    sw          at, 0x0(a1)
@no_left:
    andi        at, v0, 0x20
    beq         at, zero, @no_right
    nop
    li          a1, chain_count
    lw          a2, 0x0(a1)
    beq         a2, zero, @no_right
    nop
    lib         t1, selected_monster
    srl         t1, t1, 2
    addiu       t1, t1, 1
    slt         at, t1, a2
    bne         at, zero, @right_store
    nop
    li          t1, 0
@right_store:
    li          a1, selected_monster
    sll         at, t1, 2
    sb          at, 0x0(a1)
    li          a1, chain_list
    addu        a1, a1, at
    lw          at, 0x0(a1)
    li          a1, selected_ptr
    sw          at, 0x0(a1)
@no_right:
@follow_start:
    lib         t1, selected_monster
    li          a1, chain_count
    lw          a1, 0x0(a1)
    sll         a1, a1, 2
    slt         at, t1, a1
    beq         at, zero, @snap_done
    nop
    li          a0, player_ptr
    lw          a0, 0x0(a0)
    beq         a0, zero, @snap_done
    nop
    li          a1, chain_list
    addu        a1, a1, t1
    lw          a1, 0x0(a1)
    beq         a1, zero, @snap_done
    nop
    jal         monster_in_area
    nop
    beq         t0, zero, @snap_done
    nop
    lv.s        s600, 0x80(a0)
    lv.s        s601, 0x88(a0)
    lv.s        s602, 0x80(a1)
    lv.s        s603, 0x88(a1)
    vsub.p      c600, c602, c600
    vmul.p      c602, c600, c600
    vfad.p      s603, c602
    vsqrt.s     s603, s603
    lv.s        s610, 0x84(a1)
    lv.s        s611, 0x84(a0)
    vsub.s      s610, s610, s611
    li          a2, 0xC2B40000
    mtv         a2, s611
    vadd.s      s610, s610, s611
    li          t1, 0
    li          a2, 0xBF410625
    mtv         a2, s611
    vmul.s      s611, s611, s603
    vsge.s      s612, s610, s611
    mfv         a2, s612
    beq         a2, zero, @pitch_lvl_done
    nop
    addiu       t1, t1, 1
    li          a2, 0xBECED917
    mtv         a2, s611
    vmul.s      s611, s611, s603
    vsge.s      s612, s610, s611
    mfv         a2, s612
    beq         a2, zero, @pitch_lvl_done
    nop
    addiu       t1, t1, 1
    li          a2, 0xBDAC0831
    mtv         a2, s611
    vmul.s      s611, s611, s603
    vsge.s      s612, s610, s611
    mfv         a2, s612
    beq         a2, zero, @pitch_lvl_done
    nop
    addiu       t1, t1, 1
    li          a2, 0x3E189375
    mtv         a2, s611
    vmul.s      s611, s611, s603
    vsge.s      s612, s610, s611
    mfv         a2, s612
    beq         a2, zero, @pitch_lvl_done
    nop
    addiu       t1, t1, 1
@pitch_lvl_done:
    lib         t0, pitch_cooldown
    beq         t0, zero, @pitch_maybe_change
    nop
    addiu       t0, t0, -1
    li          a2, pitch_cooldown
    sb          t0, 0x0(a2)
    b           @pitch_lvl_end
    nop
@pitch_maybe_change:
    lib         t0, pitch_level
    beq         t0, t1, @pitch_lvl_end
    nop
    li          a2, pitch_level
    sb          t1, 0x0(a2)
    li          a2, pitch_cooldown
    li          t0, PITCH_COOLDOWN_FRAMES
    sb          t0, 0x0(a2)
@pitch_lvl_end:
    jal         get_angle_r
    nop
    addiu       v0, v0, -0x8000
    sh          v0, 0x80(a3)
    li          a1, crosshair_timer
    li          a2, CROSSHAIR_DURATION
    sh          a2, 0x0(a1)
@snap_done:
    jal         set_cursor
    nop
    lib         a0, selected_monster
    jal         slot_valid
    nop
    bne         t0, zero, @cursor_ok
    nop
    li          at, select_vertices
    sh          zero, 0x08(at)
    sh          zero, 0x18(at)
@cursor_ok:
    li          a3, 0x80
    li          t1, 0x0
    li          t0, 0x0
@loop:
    jal         get_id
    move        a0, t1
    jal         load_texture
    move        a0, v0
    addiu       t1, t1, 4
    addiu       t0, t0, 0x10
    slt         at, t0, a3
    bne         at, zero, @loop
    nop
    li          a0, gpu_code
    li          a2, 0
    li          a3, 0
    jal         sceGeListEnQueue
    li          a1, 0x0
    b           crosshair_stuff
    nop
@disabled:
    li          t0, GLOBAL_PTR
    lw          t0, 0x0(t0)
    beq         t0, zero, @pitch_restored
    nop
    lib         at, pitch_saved
    bltz        at, @pitch_restored
    nop
    sb          at, 0x14(t0)
    li          a2, pitch_level
    sb          at, 0x0(a2)
    li          a2, pitch_saved
    li          at, 0xFF
    sb          at, 0x0(a2)
    li          a2, pitch_cooldown
    sb          zero, 0x0(a2)
@pitch_restored:
    li          a1, crosshair_timer
    sh          zero, 0x0(a1)
    li          a3, cam_ptr
    lw          a3, 0x0(a3)
    beq         a3, zero, @render_return
    nop
    lhu         a2, 0x84(a3)
    li          a1, prev_pad
    sw          a2, 0x0(a1)
    b           @render_return
    nop
@render_return:
    lw          ra, 0x0(sp)
    addiu       sp, sp, 0x4
    lw          a0, 0x8(sp)
    lw          v0, 0x4(sp)
    j           RENDER_HOOK+8
    nop
.endfunc
.func find_angle
    addiu   sp, sp, -0x4
    sw      ra, 0x0(sp)
    lib     a1, selected_monster
    li      a2, chain_list
    addu    a1, a1, a2
    lw      a1, 0x0(a1)
    beq     a1, zero, @@ret
    nop
    jal     monster_in_area
    nop
    beq     t0, zero, @@ret
    nop
    jal     get_angle
    nop
    li      a1, crosshair_timer
    li      a2, CROSSHAIR_DURATION
    sh      a2, 0x0(a1)
@@ret:
    lw      ra, 0x0(sp)
    j       return
    addiu   sp, sp, 0x4
.endfunc
.func pitch_gate
    lhu         v1, 0x86(s1)
    addiu       sp, sp, -0x8
    sw          t0, 0x0(sp)
    sw          t1, 0x4(sp)
    lib         t0, enabled
    beq         t0, zero, @pg_done
    nop
    lib         t0, ranged
    bne         t0, zero, @pg_done
    nop
    andi        v1, v1, 0xFFAF
    sh          v1, 0x86(s1)
.if PITCH_FALLBACK
    lw          t1, 0x184(s1)
    andi        t1, t1, 0xFFFFFFAF
    sw          t1, 0x184(s1)
.endif
@pg_done:
    lw          t0, 0x0(sp)
    lw          t1, 0x4(sp)
    addiu       sp, sp, 0x8
    j           PITCH_SITE_RET
    nop
.endfunc
cam_ptr:
    .word   0
player_ptr:
    .word   0
actor_ptr:
    .word   0
chain_list:
    .word   0, 0, 0, 0, 0, 0, 0, 0
chain_count:
    .word   0
selected_ptr:
    .word   0
state_area:
    .byte   0xFF
ranged:
    .byte   0
aimed:
    .byte   0
.align 4
prev_pad:
    .word   0
icon_stable:
    .byte   0, 0, 0, 0, 0, 0, 0, 0
icon_prev_species:
    .byte   0, 0, 0, 0, 0, 0, 0, 0
icon_prev_area:
    .byte   0xFF
pitch_saved:
    .byte   0xFF
pitch_cooldown:
    .byte   0
pitch_level:
    .byte   2
.align 4
.func build_chain
    addiu       sp, sp, -0x40
    sw          ra, 0x3C(sp)
    sw          s0, 0x38(sp)
    sw          s1, 0x34(sp)
    sw          s2, 0x30(sp)
    sw          t2, 0x2C(sp)
    sw          t3, 0x28(sp)
    sw          t4, 0x24(sp)
    sw          t5, 0x20(sp)
    sw          t6, 0x1C(sp)
    sw          t7, 0x18(sp)
    sw          t8, 0x14(sp)
    sw          t9, 0x10(sp)
    li          t9, chain_list
    li          t2, 0
@bc_zero:
    sll         t3, t2, 2
    addu        t3, t9, t3
    sw          zero, 0x0(t3)
    addiu       t2, t2, 1
    slti        t3, t2, 8
    bne         t3, zero, @bc_zero
    nop
    li          t9, chain_count
    sw          zero, 0x0(t9)
    li          s2, -1
    li          t9, player_ptr
    lw          t9, 0x0(t9)
    beq         t9, zero, @bc_entry
    nop
    lb          s2, 0xD6(t9)
@bc_entry:
    li          t9, MONSTER_POINTER
    lw          s0, 0x0(t9)
    bne         s0, zero, @bc_start
    nop
    lw          s0, 0x4(t9)
    bne         s0, zero, @bc_start
    nop
    lw          s0, 0x8(t9)
    beq         s0, zero, @bc_done
    nop
@bc_start:
    li          s1, 0
    li          t2, 0
@bc_hop:
    slti        t3, t2, 16
    beq         t3, zero, @bc_done
    nop
    beq         s0, zero, @bc_done
    nop
    li          t6, 0x08800000
    sltu        t7, s0, t6
    bne         t7, zero, @bc_done
    nop
    li          t6, 0x0B200000
    sltu        t7, s0, t6
    beq         t7, zero, @bc_done
    nop
    lbu         t6, 0x62(s0)
    beq         t6, zero, @bc_next
    nop
    slti        t7, t6, 65
    beq         t7, zero, @bc_next
    nop
    li          t3, 0
@bc_cyc:
    beq         t3, s1, @bc_collect
    nop
    li          t4, chain_list
    sll         t7, t3, 2
    addu        t4, t4, t7
    lw          t4, 0x0(t4)
    beq         t4, s0, @bc_done
    nop
    addiu       t3, t3, 1
    b           @bc_cyc
    nop
@bc_collect:
    bltz        s2, @bc_hp
    nop
    lb          t6, 0xD6(s0)
    bne         t6, s2, @bc_next
    nop
@bc_hp:
    lh          t6, 0x246(s0)
    blez        t6, @bc_next
    nop
    slti        t7, s1, 8
    beq         t7, zero, @bc_next
    nop
    li          t4, chain_list
    sll         t7, s1, 2
    addu        t4, t4, t7
    sw          s0, 0x0(t4)
    addiu       s1, s1, 1
    li          t4, chain_count
    sw          s1, 0x0(t4)
@bc_next:
    lw          s0, 0x54(s0)
    addiu       t2, t2, 1
    b           @bc_hop
    nop
@bc_done:
    lw          ra, 0x3C(sp)
    lw          s0, 0x38(sp)
    lw          s1, 0x34(sp)
    lw          s2, 0x30(sp)
    lw          t2, 0x2C(sp)
    lw          t3, 0x28(sp)
    lw          t4, 0x24(sp)
    lw          t5, 0x20(sp)
    lw          t6, 0x1C(sp)
    lw          t7, 0x18(sp)
    lw          t8, 0x14(sp)
    lw          t9, 0x10(sp)
    jr          ra
    addiu       sp, sp, 0x40
.endfunc
.func resolve_selection
    li          a1, chain_count
    lw          a2, 0x0(a1)
    li          a1, selected_ptr
    lw          a0, 0x0(a1)
    beq         a0, zero, @rs_fallback
    nop
    li          a3, 0
@rs_find:
    beq         a3, a2, @rs_fallback
    nop
    li          a1, chain_list
    sll         at, a3, 2
    addu        a1, a1, at
    lw          at, 0x0(a1)
    beq         at, a0, @rs_store
    nop
    addiu       a3, a3, 1
    b           @rs_find
    nop
@rs_fallback:
    beq         a2, zero, @rs_empty
    nop
    lib         a3, selected_monster
    srl         a3, a3, 2
    slt         at, a3, a2
    bne         at, zero, @rs_pick
    nop
    addiu       a3, a2, -1
@rs_pick:
    li          a1, chain_list
    sll         at, a3, 2
    addu        a1, a1, at
    lw          at, 0x0(a1)
    li          a1, selected_ptr
    sw          at, 0x0(a1)
@rs_store:
    li          a1, selected_monster
    sll         at, a3, 2
    sb          at, 0x0(a1)
    jr          ra
    nop
@rs_empty:
    li          a1, selected_ptr
    sw          zero, 0x0(a1)
    li          a1, selected_monster
    sb          zero, 0x0(a1)
    jr          ra
    nop
.endfunc
.func get_angle_r
    lv.s    s600, 0x80(a0)
    lv.s    s601, 0x88(a0)
    lv.s    s602, 0x80(a1)
    lv.s    s603, 0x88(a1)
    vsub.p  c600, c602, c600
    vmul.p  c602, c600, c600
    vfad.p  s603, c602
    vsqrt.s s603, s603
    vdiv.s  s603, s600, s603
    vasin.s s603, s603
    vsgn.s  s601, s601
	vmul.s  s603, s603, s601
    vzero.s s602
    vsge.s  s600, s601, s602
    lui     a1, 0x4000
    mtv     a1, s602
    vadd.s  s603, s603, s602
    vmul.s  s602, s600, s602
    vadd.s  s603, s603, s602
    li      a1, 0x467fff00
    mtv     a1, s602
    vmul.s  s600, s602, s603
    vf2in.s s600, s600, 0
    mfv     a1, s600
    slti    at, a1, 0x0
    beq     at, zero, no_flip_r
    li      a2, 0xffff
    addu    a1, a1, a2
no_flip_r:
    andi    v0, a1, 0xFFFF
    jr      ra
    nop
.endfunc
.func monster_in_area
    lb      t0, 0xD6(a0)
    lb      t1, 0xD6(a1)
    xor     t0, t0, t1
    jr      ra
    slti    t0, t0, 0x1
.endfunc
.func set_cursor
    lih         a0, selected_monster
    li          a1, chain_count
    lw          a1, 0x0(a1)
    sll         a1, a1, 2
    slt         at, a0, a1
    bne         at, zero, @continue
    nop
    li          a0, 0
    sih         a0, selected_monster
@continue:
    srl         a0, a0, 2
    li          at, select_vertices
    li          a2, icon_size
    mult        a0, a2
    mflo        a0
    addiu       a0, a0, icon_x+(11*icon_size/42)
    sh          a0, 0x08(at)
    addiu       a0, a0, (22*icon_size/42)
    sh          a0, 0x18(at)
    jr          ra
    nop
.endfunc
.func get_id
    srl         a2, a0, 2
    li          a1, chain_list
    addu        a1, a1, a0
    lw          a0, 0x0(a1)
    beq         a0, zero, get_id_hide
    nop
    li          a1, player_ptr
    lw          a1, 0x0(a1)
    beq         a1, zero, get_id_species
    nop
    lb          at, 0xD6(a1)
    lb          a1, 0xD6(a0)
    bne         at, a1, get_id_hide
    nop
get_id_species:
    lb          v0, 0x62(a0)
    slti        at, v0, 65
    beq         at, zero, get_id_hide
    nop
    li          a1, player_ptr
    lw          a1, 0x0(a1)
    beq         a1, zero, get_id_stable
    nop
    lb          at, 0xD6(a1)
    li          a1, icon_prev_area
    lb          a0, 0x0(a1)
    beq         at, a0, get_id_stable
    nop
    sb          at, 0x0(a1)
    li          a1, icon_stable
    sb          zero, 0x0(a1)
    sb          zero, 0x1(a1)
    sb          zero, 0x2(a1)
    sb          zero, 0x3(a1)
    sb          zero, 0x4(a1)
    sb          zero, 0x5(a1)
    sb          zero, 0x6(a1)
    sb          zero, 0x7(a1)
    li          a1, icon_prev_species
    sb          zero, 0x0(a1)
    sb          zero, 0x1(a1)
    sb          zero, 0x2(a1)
    sb          zero, 0x3(a1)
    sb          zero, 0x4(a1)
    sb          zero, 0x5(a1)
    sb          zero, 0x6(a1)
    sb          zero, 0x7(a1)
get_id_stable:
    li          a1, icon_prev_species
    addu        a1, a1, a2
    lb          at, 0x0(a1)
    beq         at, v0, get_id_count
    nop
    sb          v0, 0x0(a1)
    li          a1, icon_stable
    addu        a1, a1, a2
    li          at, 1
    sb          at, 0x0(a1)
    li          v0, 0x0
    jr          ra
    nop
get_id_count:
    li          a1, icon_stable
    addu        a1, a1, a2
    lb          at, 0x0(a1)
    slti        a0, at, 2
    beq         a0, zero, get_id_ret
    nop
    addiu       at, at, 1
    sb          at, 0x0(a1)
    slti        a0, at, 2
    beq         a0, zero, get_id_ret
    nop
    li          v0, 0x0
    jr          ra
    nop
get_id_hide:
    li          v0, 0x0
get_id_ret:
    jr          ra
    nop
.endfunc
.func slot_valid
    li          a1, chain_list
    addu        a1, a1, a0
    lw          a0, 0x0(a1)
    beq         a0, zero, slot_invalid
    nop
    lb          t0, 0x62(a0)
    slti        at, t0, 65
    beq         at, zero, slot_invalid
    nop
    lh          t0, 0x246(a0)
    blez        t0, slot_invalid
    nop
    li          a1, player_ptr
    lw          a1, 0x0(a1)
    beq         a1, zero, slot_valid_ok
    nop
    lb          at, 0xD6(a1)
    lb          a1, 0xD6(a0)
    bne         at, a1, slot_invalid
    nop
slot_valid_ok:
    li          t0, 1
    jr          ra
    nop
slot_invalid:
    li          t0, 0
    jr          ra
    nop
.endfunc
.func load_texture
    bne         a0, zero, normal_tex_load
    nop
    li          at, vertices
    addu        at, at, t0
    addu        at, at, t0
    sw          zero, 0x00(at)
    sw          zero, 0x10(at)
    li          at, TEX_OFFSET
    li          a1, clut_add
    addu        a1, a1, t0
    sh          at, 0x0(a1)
    jr          ra
    nop
normal_tex_load:
    addiu       a0, a0, -1
    li          at, icons
    sll         a0, a0, 1
    add         a1, at, a0
    lb          a0, 0x0(a1)
    lb          a1, 0x1(a1)
    sll         a1, a1, 6
    li          at, TEX_OFFSET
    add         at, at, a1
    li          a1, clut_add
    addu        a1, a1, t0
    sh          at, 0x0(a1)
    li          at, vertices
    addu        at, at, t0
    addu        at, at, t0
    srl         a1, a0, 0x3
    li          a2, 42
    mult        a1, a2
    mflo        a1
    sh          a1, 0x02(at)
    addiu       a1, a1, 42
    sh          a1, 0x12(at)
    srl         a1, a0, 0x3
    sll         a1, a1, 0x3
    subu        a1, a0, a1
    li          a2, 42
    mult        a1, a2
    mflo        a1
    sh          a1, 0x00(at)
    addiu       a1, a1, 42
    sh          a1, 0x10(at)
ret:
    jr          ra
    nop
.endfunc
.area 65*2, 0x0
icons:
.include "monster_icons.asm"
.endarea
.align 4
crosshair_timer:
    .word       0xDEADBEEF
.func crosshair_stuff
    li          a1, crosshair_timer
    lh          a0, 0x0(a1)
    beq         a0, zero, @render_return
    nop
    addiu       a0, a0, -0x1
    sh          a0, 0x0(a1)
    li          a0, crosshair_tex_ptr
    lw          a0, 0x0(a0)
    sll         a0, a0, 8
    srl         a0, a0, 8
    lui         a1, 0xA000
    or          a1, a0, a1
    li          a2, crosshair_tex_add
    sw          a1, 0x0(a2)
    li          a1, 0x8210
    add         a0, a0, a1
    lui         a1, 0xB000
    or          a1, a0, a1
    li          a2, crosshair_clut_add
    sw          a1, 0x0(a2)
world_to_screen:
    li      a0, ViewMatrix
    lv.q    r100, 0x00(a0)
    lv.q    r101, 0x10(a0)
    lv.q    r102, 0x20(a0)
    lv.q    r103, 0x30(a0)
    li      a0, chain_list
    lih     a1, selected_monster
    addu    a0, a0, a1
    lw		a0, 0x0(a0)
    beq     a0, zero, @render_return
    nop
    li      a1, player_ptr
    lw      a1, 0x0(a1)
    beq     a1, zero, @wts_area_ok
    nop
    lb      at, 0xD6(a1)
    lb      a1, 0xD6(a0)
    beq     at, a1, @wts_area_ok
    nop
    b       @render_return
    nop
@wts_area_ok:
    lv.q  c500, 0x80(a0)
    vone.s  s503
    vtfm4.q r600, m100, c500
    vzero.q  c500
    vzero.q  c510
    vzero.q  c520
    vzero.q  c530
    li	a0,	0x3f9b8c00
    mtv	a0, s500
    li	a0, 0x40093eff
    mtv	a0, s511
    li	a0, 0xbf800000
    mtv	a0, s522
    li	a0, 0xbf800000
    mtv	a0, s532
    li	a0, 0xc2700000
    mtv	a0, s523
    vtfm4.q r601, M500, r600
    vdiv.s s602, s601, s631
    vdiv.s s612, s611, s631
    vdiv.s s622, s621, s631
    li	a0, 0x43f00000
    mtv	a0, s600
    li	a0, 0x43880000
    mtv	a0, s610
    li	a0, 0x3f000000
    mtv	a0, s620
    vadd.s s602, s602, s630
    vmul.s s602, s602, s620
    vmul.s s602, s602, s600
    vsub.s s612, s630, s612
    vmul.s s612, s612, s620
    vmul.s s612, s612, s610
    vf2iz.p     r602, r602, 0
    mfv         a1, s602
    mfv         a2, s612
    addiu       a1, a1, -0xC
    addiu       a2, a2, -0x15
    li          a0, crosshair_vertices
    sh          a1, 0x08(a0)
    sh          a2, 0x0A(a0)
    addiu       a1, a1, 25
    addiu       a2, a2, 25
    sh          a1, 0x18(a0)
    sh          a2, 0x1A(a0)
    li          a0, crosshair_gpu
    li          a2, 0
    li          a3, 0
    jal         sceGeListEnQueue
    li          a1, 0x0
    b           @render_return
    nop
.endfunc
.align 0x10
crosshair_gpu:
    offset      0
    base        RENDER_LOAD >> 24
    vtype       1, 2, 7, 0, 2, 0, 0, 0
    tfilter     0, 0
    tmode       1, 0, 0
    tpf         4
crosshair_tex_add:
    tbp0        0x6AA950
    tbw0        0x100, 9
    tsize0      8, 8
    clutf       3, 0xff
    clutaddhi   0x09
    vaddr       crosshair_vertices-(RENDER_LOAD & 0xFF000000)
    tme         1
    tfunc       0, 1
crosshair_clut_add:
    clutaddlo     0x6AA950+0x8210
    load_clut   2
    tflush
    prim        2, 6
    finish
    end
.align 0x10
gpu_code:
    offset      0
    base        RENDER_LOAD >> 24
    vtype       1, 2, 7, 0, 2, 0, 0, 0
    tfilter     0, 0
    tmode       1, 0, 0
    tpf         4
    tbp0        ICON_TEX_OFFSET
    tbw0        0x160, 9
    tsize0      9, 9
    clutf       3, 0xff
    clutaddhi   0x09
    vaddr       vertices-(RENDER_LOAD & 0xFF000000)
    tme         1
    tfunc       0, 1
clut_add:
    clutaddlo   ((ICON_TEX_OFFSET & 0xFF0000) + 0x10000)
    load_clut   2
    tflush
    prim        2, 6
    clutaddlo   ((ICON_TEX_OFFSET & 0xFF0000) + 0x10000)
    load_clut   2
    tflush
    prim        2, 6
    clutaddlo   ((ICON_TEX_OFFSET & 0xFF0000) + 0x10000)
    load_clut   2
    tflush
    prim        2, 6
    clutaddlo   ((ICON_TEX_OFFSET & 0xFF0000) + 0x10000)
    load_clut   2
    tflush
    prim        2, 6
    clutaddlo   ((ICON_TEX_OFFSET & 0xFF0000) + 0x10000)
    load_clut   2
    tflush
    prim        2, 6
    clutaddlo   ((ICON_TEX_OFFSET & 0xFF0000) + 0x10000)
    load_clut   2
    tflush
    prim        2, 6
    clutaddlo   ((ICON_TEX_OFFSET & 0xFF0000) + 0x10000)
    load_clut   2
    tflush
    prim        2, 6
    clutaddlo   ((ICON_TEX_OFFSET & 0xFF0000) + 0x10000)
    load_clut   2
    tflush
    prim        2, 6
    tbp0        CURSOR_TEX_ADD
    tbw0        256, 9
    tsize0      8, 8
    clutaddlo   CURSOR_CLUT_ADD
    load_clut   2
    tflush
    prim        2, 6
    finish
    end
.align 0x10
vertices:
    vertex      42, 0, 0xFFFFFFFF, icon_x+icon_size*0, icon_y, 0
    vertex      42+42, 42, 0xFFFFFFFF, icon_x+icon_size*1, icon_y+icon_size, 0
    vertex      42, 0, 0xFFFFFFFF, icon_x+icon_size*1, icon_y, 0
    vertex      42+42, 42, 0xFFFFFFFF, icon_x+icon_size*2, icon_y+icon_size, 0
    vertex      42, 0, 0xFFFFFFFF, icon_x+icon_size*2, icon_y, 0
    vertex      42+42, 42, 0xFFFFFFFF, icon_x+icon_size*3, icon_y+icon_size, 0
    vertex      42, 0, 0xFFFFFFFF, icon_x+icon_size*3, icon_y, 0
    vertex      42+42, 42, 0xFFFFFFFF, icon_x+icon_size*4, icon_y+icon_size, 0
    vertex      42, 0, 0xFFFFFFFF, icon_x+icon_size*4, icon_y, 0
    vertex      42+42, 42, 0xFFFFFFFF, icon_x+icon_size*5, icon_y+icon_size, 0
    vertex      42, 0, 0xFFFFFFFF, icon_x+icon_size*5, icon_y, 0
    vertex      42+42, 42, 0xFFFFFFFF, icon_x+icon_size*6, icon_y+icon_size, 0
    vertex      42, 0, 0xFFFFFFFF, icon_x+icon_size*6, icon_y, 0
    vertex      42+42, 42, 0xFFFFFFFF, icon_x+icon_size*7, icon_y+icon_size, 0
    vertex      42, 0, 0xFFFFFFFF, icon_x+icon_size*7, icon_y, 0
    vertex      42+42, 42, 0xFFFFFFFF, icon_x+icon_size*8, icon_y+icon_size, 0
select_vertices:
    vertex      129, 56, 0xFFFFFFFF, icon_x+(11*icon_size/42), icon_y+(32*icon_size/42), 0
    vertex      140, 63, 0xFFFFFFFF, icon_x+((11+22)*icon_size/42), icon_y+((32+14)*icon_size/42), 0
crosshair_vertices:
    vertex      57, 142, 0xFFFFFFFF, 0, 0, 0
    vertex      82, 167, 0xFFFFFFFF, 100, 100, 0

; fix lock (2026-12-24): isi pointer tiap frame, bukan hanya di hook utama
; yang jalurnya bersyarat.
; PENTING: a0 di pintu masuk update kamera adalah OBJEK KAMERA (s2), bukan
; aktor pemain. Struct kamera = a0+0xA0 (s1). Byte 0xD6(a0) adalah field
; struct kamera, BUKAN area pemain. Versi sebelumnya menulis player_ptr=a0
; tiap frame -> build_chain menyaring semua monster (area tidak cocok),
; ikon/lock hidup sepersekian detik lalu hilang. Aktor pemain yang benar
; adalah v0/s5 di situs actor (hasil pencari aktor tabel pemain, pos 0x80,
; area 0xD6, senjata 0x62).
cam_entry_stub:
    li          t0, cam_ptr
    addiu       t1, a0, 0xA0
    sw          t1, 0x0(t0)
    ; tiru KEDUA instruksi yang tertimpa hook (j + nop delay slot):
    ; addiu sp,-0x190 DAN sw s2,0x158(sp), lalu kembali ke +8.
    addiu       sp, sp, -0x190
    sw          s2, 0x158(sp)
    j           CAM_ENTRY+8
    nop
; actor segar: situs move s5,v0 sesudah jal pencari aktor, jalur normal quest.
; v0 = aktor pemain, s3 = global, byte aimed sama seperti hook utama.
; Reset pilihan bila aktor/area berganti supaya tidak menunjuk keadaan basi.
actor_entry_stub:
    li          t0, actor_ptr
    sw          v0, 0x0(t0)
    beq         v0, zero, @ae_aimed
    nop
    lw          t1, -0x4(t0)
    bne         t1, v0, @ae_reset
    nop
    lb          t1, 0xD6(v0)
    li          t2, state_area
    lb          t2, 0x0(t2)
    beq         t1, t2, @ae_store
    nop
@ae_reset:
    li          t2, selected_ptr
    sw          zero, 0x0(t2)
    li          t2, prev_pad
    sw          zero, 0x0(t2)
    li          t2, selected_monster
    sb          zero, 0x0(t2)
    lb          t1, 0xD6(v0)
    li          t2, state_area
    sb          t1, 0x0(t2)
@ae_store:
    li          t0, player_ptr
    sw          v0, 0x0(t0)
@ae_aimed:
    lbu         t1, DE1_OFF(s3)
    li          t0, aimed
    sb          t1, 0x0(t0)
    ; tiru KEDUA instruksi tertimpa: move s5,v0 DAN addiu v0,v1,ACTOR_V0_IMM
    ; (imm beda HD/PSP), lalu kembali ke +8.
    move        s5, v0
    addiu       v0, v1, ACTOR_V0_IMM
    j           ACTOR_SITE+8
    nop
.close
