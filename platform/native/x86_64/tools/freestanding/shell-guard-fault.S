# Diagnostic user program: a read of private broker state must fault.
# If access unexpectedly succeeds, return 99; no external data or I/O.
.section .text.entry,"ax"
.global _start
_start:
    mov 0x2a800, %rax
    mov $99, %edi
    mov $1, %eax
    syscall
    ud2
.section .note.GNU-stack,"",@progbits
