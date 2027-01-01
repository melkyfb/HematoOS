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
