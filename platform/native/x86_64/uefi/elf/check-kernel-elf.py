"""Check the fixed scalar ELF fixture before building the EFI image.

No loader policy is relaxed when a linker emits a different layout.
"""
from pathlib import Path
import struct
import sys

def require(condition, message):
    if not condition:
        raise ValueError(message)

def validate(data):
    require(len(data) >= 8200, "truncated fixture")
    require(data[:7] == b"\x7fELF\x02\x01\x01", "expected ELF64 little endian")
    kind, machine, version, entry, phoff, shoff, _, ehsize, phsize, phnum, shsize, shnum, names = struct.unpack_from("<HHIQQQIHHHHHH", data, 16)
    require((kind, machine, version, phoff, ehsize, phsize, phnum) == (2, 62, 1, 64, 64, 56, 2), "unexpected ELF header")
    code = struct.unpack_from("<II6Q", data, 64)
    rw = struct.unpack_from("<II6Q", data, 120)
    tag, flags, offset, va, pa, filesz, memsz, align = code
    require((tag, flags, offset, va, pa, align) == (1, 5, 4096, 0x2000000, 0x2000000, 4096), "unexpected RX segment")
    require(0 < filesz <= memsz <= 4096 and offset + filesz <= len(data), "invalid RX range")
    require(va <= entry < va + filesz, "entry not file-backed RX")
    require(rw == (1, 6, 8192, 0x2001000, 0x2001000, 8, 4096, 4096), "RW segment must contain exactly 8 file bytes and 4088 BSS bytes")
    require(struct.unpack_from("<Q", data, 8192)[0] == 5207657929308652081, "wrong initialized marker")
    require(shsize == 64 and 0 < names < shnum and shoff >= 8200 and shoff + shnum * shsize <= len(data), "invalid section table")
    # ELF64 section header: name,type,flags,address,offset,size,link,info,alignment,entsize.
    sections = [struct.unpack_from("<II4QII2Q", data, shoff+i*shsize) for i in range(shnum)]
    name_off, name_len = sections[names][4:6]
    require(name_off + name_len <= len(data), "invalid section name table")
    strings = data[name_off:name_off+name_len]
    found = {}
    for i, section in enumerate(sections):
        start = section[0]
        require(start < len(strings), "invalid section name")
        end = strings.find(b"\0", start)
        require(end >= start, "unterminated section name")
        name = strings[start:end]
        if name in (b".data", b".bss"):
            require(name not in found, "duplicate data/BSS section")
            found[name] = (i, section)
    require(set(found) == {b".data", b".bss"}, "missing data/BSS section")
    _, d = found[b".data"]
    bss_index, b = found[b".bss"]
    require((d[1], d[3], d[4], d[5]) == (1, 0x2001000, 8192, 8), "invalid PROGBITS section")
    require((b[1], b[3], b[5]) == (8, 0x2001008, 4088), "BSS must be SHT_NOBITS")
    require((d[2] & 7) == 3 and (b[2] & 7) == 3, "data/BSS must be allocated writable non-executable")
    return shoff + bss_index*shsize

def reject(data, offset, fmt, value):
    corrupted = bytearray(data)
    struct.pack_into(fmt, corrupted, offset, value)
    try:
        validate(bytes(corrupted))
    except ValueError:
        return
    raise ValueError("negative ELF fixture unexpectedly accepted")

def main(path):
    data = Path(path).read_bytes()
    bss = validate(data)
    reject(data, 152, "<Q", 4096)  # file-backed BSS regression from LLD
    reject(data, 124, "<I", 7)     # writable and executable
    reject(data, 160, "<Q", 8)     # missing BSS memory
    reject(data, bss+4, "<I", 1)   # PROGBITS masquerading as BSS
    reject(data, 8192, "<Q", 0)   # wrong initialized marker
    print("PASS: exact RX/RW ELF layout, NOBITS BSS and five negative mutations")

if __name__ == "__main__":
    try:
        main(sys.argv[1])
    except (ValueError, OSError, struct.error, IndexError) as exc:
        sys.exit(f"ELF fixture rejected: {exc}")
