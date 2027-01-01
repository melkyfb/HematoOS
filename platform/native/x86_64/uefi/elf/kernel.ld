ENTRY(blood_entry)
PHDRS { code PT_LOAD FLAGS(5); }
SECTIONS {
    . = 0x02000000;
    .text : { *(.text .text.*) } :code
    .rodata : { *(.rodata .rodata.*) } :code
    /DISCARD/ : { *(.eh_frame*) *(.comment*) *(.note*) }
    ASSERT(SIZEOF(.text) + SIZEOF(.rodata) <= 4096, "fixture exceeds one RX page")
}
