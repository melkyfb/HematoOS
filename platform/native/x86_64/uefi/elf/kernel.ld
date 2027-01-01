ENTRY(blood_entry)
PHDRS { code PT_LOAD FLAGS(5); data PT_LOAD FLAGS(6); }
SECTIONS {
    . = 0x02000000;
    .text : { *(.text .text.*) } :code
    .rodata : { *(.rodata .rodata.*) } :code
    ASSERT(SIZEOF(.text) + SIZEOF(.rodata) <= 4096, "fixture exceeds one RX page")
    . = 0x02001000;
    .data : { *(.data .data.*) } :data
    /* Do not allow a linker-created orphan after NOBITS to extend p_filesz.
       The scalar static fixture does not require a GOT. */
    .got : { *(.got .got.* .igot .igot.*) } :data
    ASSERT(SIZEOF(.got) == 0, "unexpected GOT dependency in scalar fixture")
    .bss (NOLOAD) : { *(.bss .bss.*) *(COMMON) } :data
    ASSERT(SIZEOF(.data) == 8 && SIZEOF(.bss) == 4088, "unexpected data page")
    /DISCARD/ : { *(.eh_frame*) *(.comment*) *(.note*) }
}
