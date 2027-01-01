# Independent ELF kernel entry smoke

This isolated QEMU/OVMF fixture builds a separate scalar Blood ELF64 executable
with one RX PT_LOAD at 32 MiB. The PE32+ loader embeds the ELF bytes, validates
the header, exact segment permissions/address/alignment, file/memory extent,
and file-backed entry. It reserves exactly one EfiLoaderCode page at the fixed
address, zeroes it and copies the segment before taking the final memory map.
Blood verifies the LoaderCode and LoaderData stack ownership in the final map.
After ExitBootServices the loader calls the independent SysV ELF entry on the
reserved stack and checks its result; the exact marker is ELFK.

Run `BLOOD_SOURCE=/path/to/pinned/blood ./verify` with the existing native
toolchain. This is a one-page embedded diagnostic, not a general ELF file
loader, external file reader, kernel ABI, new page tables, or real hardware
support. The use of firmware's existing identity mapping does not enforce
kernel W^X; the ELF header permissions are validated, not installed. The
fixture refuses unsupported ELF layouts and uses a disposable guest only.
