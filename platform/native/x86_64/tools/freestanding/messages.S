# Two SPSC inboxes at 0x24000 and 0x24400. Head and tail are monotonic
# 64-bit counters. Only the peer publishes tail, only the owner advances head.
# Each 128-byte slot stores length, up to 64 payload bytes, and sender PID at +72.
# The caller needs a supervisor-owned grant for the exact peer and direction.
# Peer PID is a selector, not an authorization; zero is never accepted.
message_io:
    call check_buffer
    jc bad_buffer
    push %r8
    push %r9
    push %r10
    push %rdi
    push %rsi
    push %rcx
    # Syscalls 20 and 21 are bounded wait variants. Keep the normalized
    # direction on the private kernel stack; R11 is syscall-clobbered.
    xor %r11d, %r11d
    cmp $20, %rax
    jb message_begin
    sub $12, %rax
    mov $8192, %r11d
message_begin:
    push %rax
message_retry:
    mov (%rsp), %rax
    mov %gs:56, %r8
    and $1, %r8d
    cmp $9, %rax
    je receive_cap
    test %rdx, %rdx
    jz message_size
    cmp $64, %rdx
    ja message_size
    mov $1, %r9d
    jmp check_mailbox_cap
receive_cap:
    mov $2, %r9d
check_mailbox_cap:
    mov %r8, %r10
    shl $5, %r10
    add $0x23040, %r10
    test %r9, 16(%r10)
    jz message_denied
    mov %gs:56, %r9
    cmp %r9, (%r10)
    jne message_denied
    test %rdi, %rdi
    jz message_denied
    cmp %rdi, 8(%r10)
    jne message_missing
    cmp $9, %rax
    je receive_message
    xor $1, %r8d
    mov %r8, %r9
    shl $5, %r9
    mov 0x23000(%r9), %rax
    shl $1, %rax
    or %r8, %rax
    cmp %rdi, %rax
    jne message_missing
    mov 0x23008(%r9), %rax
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
    cmp 72(%r10), %rdi
    jne message_missing
    cmp %rax, %rdx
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
message_denied:
    mov $-13, %rax
    jmp message_done
message_size:
    mov $-90, %rax
    jmp message_done
message_missing:
    mov $-3, %rax
    jmp message_done
message_again:
    # Recheck the full grant/endpoint and occupancy on each retry. A bounded
    # CPU-local pause never changes queue state and cannot wait indefinitely.
    test %r11d, %r11d
    jz message_timeout
    dec %r11d
    pause
    jmp message_retry
message_timeout:
    mov $-11, %rax
message_done:
    add $8, %rsp
    pop %rcx
    pop %rsi
    pop %rdi
    pop %r10
    pop %r9
    pop %r8
    jmp process_return
