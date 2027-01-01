# Independent SysV scalar boundary, limited to the ELF's own data page.
.section .text
.globl hemo_kernel_data_word
hemo_kernel_data_word:
    cmp $512, %rdi
    jae 1f
    lea payload_data(%rip), %rax
    mov (%rax,%rdi,8), %rax
    ret
1:  mov $-1, %rax
    ret
.globl hemo_kernel_data_tail
hemo_kernel_data_tail:
    mov %rdi, payload_data+4088(%rip)
    mov payload_data+4088(%rip), %rax
    ret

.section .data
.balign 8
payload_data:
    .quad 5207657929308652081
.section .bss
    .space 4088
.section .note.GNU-stack,"",@progbits
