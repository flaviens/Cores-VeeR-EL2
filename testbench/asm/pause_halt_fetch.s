// SPDX-License-Identifier: Apache-2.0

// The PMU halts the core during a pause. The pause continues after the halt. Afterwards, the core
// has to fetch the next instructions correctly although they are not in the instruction cache yet.

#include "common.s"

#define MCPC        0x7c2
#define CMD_HALT    0x8c        // command of tb_top.sv: halt the core for 100 cycles
#define PAUSE       200         // cycles
#define COUNT       48          // instructions after the pause (three cache lines)

main:
    li x3, STDOUT
    li x5, CMD_HALT
    li x6, PAUSE
    li x8, 0
    j pause

.option norvc
.balign 64
.skip 56
pause:                          // last 8 bytes of a cache line
    sw x5, 0(x3)
    csrw MCPC, x6

.set i, 1
.rept COUNT                     // all different, so a wrong instruction changes the sum
    addi x8, x8, i
    .set i, i + 1
.endr
    li x9, COUNT * (COUNT + 1) / 2
    bne x8, x9, fail
    j _finish
