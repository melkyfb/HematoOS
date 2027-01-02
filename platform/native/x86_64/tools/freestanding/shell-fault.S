# Synthetic test application: a read from the unmapped private kernel heap
# must terminate only this process. If the read ever succeeds, exit 99
# (the smoke test treats that as failure). No external I/O or user data.
.section .text.entry,"ax"
.global _start
_start:
    mov 0x600010, %rax
    mov $99, %edi
    mov $1, %eax
    syscall
    ud2
.section .note.GNU-stack,"",@progbits
