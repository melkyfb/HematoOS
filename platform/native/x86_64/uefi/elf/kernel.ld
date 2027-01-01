ENTRY(blood_entry)
PHDRS { code PT_LOAD FLAGS(5); data PT_LOAD FLAGS(6); }
SECTIONS {
    . = 0x02000000;
    .text : { *(.text .text.*) } :code
    .rodata : { *(.rodata .rodata.*) } :code
    ASSERT(SIZEOF(.text) + SIZEOF(.rodata) <= 4096, "fixture exceeds one RX page")
    . = 0x02001000;
    .data : { *(.data .data.*) } :data
    .bss (NOLOAD) : { *(.bss .bss.*) *(COMMON) } :data
    ASSERT(SIZEOF(.data) == 8 && SIZEOF(.bss) == 4088, "unexpected data page")
    /DISCARD/ : { *(.eh_frame*) *(.comment*) *(.note*) }
}
