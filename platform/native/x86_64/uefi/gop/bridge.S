# Experimental x64 UEFI application boundary. Microsoft x64 ABI.
# Bounded GOP fixture. Locates firmware GOP before exit; no firmware writes after exit.
# Only for disposable QEMU/OVMF guests; never install on a real EFI partition.
.section .text
.globl efi_main
efi_main:
    # 32-byte home area plus stack argument, align RSP at each call.
    sub $40, %rsp
    cld
    mov %rcx, %r12
    test %r12, %r12
    jz failed
    test %rdx, %rdx
    jz failed
    lea efi_main(%rip), %rax
    cmp %rax, image_anchor(%rip)
    jne failed
    movabs $0x5453595320494249, %rax
    cmp %rax, (%rdx)
    jne failed
    cmpl $104, 12(%rdx)
    jb failed
    mov 96(%rdx), %r13              # EFI_SYSTEM_TABLE.BootServices
    test %r13, %r13
    jz failed
    movabs $0x56524553544f4f42, %rax
    cmp %rax, (%r13)
    jne failed
    cmpl $328, 12(%r13)
    jb failed
    mov 56(%r13), %r14              # GetMemoryMap
    mov 232(%r13), %r15             # ExitBootServices
    test %r14, %r14
    jz failed
    test %r15, %r15
    jz failed
    # LocateProtocol(&EFI_GRAPHICS_OUTPUT_PROTOCOL_GUID, NULL, &gop_protocol).
    mov 320(%r13), %rax
    test %rax, %rax
    jz failed
    lea gop_guid(%rip), %rcx
    xor %edx, %edx
    lea gop_protocol(%rip), %r8
    call *%rax
    test %rax, %rax
    jnz failed
    mov gop_protocol(%rip), %rax
    test %rax, %rax
    jz failed
    mov 24(%rax), %rax                # GOP.Mode
    test %rax, %rax
    jz failed
    cmpq $36, 16(%rax)               # SizeOfInfo
    jb failed
    mov 8(%rax), %r10                # Mode.Info
    test %r10, %r10
    jz failed
    mov 24(%rax), %r11               # FrameBufferBase
    mov %r11, gop_meta(%rip)
    mov 4(%r10), %r11d
    mov %r11, gop_meta+8(%rip)        # Width
    mov 8(%r10), %r11d
    mov %r11, gop_meta+16(%rip)       # Height
    mov 32(%r10), %r11d
    mov %r11, gop_meta+24(%rip)       # PixelsPerScanLine
    mov 32(%rax), %r11
    mov %r11, gop_meta+32(%rip)       # FrameBufferSize
    mov 12(%r10), %r11d
    mov %r11, gop_meta+40(%rip)       # PixelFormat
    mov $3, %ebx
retry_map:
    movq $65536, map_bytes(%rip)
    movq $0, descriptor_stride(%rip)
    movl $0, descriptor_version(%rip)
    lea map_bytes(%rip), %rcx
    lea map_buffer(%rip), %rdx
    lea map_key(%rip), %r8
    lea descriptor_stride(%rip), %r9
    lea descriptor_version(%rip), %rax
    mov %rax, 32(%rsp)
    call *%r14
    test %rax, %rax
    jnz failed
    # Blood validates the live map shape; it makes no firmware calls.
    call blood_entry
    cmp $85, %al
    jne failed
    mov %r12, %rcx
    mov map_key(%rip), %rdx
    call *%r15
    test %rax, %rax
    jz exited
    movabs $0x8000000000000002, %rcx # EFI_INVALID_PARAMETER
    cmp %rcx, %rax
    jne failed
    dec %ebx
    jnz retry_map
failed:
    mov $33, %al
    outb %al, $0xe9
    jmp halt
exited:
    # No firmware call is allowed here. Use a private loader-owned stack.
    cli
    cld
    lea post_stack_end(%rip), %rsp
    and $-16, %rsp
    sub $32, %rsp
    movq $1, gop_meta+48(%rip)
    call blood_entry
    cmp $85, %al
    jne failed
    mov $71, %al
    outb %al, $0xe9
    mov $79, %al
    outb %al, $0xe9
    mov $80, %al
    outb %al, $0xe9
    mov $83, %al
    outb %al, $0xe9
halt:
    cli
1:  hlt
    jmp 1b

.globl hemo_efi_map_bytes
hemo_efi_map_bytes:
    mov map_bytes(%rip), %rax
    ret
.globl hemo_efi_descriptor_stride
hemo_efi_descriptor_stride:
    mov descriptor_stride(%rip), %rax
    ret
.globl hemo_efi_descriptor_version
hemo_efi_descriptor_version:
    mov descriptor_version(%rip), %eax
    ret

# Read one scalar from the image-owned map, never a firmware pointer.
# RCX = index, RDX = selector. Validate bounds independently of Blood.
.globl hemo_efi_descriptor_word
hemo_efi_descriptor_word:
    cmp $4096, %rcx
    jae descriptor_bad
    cmp $3, %rdx
    ja descriptor_bad
    mov descriptor_stride(%rip), %r9
    cmp $40, %r9
    jb descriptor_bad
    cmp $65536, %r9
    ja descriptor_bad
    test $7, %r9
    jnz descriptor_bad
    mov map_bytes(%rip), %r8
    cmp $65536, %r8
    ja descriptor_bad
    imul %r9, %rcx
    lea 40(%rcx), %r10
    cmp %r8, %r10
    ja descriptor_bad
    lea map_buffer(%rip), %rax
    add %rcx, %rax
    test %rdx, %rdx
    jz descriptor_type
    cmp $1, %rdx
    je descriptor_physical
    cmp $2, %rdx
    je descriptor_pages
    mov 32(%rax), %rax
    ret
descriptor_pages:
    mov 24(%rax), %rax
    ret
descriptor_physical:
    mov 8(%rax), %rax
    ret
descriptor_type:
    mov (%rax), %eax
    ret
descriptor_bad:
    mov $-1, %rax
    ret

# A narrow scalar metadata accessor, no GOP pointers.
.globl hemo_efi_gop_word
hemo_efi_gop_word:
    cmp $6, %rcx
    ja descriptor_bad
    lea gop_meta(%rip), %rax
    mov (%rax,%rcx,8), %rax
    ret

# RCX = validated byte offset, EDX = pixel (zero reserved byte).
# Independently reject pre-exit, padding, incomplete and out-of-range writes.
# Read back the exact 32-bit pixel through the existing OVMF mapping.
.globl hemo_efi_gop_paint
hemo_efi_gop_paint:
    cmpq $1, gop_meta+48(%rip)
    jne paint_bad
    cmpq $1, gop_meta+40(%rip)
    ja paint_bad
    cmp $0xffffff, %rdx
    ja paint_bad
    test $3, %rcx
    jnz paint_bad
    mov gop_meta+32(%rip), %rax
    cmp $4, %rax
    jb paint_bad
    sub $4, %rax
    cmp %rax, %rcx
    ja paint_bad
    mov gop_meta+24(%rip), %r8
    test %r8, %r8
    jz paint_bad
    mov %rdx, %r10
    mov %rcx, %r11
    mov %rcx, %rax
    shr $2, %rax
    xor %edx, %edx
    div %r8
    cmp gop_meta+16(%rip), %rax
    jae paint_bad
    cmp gop_meta+8(%rip), %rdx
    jae paint_bad
    mov gop_meta(%rip), %rax
    test %rax, %rax
    jz paint_bad
    add %r11, %rax
    jc paint_bad
    mov %r10d, (%rax)
    mfence
    cmp %r10d, (%rax)
    jne paint_bad
    mov $1, %eax
    ret
paint_bad:
    xor %eax, %eax
    ret

# Narrow, phase-gated i8042 access for the isolated QEMU fixture.
# Selector 0 = status/command (0x64), 1 = data (0x60).
.globl hemo_efi_ps2_read
hemo_efi_ps2_read:
    cmpq $1, gop_meta+48(%rip)
    jne ps2_read_bad
    xor %eax, %eax
    cmp $0, %rcx
    je ps2_status
    cmp $1, %rcx
    jne ps2_read_bad
    inb $0x60, %al
    ret
ps2_status:
    inb $0x64, %al
    ret
ps2_read_bad:
    mov $256, %eax
    ret

.globl hemo_efi_ps2_write
hemo_efi_ps2_write:
    cmpq $1, gop_meta+48(%rip)
    jne paint_bad
    cmp $255, %rdx
    ja paint_bad
    inb $0x64, %al
    test $2, %al
    jnz paint_bad
    mov %dl, %al
    cmp $0, %rcx
    je ps2_command
    cmp $1, %rcx
    jne paint_bad
    outb %al, $0x60
    jmp ps2_written
ps2_command:
    # Controller setup allowlist. No reset or arbitrary port operations.
    cmp $0xad, %al
    je ps2_command_ok
    cmp $0xa7, %al
    je ps2_command_ok
    cmp $0x20, %al
    je ps2_command_ok
    cmp $0x60, %al
    je ps2_command_ok
    cmp $0xa8, %al
    je ps2_command_ok
    cmp $0xd4, %al
    je ps2_command_ok
    cmp $0xae, %al
    jne paint_bad
ps2_command_ok:
    outb %al, $0x64
ps2_written:
    mov $1, %eax
    ret

# QEMU diagnostic readback 234 opts into the interactive demo; default 233
# retains deterministic smoke. This reads only the fixed debug port.
.globl hemo_efi_demo_mode
hemo_efi_demo_mode:
    cmpq $1, gop_meta+48(%rip)
    jne paint_bad
    xor %eax, %eax
    inb $0xe9, %al
    cmp $234, %al
    sete %al
    movzbl %al, %eax
    ret

.globl hemo_efi_marker
hemo_efi_marker:
    cmpq $1, gop_meta+48(%rip)
    jne paint_bad
    cmp $65, %rcx
    jb paint_bad
    cmp $90, %rcx
    ja paint_bad
    mov %cl, %al
    outb %al, $0xe9
    mov $1, %eax
    ret

.section .data
.balign 8
gop_guid:
    .long 0x9042a9de
    .short 0x23dc, 0x4a38
    .byte 0x96,0xfb,0x7a,0xde,0xd0,0x80,0x51,0x6a
.balign 8
# Keep a real base relocation and verify that firmware applied it.
image_anchor:
    .quad efi_main

.section .bss
.balign 8
gop_protocol:
    .space 8
gop_meta:
    .space 56
map_bytes:
    .space 8
map_key:
    .space 8
descriptor_stride:
    .space 8
descriptor_version:
    .space 4
.balign 16
map_buffer:
    .space 65536
.balign 16
post_stack:
    .space 16384
post_stack_end:
