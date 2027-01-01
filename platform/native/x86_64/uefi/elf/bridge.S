# Experimental x64 UEFI application boundary. Microsoft x64 ABI.
# Fixed LoaderData stack and separate allocated ELF LoaderCode and LoaderData pages.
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
    cmpl $240, 12(%r13)
    jb failed
    mov 56(%r13), %r14              # GetMemoryMap
    mov 232(%r13), %r15             # ExitBootServices
    test %r14, %r14
    jz failed
    test %r15, %r15
    jz failed
    # Reserve the post-exit stack before obtaining the final map.
    # AllocatePages(AllocateAnyPages, EfiLoaderData, 4, &stack_base).
    mov 40(%r13), %rax
    test %rax, %rax
    jz failed
    xor %ecx, %ecx
    mov $2, %edx
    mov $4, %r8d
    lea stack_base(%rip), %r9
    call *%rax
    test %rax, %rax
    jnz failed
    mov stack_base(%rip), %rdi
    test %rdi, %rdi
    jz failed
    test $4095, %rdi
    jnz failed
    movabs $4503599627354112, %rax
    cmp %rax, %rdi
    ja failed
    # Clear all four owned pages before publishing the map.
    xor %eax, %eax
    mov $2048, %ecx
    rep stosq
    mov stack_base(%rip), %rax
    movabs $0x48454d4f5354414b, %rcx
    mov %rcx, (%rax)                  # diagnostic canary, not a guard page
    # Validate the embedded ELF64 header and the exact RX and RW PT_LOAD pair.
    lea kernel_elf(%rip), %rsi
    lea kernel_elf_end(%rip), %r11
    sub %rsi, %r11
    cmp $8200, %r11
    jb failed
    cmpl $0x464c457f, (%rsi)
    jne failed
    cmpw $0x0102, 4(%rsi)
    jne failed
    cmpb $1, 6(%rsi)
    jne failed
    cmpw $2, 16(%rsi)
    jne failed
    cmpw $62, 18(%rsi)
    jne failed
    cmpl $1, 20(%rsi)
    jne failed
    cmpq $64, 32(%rsi)
    jne failed
    cmpw $64, 52(%rsi)
    jne failed
    cmpw $56, 54(%rsi)
    jne failed
    cmpw $2, 56(%rsi)
    jne failed
    cmpl $1, 64(%rsi)
    jne failed
    cmpl $5, 68(%rsi)
    jne failed
    cmpq $4096, 72(%rsi)
    jne failed
    cmpq $33554432, 80(%rsi)
    jne failed
    cmpq $33554432, 88(%rsi)
    jne failed
    cmpq $4096, 112(%rsi)
    jne failed
    # The second PHDR is a disjoint RW page with eight file-backed bytes
    # and 4088 BSS bytes. Reject unexpected layout before allocation.
    cmpl $1, 120(%rsi)
    jne failed
    cmpl $6, 124(%rsi)
    jne failed
    cmpq $8192, 128(%rsi)
    jne failed
    cmpq $33558528, 136(%rsi)
    jne failed
    cmpq $33558528, 144(%rsi)
    jne failed
    cmpq $8, 152(%rsi)
    jne failed
    cmpq $4096, 160(%rsi)
    jne failed
    cmpq $4096, 168(%rsi)
    jne failed
    mov 96(%rsi), %rax
    test %rax, %rax
    jz failed
    cmp $4096, %rax
    ja failed
    cmp %rax, 104(%rsi)
    jb failed
    cmpq $4096, 104(%rsi)
    ja failed
    cmp $4096, %r11
    jb failed
    sub $4096, %r11
    cmp %rax, %r11
    jb failed
    mov 24(%rsi), %rcx
    cmp $33554432, %rcx
    jb failed
    sub $33554432, %rcx
    cmp %rax, %rcx
    jae failed
    mov 24(%rsi), %rax
    mov %rax, kernel_entry(%rip)
    # AllocateAddress / EfiLoaderCode, exact one-page destination.
    movq $33554432, kernel_base(%rip)
    mov 40(%r13), %rax
    mov $2, %ecx
    mov $1, %edx
    mov $1, %r8d
    lea kernel_base(%rip), %r9
    call *%rax
    test %rax, %rax
    jnz failed
    cmpq $33554432, kernel_base(%rip)
    jne failed
    mov kernel_base(%rip), %rdi
    xor %eax, %eax
    mov $512, %ecx
    rep stosq
    lea kernel_elf(%rip), %rsi
    mov 96(%rsi), %rcx
    add $4096, %rsi
    mov kernel_base(%rip), %rdi
    rep movsb
    # EfiLoaderData independently reserves the adjacent RW page.
    movq $33558528, kernel_data_base(%rip)
    mov 40(%r13), %rax
    mov $2, %ecx
    mov $2, %edx
    mov $1, %r8d
    lea kernel_data_base(%rip), %r9
    call *%rax
    test %rax, %rax
    jnz failed
    cmpq $33558528, kernel_data_base(%rip)
    jne failed
    # Poison the page, then explicitly clear it to prove BSS initialization.
    mov kernel_data_base(%rip), %rdi
    mov $-1, %rax
    mov $512, %ecx
    rep stosq
    mov kernel_data_base(%rip), %rdi
    xor %eax, %eax
    mov $512, %ecx
    rep stosq
    lea kernel_elf(%rip), %rsi
    add $8192, %rsi
    mov kernel_data_base(%rip), %rdi
    mov $8, %ecx
    rep movsb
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
    mov stack_base(%rip), %rsp
    add $16384, %rsp
    and $-16, %rsp
    sub $32, %rsp
    call blood_entry
    cmp $85, %al
    jne failed
    mov stack_base(%rip), %rax
    movabs $0x48454d4f5354414b, %rcx
    cmp %rcx, (%rax)
    jne failed
    # This ELF entry uses the SysV ABI; no parameters, no red zone.
    # The aligned private stack is still live; firmware is already gone.
    call *kernel_entry(%rip)
    cmp $75, %al
    jne failed
    mov $69, %al
    outb %al, $0xe9
    mov $76, %al
    outb %al, $0xe9
    mov $70, %al
    outb %al, $0xe9
    mov $75, %al
    outb %al, $0xe9
halt:
    cli
1:  hlt
    jmp 1b

.globl hemo_efi_stack_base
hemo_efi_stack_base:
    mov stack_base(%rip), %rax
    ret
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

.section .data
.balign 8
# Keep a real base relocation and verify that firmware applied it.
image_anchor:
    .quad efi_main

.balign 8
kernel_elf:
    .incbin "kernel.elf"
kernel_elf_end:

.section .bss
.balign 8
kernel_base:
    .space 8
kernel_entry:
    .space 8
kernel_data_base:
    .space 8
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
.balign 8
stack_base:
    .space 8
