# Fixed application ABI. The kernel and user roots share supervisor code.
# GS+48 holds the saved kernel stack, +56 the PID, +72 the user RSP.
.section .text
.global bfs_program
bfs_program:
    mov $-1, %rax
    cmp $2, %rdi
    jb 9f
    pushfq
    cli
    push %rbx
    push %rbp
    push %r12
    push %r13
    push %r14
    push %r15
    mov %cr3, %rax
    push %rax
    mov %gs:80, %rax
    pushq 4(%rax)
    mov %rdi, %gs:56
    mov $1, %eax
    cpuid
    shr $24, %ebx
    mov %rbx, %gs:112
    # Preserve the CPU's previous EFER, STAR, LSTAR and FMASK.
    .irp msr,0xc0000080,0xc0000081,0xc0000082,0xc0000084
        mov $\msr, %ecx
        rdmsr
        push %rdx
        push %rax
    .endr
    mov $0xc0000081, %ecx
    mov $0x00330008, %edx
    xor %eax, %eax
    wrmsr
    mov $0xc0000082, %ecx
    lea process_call(%rip), %rax
    xor %edx, %edx
    wrmsr
    mov $0xc0000084, %ecx
    mov $0x47700, %eax
    wrmsr
    mov $0xc0000080, %ecx
    rdmsr
    or $1, %eax
    wrmsr
    movq $0, %gs:96
    movq $2, %gs:104
    cmpq $1, %gs:16
    jne 1f
    movq $514, %gs:104
1:  mov %rsp, %gs:48
    mov %gs:80, %rax
    mov %rsp, 4(%rax)
    and $1, %edi
    mov 0x23108(,%rdi,8), %rdi
    test %rdi, %rdi
    jz invalid_return
    mov %rdi, %cr3
    mov $0x3b, %ax
    mov %ax, %ds
    mov %ax, %es
    pushq $0x3b
    pushq $0x408000
    pushq %gs:104
    pushq $0x43
    pushq $0x400000
    .irp reg,eax,ebx,ecx,edx,edi,esi,ebp,r8d,r9d,r10d,r11d,r12d,r13d,r14d,r15d
        xor %\reg, %\reg
    .endr
    swapgs
    iretq
9:  ret

process_call:
    swapgs
    mov %rsp, %gs:72
    mov %gs:48, %rsp
    cmp $18, %rax
    je vm_page
    cmp $19, %rax
    je vm_page
    cmp $22, %rax
    je vm_auto
    cmp $23, %rax
    je vm_page
    cmp $10, %rax
    jb 2f
    cmp $17, %rax
    jbe vfs_call
2:
    cmp $8, %rax
    je message_io
    cmp $9, %rax
    je message_io
    cmp $20, %rax
    je message_io
    cmp $21, %rax
    je message_io
    cmp $5, %rax
    je current_cpu
    cmp $6, %rax
    je debug_write
    cmp $7, %rax
    je data_base
    cmp $4, %rax
    jne 1f
    mov %gs:96, %rax
    jmp process_return
1:  cmp $1, %rax
    je process_exit
    # Reserved legacy word IPC numbers 2 and 3 fall through to ENOSYS.
    test %rax, %rax
    jne unknown_call
    mov %gs:56, %rax
    jmp process_return
invalid_word:
    mov $-22, %rax
    jmp process_return
current_cpu:
    mov %gs:112, %rax
    jmp process_return
data_base:
    mov %cr3, %rax
    testb $1, 12304(%rax)
    jz bad_buffer
    mov $0x402000, %eax
    jmp process_return

# Private anonymous-page ABI: map(18) and unmap(19) accept exactly
# 0x403000 or 0x405000; 0x404000 is an unmapped guard page.
# Two pre-reserved backing pages per slot; no user physical address.
# map_any(22) takes a zero selector and returns the first vacant page.
# seal(23) irreversibly drops write permission until unmap/reallocation.
# Sealed pages stay user-readable and NX, but are denied as syscall buffers.
vm_auto:
    test %rdi, %rdi
    jne invalid_word
    jmp vm_address_ok
vm_page:
    cmp $0x403000, %rdi
    je vm_address_ok
    cmp $0x405000, %rdi
    jne invalid_word
vm_address_ok:
    push %r8
    push %r9
    push %r10
    push %rcx
    push %rdi
    mov %gs:56, %r11
    and $1, %r11d
    mov %r11, %r8
    shl $5, %r8
    mov 0x23000(%r8), %r9
    shl $1, %r9
    or %r11, %r9
    cmp %gs:56, %r9
    jne vm_invalid
    cmpq $2, 0x23008(%r8)
    jne vm_invalid
    mov %cr3, %r10
    cmp 0x23108(,%r11,8), %r10
    jne vm_invalid
    shl $12, %r11
    lea 0x3e0000(%r11), %r9
    cmp $22, %rax
    jne vm_select_address
    # Before choosing a vacancy, validate all occupied slots against the
    # exact process-owned backing; an unexpected mapping is not free space.
    movabs $0x8000000000000007, %r8
    or %r9, %r8
    mov 12312(%r10), %r11
    test %r11, %r11
    jz vm_auto_second
    and $-97, %r11
    or $2, %r11     # recognize RW and sealed RO only
    cmp %r8, %r11
    jne vm_invalid
vm_auto_second:
    add $8192, %r8
    mov 12328(%r10), %r11
    test %r11, %r11
    jz vm_auto_choose
    and $-97, %r11
    or $2, %r11     # recognize RW and sealed RO only
    cmp %r8, %r11
    jne vm_invalid
vm_auto_choose:
    mov $18, %eax
    mov $0x403000, %edi
    cmpq $0, 12312(%r10)
    je vm_select_address
    mov $0x405000, %edi
    cmpq $0, 12328(%r10)
    jne vm_full
vm_select_address:
    cmp $0x405000, %rdi
    jne vm_slot_ready
    add $8192, %r9
    add $16, %r10
vm_slot_ready:
    movabs $0x8000000000000007, %r8
    or %r9, %r8
    cmp $23, %rax
    je vm_seal
    cmp $18, %rax
    jne vm_unmap
    cmpq $0, 12312(%r10)
    jne vm_exists
    # Scrub through the supervisor identity mapping before publishing PTE.
    # Save the chosen VA separately from the original syscall selector.
    mov %rdi, %r11
    mov %r9, %rdi
    xor %eax, %eax
    mov $512, %ecx
    rep stosq
    mov %r8, 12312(%r10)
    mov %r11, %rax
    invlpg (%rax)
    jmp vm_done
vm_seal:
    mov 12312(%r10), %r11
    test %r11, %r11
    jz vm_missing
    and $-97, %r11
    or $2, %r11
    cmp %r8, %r11
    jne vm_invalid
    # Keep physical address, present/user/NX and hardware A/D bits.
    andq $-3, 12312(%r10)
    invlpg (%rdi)
    xor %eax, %eax
    jmp vm_done
vm_unmap:
    mov 12312(%r10), %rax
    test %rax, %rax
    jz vm_missing
    # Hardware may set A/D only; refuse to retire any unexpected mapping.
    and $-97, %rax
    or $2, %rax
    cmp %r8, %rax
    jne vm_invalid
    movq $0, 12312(%r10)
    invlpg (%rdi)
    mov %r9, %rdi
    xor %eax, %eax
    mov $512, %ecx
    rep stosq
    jmp vm_done
vm_full:
    mov $-28, %rax
    jmp vm_done
vm_exists:
    mov $-17, %rax
    jmp vm_done
vm_missing:
    mov $-2, %rax
    jmp vm_done
vm_invalid:
    mov $-5, %rax
vm_done:
    pop %rdi
    pop %rcx
    pop %r10
    pop %r9
    pop %r8
    jmp process_return

# A buffer must fit entirely inside one mapped private RW/NX page. Verify
# the active PID generation, CR3, exact backing and PTE (ignore hardware A/D).
# Never accept code, stack, guard, arbitrary physical aliases or cross-page
# ranges. Preserve every syscall input and the saved user return RIP.
check_buffer:
    push %r8
    push %r9
    push %r10
    mov %gs:56, %r9
    cmp $2, %r9
    jb buffer_bad
    and $1, %r9d
    mov %r9, %r10
    shl $5, %r10
    mov 0x23000(%r10), %r11
    shl $1, %r11
    or %r9, %r11
    cmp %gs:56, %r11
    jne buffer_bad
    cmpq $2, 0x23008(%r10)
    jne buffer_bad
    mov %cr3, %r8
    cmp 0x23108(,%r9,8), %r8
    jne buffer_bad
    cmp $0x402000, %rsi
    jb buffer_bad
    cmp $0x403000, %rsi
    jb buffer_data
    cmp $0x404000, %rsi
    jb buffer_first
    cmp $0x405000, %rsi
    jb buffer_bad
    cmp $0x406000, %rsi
    jae buffer_bad
    shl $12, %r9
    add $0x3e2000, %r9
    mov 12328(%r8), %r11
    mov $0x406000, %r10d
    jmp buffer_pte
buffer_first:
    shl $12, %r9
    add $0x3e0000, %r9
    mov 12312(%r8), %r11
    mov $0x404000, %r10d
    jmp buffer_pte
buffer_data:
    lea 20480(%r8), %r9
    mov 12304(%r8), %r11
    mov $0x403000, %r10d
buffer_pte:
    movabs $0x8000000000000007, %r8
    or %r9, %r8
    and $-97, %r11
    cmp %r8, %r11
    jne buffer_bad
    sub %rsi, %r10
    cmp %rdx, %r10
    jb buffer_bad
    pop %r10
    pop %r9
    pop %r8
    clc
    ret
buffer_bad:
    pop %r10
    pop %r9
    pop %r8
    stc
    ret
bad_buffer:
    mov $-14, %rax
    jmp process_return
debug_write:
    cmp $1, %rdi
    jne invalid_word
    call check_buffer
    jc bad_buffer
    xor %r11d, %r11d
1:  cmp %rdx, %r11
    je 2f
    mov (%rsi,%r11), %al
    outb %al, $0xe9
    inc %r11
    jmp 1b
2:  mov %rdx, %rax
    jmp process_return
unknown_call:
    mov $-38, %rax
process_return:
    cmp $0x400000, %rcx
    jb invalid_return
    cmp $0x401000, %rcx
    jae invalid_return
    cmpq $0x407000, %gs:72
    jb invalid_return
    cmpq $0x408000, %gs:72
    ja invalid_return
    mov %gs:104, %r11
    mov %gs:72, %rsp
    swapgs
    sysretq
# The exception stub verified the user CS and vector. On entry the GS
# bases still belong to the user context; recover the CPU-local kernel
# base before reading the saved dispatcher stack. Do not resume the fault.
process_fault:
    mov (%rsp), %rdi
    add $512, %rdi
    swapgs
    cmpq $2, %gs:56
    jb process_fault_invalid
    cmpq $0, %gs:48
    je process_fault_invalid
    mov %gs:48, %rsp
    cld
    jmp process_exit
process_fault_invalid:
    swapgs
    jmp fatal

invalid_return:
    mov $-1, %rdi
process_exit:
    .irp msr,0xc0000084,0xc0000082,0xc0000081,0xc0000080
        mov $\msr, %ecx
        pop %rax
        pop %rdx
        wrmsr
    .endr
    mov %gs:80, %rax
    popq 4(%rax)
    pop %rax
    mov %rax, %cr3
    mov $16, %ax
    mov %ax, %ds
    mov %ax, %es
    mov %ax, %ss
    mov %rdi, %rax
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbp
    pop %rbx
    popfq
    ret
#include "messages.S"
#include "vfs.S"

