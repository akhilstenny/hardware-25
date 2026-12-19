add:
    addi    sp, sp, -32     # grab a 32-byte scratchpad in RAM (stack grows downward)
    sw      s0, 28(sp)      # [sw #1] save the caller's bookmark (s0)
    addi    s0, sp, 32      # set our own bookmark (s0) at the top of our scratchpad
    sw      a0, -20(s0)     # [sw #2] copy 'a' from box a0 into a RAM locker
    sw      a1, -24(s0)     # [sw #3] copy 'b' from box a1 into a RAM locker
    lw      a4, -20(s0)     # [lw #1] read 'a' right back out of RAM into box a4
    lw      a5, -24(s0)     # [lw #2] read 'b' right back out of RAM into box a5
    add     a5, a4, a5      # add both boxes, put answer in a5
    mv      a0, a5          # copy answer into return box a0
    lw      s0, 28(sp)      # [lw #3] restore the caller's old bookmark (s0)
    addi    sp, sp, 32      # give the 32-byte scratchpad back
    jr      ra              # return to caller (same as ret)