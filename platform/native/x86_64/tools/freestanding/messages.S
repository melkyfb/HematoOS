# Two SPSC inboxes at 0x24000 and 0x24400. Head and tail are monotonic
# 64-bit counters. Only the peer publishes tail, only the owner advances head.
# Each 128-byte slot stores length, up to 64 payload bytes, and sender PID at +72.
# A nonzero argument binds the send/receive to an exact generation-tagged peer.
message_io:
    call check_buffer
    jc bad_buffer
    push %r8
    push %r9
    push %r10
    push %rdi
    push %rsi
    push %rcx
    mov %gs:56, %r8
    and $1, %r8d
    cmp $9, %rax
    je receive_message
    test %rdx, %rdx
    jz message_size
    cmp $64, %rdx
    ja message_size
    xor $1, %r8d
    mov %r8, %r9
    shl $5, %r9
    test %rdi, %rdi
    jz 1f                         # legacy trusted fixture ABI
    mov 0x23000(%r9), %rax
    shl $1, %rax
    or %r8, %rax
    cmp %rdi, %rax
    jne message_missing
1:  mov 0x23008(%r9), %rax
    dec %rax
    cmp $1, %rax
    ja message_missing
    shl $10, %r8
    add $0x24000, %r8
    mov 8(%r8), %r9
    mov %r9, %rax
    sub (%r8), %rax
    cmp $4, %rax
    jae message_again
    mov %r9, %r10
    and $3, %r10d
    shl $7, %r10
    lea 16(%r8,%r10), %rdi
    mov %rdx, (%rdi)
    mov %gs:56, %rax
    mov %rax, 72(%rdi)
    add $8, %rdi
    mov %rdx, %rcx
    rep movsb
    # Normal cacheable x86 stores publish the payload before the tail.
    inc %r9
    mov %r9, 8(%r8)
    mov %rdx, %rax
    jmp message_done
receive_message:
    shl $10, %r8
    add $0x24000, %r8
    mov (%r8), %r9
    mov 8(%r8), %rax
    sub %r9, %rax
    jz message_again
    cmp $4, %rax
    ja message_size
    mov %r9, %r10
    and $3, %r10d
    shl $7, %r10
    lea 16(%r8,%r10), %r10
    mov (%r10), %rax
    test %rax, %rax
    jz message_size
    cmp $64, %rax
    ja message_size
    test %rdi, %rdi
    jz 2f
    cmp 72(%r10), %rdi
    jne message_missing
2:  cmp %rax, %rdx
    jb message_size
    mov %rsi, %rdi
    mov %r10, %rsi
    mov %rax, %rcx
    add $8, %rsi
    rep movsb
    # Clear length, payload and sender before publishing the consumed slot.
    mov %r10, %rdi
    mov $16, %ecx
    push %rax
    xor %eax, %eax
    rep stosq
    pop %rax
    inc %r9
    mov %r9, (%r8)
    jmp message_done
message_size:
    mov $-90, %rax
    jmp message_done
message_missing:
    mov $-3, %rax
    jmp message_done
message_again:
    mov $-11, %rax
message_done:
    pop %rcx
    pop %rsi
    pop %rdi
    pop %r10
    pop %r9
    pop %r8
    jmp process_return
