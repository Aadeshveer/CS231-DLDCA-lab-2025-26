section .data
    buffer  db 20 dup(0)     ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num     resq 1     ; 64-bit integer

section .text
    global _start ; essentially just means start here


_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; START OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Take in number as input from user
    ; You can do this using read(0, input_buffer, size) syscall, syscall number for read is 0
    ; Make sure your input buffer is stored in rsi :)
    mov rax, 0
    mov rdi, 0
    mov rsi, input_buf
    mov rdx, 20
    syscall
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; The below code simply converts input string to a number, don't worry about it
    mov rsi, input_buf  ; rsi points to buffer
    xor rax, rax        ; accumulator = 0

.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10           ; check for newline
    je .done1
    sub rcx, '0'          ; convert ASCII to digit
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1

.done1:
    ; Now RAX contains the number entered

    ; Implement following C code:
    ; int a = 0;
    ; int b = 1;
    ; for (int i=0; i < n; i++) {
    ;     int c = a + b;
    ;     a = b;
    ;     b = c;
    ; }
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; START OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov r8, 0 ; int a=0
    mov r9, 1 ; int b=1
    mov r10, 0 ; int i=0
.forBegin:
    cmp r10, rax ; i<n
    jge .forEnd ; end loop if i>=n

    mov r11, r8 ; int c = a
    add r11, r9 ; c = c + b (c=a+b)
    mov r8, r9 ; a = b
    mov r9, r11 ; b = c
    inc r10 ; b ++
    jmp .forBegin ; back to top
.forEnd:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Print the result
    ; C code is:
    ; i = 19
    ; while (a > 0) {
    ;   buff[i] = a % 10 + '0'; Note you must access only the lower 8 bits of your register storing a here :) for example, for r8, lower 8 bits are stored in dl
    ;   a /= 10;
    ;   i--;
    ; }
    ; write(1, buff + i + 1, 19 - i); 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; START OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; from previous calculation only r8 is required
    mov r9, 19 ; i=0
    mov r11, buffer ; int* buff = buffer(array)
    mov r10, 10 ; constant for div
.whileBegin:
    cmp r8, 0 ; a>0
    jle .whileEnd ; end loop if a<=0

    mov rax, r8 ; rax = a
    xor rdx, rdx ; clear rdx for division
    idiv r10 ; rax = a//10, rdx = a%10
    add rdx, '0' ; rdx = a%10 + '0'
    mov [r9 + r11], dl ; buff[i] = a%10 + '0'
    mov r8, rax ; a = a//10
    dec r9 ; i --
    jmp .whileBegin
.whileEnd:
    mov rax, 1
    mov rdi, 1
    mov rsi, buffer
    add rsi, r9
    inc rsi
    mov rdx, 19
    sub rdx, r9
    syscall
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov rax, 60              ; syscall: exit
    xor rdi, rdi             ; exit code 0
    syscall
