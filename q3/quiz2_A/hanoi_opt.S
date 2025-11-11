    .data
obdata:     .byte   0x3c, 0x3b, 0x3a

str1:       .asciz  "Move Disk "
STR1_LEN =  . - str1 - 1

str2:       .asciz  " from "
STR2_LEN =  . - str2 - 1

str3:       .asciz  " to "
STR3_LEN =  . - str3 - 1

digit_buf:  .byte 0

    .text

# --- syscalls ---
# write(fd=1, buf, len): a0=1, a1=buf, a2=len, a7=64
# exit(status): a0=status, a7=93

    .macro WRITE_STR label, len
        li   a0, 1
        la   a1, \label
        li   a2, \len
        li   a7, 64
        ecall
    .endm

    .macro WRITE_CH reg
        la   t0, digit_buf
        sb   \reg, 0(t0)
        li   a0, 1
        mv   a1, t0
        li   a2, 1
        li   a7, 64
        ecall
    .endm

    .text
    .globl  hanoi_opt
    .type hanoi_opt, %function
hanoi_opt:
    addi    x2, x2, -32
    sw      x8, 0(x2)
    sw      x9, 4(x2)
    sw      x18, 8(x2)
    sw      x19, 12(x2)
    sw      x20, 16(x2)

    la      x20, obdata
    sw      x0, 20(x2)
    sw      x0, 24(x2)
    sw      x0, 28(x2)

    addi    x7, x0, 0          # gray(n-1)
    addi    x8, x0, 1          # move counter starts at 1

game_loop:
    addi    x5, x0, 8
    beq     x8, x5, finish_game

    srli    x5, x8, 1
    xor     x6, x8, x5         # gray(n)
    xor     x5, x6, x7         # changed bits

    mv      x28, x6            # keep gray(n)
    addi    x9, x0, 0

    andi    x6, x5, 1
    bne     x6, x0, disk_found

    addi    x9, x0, 1
    andi    x6, x5, 2
    bne     x6, x0, disk_found

    addi    x9, x0, 2

disk_found:
    slli    x5, x9, 2
    addi    x5, x5, 20
    add     x5, x2, x5
    lw      x18, 0(x5)

    bne     x9, x0, handle_large

    addi    x19, x18, 2
    addi    x6, x0, 3
    blt     x19, x6, display_move
    sub     x19, x19, x6
    jal     x0, display_move

handle_large:
    lw      x6, 20(x2)
    addi    x19, x0, 3
    sub     x19, x19, x18
    sub     x19, x19, x6

display_move:
    add     x5, x20, x18
    lbu     x11, 0(x5)
    li      x6, 0x6F
    xor     x11, x11, x6
    addi    x11, x11, -0x12

    add     x7, x20, x19
    lbu     x12, 0(x7)
    xor     x12, x12, x6
    addi    x12, x12, -0x12

    mv      x29, x11
    mv      x30, x12
    WRITE_STR str1, STR1_LEN
    addi      x13, x9, '1'
    WRITE_CH  x13
    WRITE_STR str2, STR2_LEN
    WRITE_CH  x29
    WRITE_STR str3, STR3_LEN
    WRITE_CH  x30
    li        x13, '\n'
    WRITE_CH  x13

    slli    x5, x9, 2
    addi    x5, x5, 20
    add     x5, x2, x5
    sw      x19, 0(x5)

    mv      x7, x28            # update gray(n-1)
    addi    x8, x8, 1
    jal     x0, game_loop

finish_game:
    lw      x8, 0(x2)
    lw      x9, 4(x2)
    lw      x18, 8(x2)
    lw      x19, 12(x2)
    lw      x20, 16(x2)
    addi    x2, x2, 32
    ret
