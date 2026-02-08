OUTPUT_ARCH(riscv)
ENTRY(_start)
MEMORY {
    IMEM (rx)  : ORIGIN = 0x00000000, LENGTH = 4K
    DMEM (rwx) : ORIGIN = 0x00001000, LENGTH = 4K
}
SECTIONS {
    .text : { *(.text.init) *(.text*) } > IMEM
    .rodata : { *(.rodata*) } > IMEM
    .data : { *(.data*) *(.sdata*) __global_pointer$ = . + 0x800; } > DMEM
    .bss : { __bss_start = .; *(.bss*) *(.sbss*) __bss_end = .; } > DMEM
}
