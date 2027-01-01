# Experimental x64 UEFI application boundary. Microsoft x64 ABI.
# One fixed-size LoaderData allocation and a dynamically populated table of up to eight 64-frame extents.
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
    movq $1, phase(%rip)
    call blood_entry
    cmp $85, %al
    jne failed
    mov stack_base(%rip), %rax
    movabs $0x48454d4f5354414b, %rcx
    cmp %rcx, (%rax)
    jne failed
    mov $80, %al
    outb %al, $0xe9
    mov $77, %al
    outb %al, $0xe9
    mov $77, %al
    outb %al, $0xe9
    mov $56, %al
    outb %al, $0xe9
    mov $88, %al
    outb %al, $0xe9
halt:
    cli
1:  hlt
    jmp 1b

# Blood validates up to eight nonoverlapping, uniquely conventional extents.
# Each table entry has its own bitmap. Registration is post-exit only.
.globl hemo_efi_phase
hemo_efi_phase:
    mov phase(%rip), %rax
    ret

.globl hemo_efi_pool
hemo_efi_pool:
    cmpq $1, phase(%rip)
    jne frame_bad
    cmp $4194304, %rcx
    jb frame_bad
    cmp $133955584, %rcx
    ja frame_bad
    test $262143, %rcx
    jnz frame_bad
    mov pool_count(%rip), %r8
    cmp $8, %r8
    jae frame_bad
    lea pool_bases(%rip), %r9
    xor %eax, %eax
register_scan:
    cmp %r8, %rax
    jae register_new
    cmp (%r9,%rax,8), %rcx
    je frame_bad
    inc %rax
    jmp register_scan
register_new:
    mov %rcx, (%r9,%r8,8)
    incq pool_count(%rip)
    mov $1, %eax
    ret

# Scalar read-only query over the registered table. Zero means invalid base
# or no free frames; callers query base first. Never publish an MMIO pointer.
.globl hemo_efi_pool_base
hemo_efi_pool_base:
    cmpq $1, phase(%rip)
    jne frame_bad
    cmp pool_count(%rip), %rcx
    jae frame_bad
    lea pool_bases(%rip), %rax
    mov (%rax,%rcx,8), %rax
    ret

.globl hemo_efi_pool_free
hemo_efi_pool_free:
    cmpq $1, phase(%rip)
    jne frame_bad
    cmp pool_count(%rip), %rcx
    jae frame_bad
    lea owned_masks(%rip), %rax
    mov (%rax,%rcx,8), %rax
    not %rax
    ret

# RCX page -> R10 address and R9 one-bit slot. No arbitrary pointers.
.macro owned_slot bad
    cmpq $1, phase(%rip)
    jne \bad
    mov %rcx, %r10
    lea pool_bases(%rip), %r8
    xor %eax, %eax
owned_scan\@:
    cmp pool_count(%rip), %rax
    jae \bad
    mov %r10, %rcx
    sub (%r8,%rax,8), %rcx
    jb owned_next\@
    cmp $262144, %rcx
    jb owned_found\@
owned_next\@:
    inc %rax
    jmp owned_scan\@
owned_found\@:
    lea owned_masks(%rip), %r11
    lea (%r11,%rax,8), %r11
    test $4095, %rcx
    jnz \bad
    shr $12, %rcx
    mov $1, %r9
    shl %cl, %r9
.endm

.globl hemo_efi_claim
hemo_efi_claim:
    owned_slot frame_bad
    test %r9, (%r11)
    jnz frame_bad
    # Reserve before touching RAM; a failed scrub leaves the slot pinned.
    or %r9, (%r11)
    movabs $0x48454d4f504d4d38, %rax
    mov %rax, (%r10)
    mov %rax, 4088(%r10)
    mfence
    cmp %rax, (%r10)
    jne frame_bad
    cmp %rax, 4088(%r10)
    jne frame_bad
    push %rdi
    mov %r10, %rdi
    xor %eax, %eax
    mov $512, %ecx
    rep stosq
    mfence
    mov %r10, %rdi
    mov $512, %ecx
    repe scasq
    jne scrub_bad
    jmp scrub_ok

.globl hemo_efi_release
hemo_efi_release:
    owned_slot frame_bad
    test %r9, (%r11)
    jz frame_bad
    push %rdi
    mov %r10, %rdi
    xor %eax, %eax
    mov $512, %ecx
    rep stosq
    mfence
    mov %r10, %rdi
    mov $512, %ecx
    repe scasq
    jne scrub_bad
    not %r9
    and %r9, (%r11)
scrub_ok:
    pop %rdi
    mov $1, %eax
    ret
scrub_bad:
    pop %rdi
frame_bad:
    xor %eax, %eax
    ret

.globl hemo_efi_mark
hemo_efi_mark:
    owned_slot frame_bad
    test %r9, (%r11)
    jz frame_bad
    mov %rdx, (%r10)
    mov $1, %eax
    ret

.globl hemo_efi_word
hemo_efi_word:
    owned_slot word_bad
    test %r9, (%r11)
    jz word_bad
    mov (%r10), %rax
    ret
word_bad:
    mov $-1, %rax
    ret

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

.section .bss
.balign 8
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
phase:
    .space 8
pool_count:
    .space 8
pool_bases:
    .space 64
owned_masks:
    .space 64
