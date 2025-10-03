section .data
    shifted_disk db "Shifted disk "
    from_str db " from "
    to_str db " to "
    a_rod db 'A'
    b_rod db 'B'
    c_rod db 'C'
    newline db 10
    shifted_len equ 13
    from_len equ 6
    to_len equ 4
    buffer db 100 dup(0) ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num resq 1         ; 64-bit integer

section .text
    global printNum
    global hanoi
    global _start 
    global printFromAndTo

printNum:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print an arbitary number stored in rax

.savingCallerReg:
    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11

.startingFunction:
    mov r12, buffer
    mov r13, 99 ; i=99 
    mov r15, 10 ; setting constant
.whileBegin:
    cmp rax, 0 ; if(n==0) break
    je .whileEnd

    xor rdx, rdx ; clearing rdx  for division
    idiv r15 ; divide rax by 10, rax/=10, rdx = n%10
    add rdx, '0' ; convert to ascii
    mov [r12 + r13], dl ; move the one byte to buffer
    dec r13
    jmp .whileBegin
.whileEnd:
    add r12, r13 ; moving pointer to begining of number
    inc r12 ; off set of 1
    mov r14, 99
    sub r14, r13 ; length
    mov rax, 1
    mov rdi, 1
    mov rsi, r12
    mov rdx, r14
    syscall

.loadingCallerReg:
    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi
.end:
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

printFromAndTo:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print " from " *rax " to " *rdi
.savingCallerReg:
    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11
    
.startingFunction:
    mov r12, rdi
    mov r13, rax

    mov rax, 1
    mov rdi, 1
    mov rsi, from_str
    mov rdx, from_len
    syscall

    mov rsi, r13
    mov rax, 1
    mov rdi, 1
    mov rdx, 1
    syscall

    mov rax, 1
    mov rdi, 1
    mov rsi, to_str
    mov rdx, to_len
    syscall

    mov rsi, r12
    mov rax, 1
    mov rdi, 1
    mov rdx, 1
    syscall

    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall

.loadingCallerReg:
    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi
.end:
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
hanoi:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; C code for function
;;;; void hanoi(int n, char from, char to, char aux) {
;;;;     if (n == 1) {
;;;;         printf("Shifted disk 1 from %c to %c\n", from, to);
;;;;         return;
;;;;     }
;;;;     hanoi(n - 1, from, aux, to);
;;;;     printf("Shifted disk %d from %c to %c\n", n, from, to);
;;;;     hanoi(n - 1, aux, to, from);
;;;; }

.savingCallerReg:
    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11

.startingFunction:
    cmp rdi, 1 ; if(n==1)
    je .printLine2

.hanoi1:
    ; saving input registers
    push rdi
    push rsi
    push rdx
    push rcx

    ; calling first hanoi
    dec rdi
    mov rsi, rsi
    mov r12, rdx
    mov rdx, rcx
    mov rcx, r12
    call hanoi

    pop rcx
    pop rdx
    pop rsi
    pop rdi

    jmp .printLine1

.hanoi2:
    push rdi
    push rsi
    push rdx
    push rcx

    dec rdi
    mov rdx, rdx
    mov r12, rcx
    mov rcx, rsi
    mov rsi, r12
    call hanoi

    pop rcx
    pop rdx
    pop rsi
    pop rdi

    jmp .loadingCallerReg

.printLine1:
    ; printing "shifted disk"
    push rdi
    push rsi
    push rdx
    push rcx

    mov rax, 1
    mov rdi, 1
    mov rsi, shifted_disk
    mov rdx, shifted_len
    syscall

    pop rcx
    pop rdx
    pop rsi
    pop rdi

.savingCalleeReg1:
    push rbp
    push rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
.printNumCall1:
    mov rax, rdi
    call printNum

.printFromAndToCall1:
    push rdi
    mov rax, rsi
    mov rdi, rdx
    call printFromAndTo
    pop rdi
.loadingCalleeReg1:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rsp
    pop rbp
.endPrintLine1:
    jmp .hanoi2

.printLine2:
    ; printing "shifted disk"
    push rdi
    push rsi
    push rdx
    push rcx

    mov rax, 1
    mov rdi, 1
    mov rsi, shifted_disk
    mov rdx, shifted_len
    syscall

    pop rcx
    pop rdx
    pop rsi
    pop rdi

.savingCalleeReg2:
    push rbp
    push rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
.printNumCall2:
    mov rax, rdi
    call printNum

.printFromAndToCall2:
    push rdi
    mov rax, rsi
    mov rdi, rdx
    call printFromAndTo
    pop rdi
.loadingCalleeReg2:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rsp
    pop rbp

.loadingCallerReg:
    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi
.end:
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to take in number as input, then call hanoi(num, 'A','B','C')
    mov rax, 0
    mov rdi, 0
    mov rsi, input_buf
    mov rdx, 20
    syscall

    xor rax, rax
.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10 ; if new line end
    je .done1
    sub rcx, '0' ; convert from ascii
    imul rax, rax, 10 ; x = 10*x
    add rax, rcx ; x = 10*x + a
    inc rsi ; i ++
    jmp .convert1
.done1:

    mov rdi, rax
    mov rsi, a_rod
    mov rdx, b_rod
    mov rcx, c_rod

.savingCalleeReg:
    push rbp
    push rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
.hanoiCall:
    call hanoi
.loadingCalleeReg:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rsp
    pop rbp
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall
