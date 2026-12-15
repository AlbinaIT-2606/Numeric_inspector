%include "io64.inc"

section .data
    byte_value      db 0x2A
    word_value      dw 0x1234
    dword_value     dd 0x12345678
    qword_value     dq 0x1122334455667788
    first_number    dq 125
    second_number   dq 8
    signed_number   dq -37
    MULTIPLIER      equ 3

    txt_byte        db "Byte value: ", 0
    txt_word        db "Word value: ", 0
    txt_dword       db "Dword value: ", 0
    txt_sum         db "Sum (125 + 8): ", 0
    txt_diff        db "Difference (125 - 8): ", 0
    txt_prod        db "Product (125 * 8): ", 0
    txt_quot        db "Quotient (125 / 8): ", 0
    txt_rem         db "Remainder (125 mod 8): ", 0
    txt_scaled      db "second_number * MULTIPLIER: ", 0
    txt_signed      db "Signed sum (8 + -37): ", 0

section .bss
    sum_result          resq 1
    diff_result         resq 1
    product_result      resq 1
    quotient_result     resq 1
    remainder_result    resq 1
    scaled_result       resq 1
    signed_result       resq 1

section .text
global main

main:
    mov rbp, rsp                       

    ;Part B, Task 1
    PRINT_STRING txt_byte
    movzx rax, byte [byte_value]    
    PRINT_DEC 8, rax
    NEWLINE

    PRINT_STRING txt_word
    movzx rax, word [word_value]        
    PRINT_DEC 8, rax
    NEWLINE

    PRINT_STRING txt_dword
    mov eax, [dword_value]              
    PRINT_DEC 8, rax
    NEWLINE

    ;Part C

    ; Addition
    mov rax, [first_number]
    add rax, [second_number]
    mov [sum_result], rax
    PRINT_STRING txt_sum
    mov rax, [sum_result]
    PRINT_DEC 8, rax
    NEWLINE

    ; Subtraction
    mov rax, [first_number]
    sub rax, [second_number]
    mov [diff_result], rax
    PRINT_STRING txt_diff
    mov rax, [diff_result]
    PRINT_DEC 8, rax
    NEWLINE

    ; Multiplication
    mov rax, [first_number]
    imul rax, [second_number]
    mov [product_result], rax
    PRINT_STRING txt_prod
    mov rax, [product_result]
    PRINT_DEC 8, rax
    NEWLINE

    ; Unsigned division
    mov rax, [first_number]             
    xor edx, edx                        
    mov rbx, [second_number]            
    div rbx                             
    mov [quotient_result], rax
    mov [remainder_result], rdx

    PRINT_STRING txt_quot
    mov rax, [quotient_result]
    PRINT_DEC 8, rax
    NEWLINE

    PRINT_STRING txt_rem
    mov rax, [remainder_result]
    PRINT_DEC 8, rax
    NEWLINE

    ; Constant use
    mov rax, [second_number]
    imul rax, rax, MULTIPLIER
    mov [scaled_result], rax
    PRINT_STRING txt_scaled
    mov rax, [scaled_result]
    PRINT_DEC 8, rax
    NEWLINE

    ; Signed operationъ
    mov rax, [signed_number]            
    add rax, [second_number]           
    mov [signed_result], rax
    PRINT_STRING txt_signed
    mov rax, [signed_result]
    PRINT_DEC 8, rax
    NEWLINE

    xor eax, eax                   
    ret