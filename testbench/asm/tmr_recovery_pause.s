// SPDX-License-Identifier: Apache-2.0

// TMR recoveries after a fault during a pause. The interrupt of internal timer 0 has to end the pause.

#include "common.s"

#define CMD_FAULT   0x1b0       // command of tb_top_tmr.sv: report core 0 as faulty
#define PAUSE       5000        // cycles, about ten times as long as a recovery
#define TIMER       1000        // the interrupt arrives after the recovery
#define LIMIT       2500        // latest arrival

main:
    la x5, timer_handler
    csrw mtvec, x5
    li x5, 0x20000000           // mie: internal timer 0
    csrw mie, x5
    li x5, TIMER
    csrw 0x7d3, x5              // mitb0

    li x3, STDOUT
    li x5, CMD_FAULT
    li x6, PAUSE
    li x10, 5                   // mitctl0: count, also during a pause
    li x11, LIMIT
    li x12, 0x8000001d          // mcause: internal timer 0

.irp distance, 0, 1, 2, 3
    li x9, 0
    csrw 0x7d2, zero            // mitcnt0
    csrr x7, mcycle
    csrw 0x7d4, x10             // mitctl0
    sw x5, 0(x3)                // the fault follows a few cycles later
.rept \distance
    nop
.endr
    csrw 0x7c2, x6              // mcpc: pause
1:  beqz x9, 1b                 // the handler writes x8 and x9
    bne x9, x12, fail
    bgtu x8, x11, fail
.endr
    j _finish

.balign 64
timer_handler:
    csrr x8, mcycle
    sub x8, x8, x7
    csrw 0x7d4, zero            // mitctl0: stop
    csrr x9, mcause
    mret
