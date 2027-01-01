# Independent ELF RX/RW kernel entry smoke

The PE32+ fixture validates exactly two separate ELF64 PT_LOAD segments: a
one-page RX code extent at 32 MiB and a disjoint RW page containing eight
initialized bytes and 4088 BSS bytes. It checks header/offset/flags/size/entry
before reserving each page with the appropriate UEFI memory type. The RW page
is poisoned then explicitly zeroed and populated. Blood verifies descriptor
ownership in the final map, and the independent SysV Blood ELF reads its
initialized value, checks every BSS word, rejects out-of-range access, and
writes/restores its final BSS word after ExitBootServices. The narrow assembly
accessors cannot address outside the ELF's data page. Success emits ELFK.

This remains an embedded fixed-layout diagnostic, not a generic ELF reader,
production kernel ABI, or a new paging implementation. The firmware identity
mapping is still used; segment flags are validated but kernel W^X has not
been installed.

## ELF layout regression gate

The static payload uses the same GNU ELF linker as the native BIOS build; PE32+ still uses LLD. The ELF script places any GOT before BSS and refuses a nonempty GOT. A host-side checker verifies the exact RX/RW program headers, initialized word, SHT_NOBITS BSS and byte counts before the EFI image embeds the payload. It also rejects five independent mutations, including a full file-backed RW page (the prior CI failure). The guest's stricter checks and poisoned-then-zeroed verification are unchanged.

## Post-exit owned page root

Four page-table pages are reserved as LoaderData below 128 MiB, independently validated against the live firmware map, and populated only after ExitBootServices. The fixture loads a fresh four-level CR3, disables stale global translations, enables CR0.WP and EFER.NXE, identity maps the bootstrap RAM window, and replaces the 32 MiB large-page mapping with exactly two supervisor pages: RX code and RW/NX data. The rest of that 2 MiB region is unmapped. Blood checks the root, ancestor entries, flags, and guard entry before the separate ELF entry executes. The diagnostic changes to ELFP.

Only the two ELF pages enforce W^X; the remaining bootstrap identity map is still permissive. The fixture refuses unsupported LA57/PCID, lacks its own exception/interrupt tables and does not demonstrate actual fault delivery. It is not production-wide W^X, a general VMM, SMP support or real-hardware validation.
