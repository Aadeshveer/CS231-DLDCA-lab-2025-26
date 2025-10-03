section .data

complex1:
    complex1_name db 'a'
    complex1_pad  db 7 dup(0)  
    complex1_real dq 1.0
    complex1_img  dq 2.5

complex2:
    complex2_name db 'b'
    complex2_pad  db 7 dup(0)  
    complex2_real dq 3.5
    complex2_img  dq 4.0

polar_complx:
    polar_complx_name db 'c'
    polar_complx_pad db 7 dup(0)
    polar_complx_mag dq 10.0
    polar_complx_ang dq 0.0001

fmt db "%s => %f %f", 10, 0     ;
label_polar2rect db "Testing polars to rectangular",0
label_exp db "Testing exp",0
label_sin db "Testing sin",0
label_cos db "Testing cos",0

;;;;;;;;;;;;;
six dq 6.0
two dq 2.0
one dq 1.0
twentyFour dq 24.0
oneTwenty dq 120.0
sevenTwenty dq 720.0
fiftyForty dq 5040.0
temp dq 0.0
;;;;;;;;;;;;;

temp_cmplx:
    temp_name db 'r'
    temp_pad  db 7 dup(0)
    temp_real dq 0.0
    temp_img  dq 0.0

section .text
    default rel
    extern print_cmplx,print_float
    global main

main:
    push rbp
    
    ; --- Test: Polar to Rectangular ---
    lea rdi, [polar_complx]         ; pointer to input polar struct
    lea rsi, [temp_cmplx]     ; pointer to output rect struct
    
    call polars_to_rect

    lea rdi, [label_polar2rect]
    lea rsi, [temp_cmplx]
    call print_cmplx          ; should show converted rectangular form

    ; --- Test: exp ---
    movups xmm0, [two]
    mov rdi, 0x6

    call exp

    movups [temp],xmm0 
    lea rdi, [label_exp]
    lea rsi , [temp]
    call print_float

    ; --- Test: sin ---
    movups xmm0, [two]

    call sin

    movups [temp],xmm0 
    lea rdi, [label_sin]
    lea rsi , [temp]
    call print_float

    ; --- Test: cos ---
    movups xmm0, [two]
    call cos

    movups [temp],xmm0 
    lea rdi, [label_cos]
    lea rsi , [temp]
    call print_float

    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; FILL FUNCTIONS BELOW ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
polars_to_rect:
    ; rdi has polar
    movq xmm0, qword [rdi + 8]      ; mag
    movq xmm1, qword [rdi + 16]     ; theta
    
    sub rsp, 8 ; maintain alignment
    
    sub rsp, 16
    movsd [rsp], xmm0
    sub rsp, 16
    movsd [rsp], xmm1

    movsd xmm0, xmm1
    call cos

    movsd xmm2, xmm0
    movsd xmm1, [rsp]
    add rsp, 16
    movsd xmm0, [rsp]
    add rsp, 16
    mulsd xmm2, xmm0

    movq [rsi+8], xmm2

    sub rsp, 16
    movsd [rsp], xmm0
    sub rsp, 16
    movsd [rsp], xmm1

    movsd xmm0, xmm1
    call sin

    movsd xmm2, xmm0
    movsd xmm1, [rsp]
    add rsp, 16
    movsd xmm0, [rsp]
    add rsp, 16
    mulsd xmm0, xmm2

    add rsp, 8

    movq [rsi+16], xmm0
    
    ret

;-------------------------------------------------
exp:
    ; takes base in xmm0, power in rdi, we process in xmm1 and return to xmm0
    movsd xmm1, xmm0
    cmp rdi, 1
    jg exp_loop
    movsd xmm0, xmm1
    ret
exp_loop:
    dec rdi
    mulsd xmm1, xmm0
    cmp rdi, 1
    jg exp_loop
    movsd xmm0, xmm1
    ret
;-------------------------------------------------
sin:
    ; takes input in xmm0 in rad
    movsd xmm1, xmm0

    sub rsp, 8              ; for 16-byte alignment

    sub rsp, 16             ; push xmm0 as theta
    movsd [rsp], xmm0      ;
    sub rsp, 16             ; push xmm1 as operating val
    movsd [rsp], xmm1      ;
    mov rdi, 3              ; rdi = power
    call exp                ; call exp(xmm0, rdi)
    divsd xmm0, [six]       ; divide theta^n by fact(n)
    movsd xmm1, [rsp]      ; pop xmm1
    add rsp, 16             ;
    subsd xmm1, xmm0        ; eval xmm1
    movsd xmm0, [rsp]      ; pop xmm0 for next operation
    add rsp, 16             ;

    sub rsp, 16             ; push xmm0 as theta
    movsd [rsp], xmm0      ;
    sub rsp, 16             ; push xmm1 as operating val
    movsd [rsp], xmm1      ;
    mov rdi, 5              ; rdi = power
    call exp                ; call exp(xmm0, rdi)
    divsd xmm0, [oneTwenty] ; divide theta^n by fact(n)
    movsd xmm1, [rsp]      ; pop xmm1
    add rsp, 16             ;
    addsd xmm1, xmm0        ; eval xmm1
    movsd xmm0, [rsp]      ; pop xmm0 for next operation
    add rsp, 16             ;

    sub rsp, 16             ; push xmm0 as theta
    movsd [rsp], xmm0      ;
    sub rsp, 16             ; push xmm1 as operating val
    movsd [rsp], xmm1      ;
    mov rdi, 7              ; rdi = power
    call exp                ; call exp(xmm0, rdi)
    divsd xmm0, [fiftyForty]; divide theta^n by fact(n)
    movsd xmm1, [rsp]      ; pop xmm1
    add rsp, 16             ;
    subsd xmm1, xmm0        ; eval xmm1
    movsd xmm0, [rsp]      ; pop xmm0 for next operation
    add rsp, 16             ;

    ; sub
    add rsp, 8              ; for 16-byte alignment
    movsd xmm0, xmm1
    ret

cos:
    ; takes input in xmm0 in rad
    movsd xmm1, [one]

    sub rsp, 8              ; for 16-byte alignment

    sub rsp, 16             ; push xmm0 as theta
    movsd [rsp], xmm0      ;
    sub rsp, 16             ; push xmm1 as operating val
    movsd [rsp], xmm1      ;
    mov rdi, 2              ; rdi = power
    call exp                ; call exp(xmm0, rdi)
    divsd xmm0, [two]       ; divide theta^n by fact(n)
    movsd xmm1, [rsp]      ; pop xmm1
    add rsp, 16             ;
    subsd xmm1, xmm0        ; eval xmm1
    movsd xmm0, [rsp]      ; pop xmm0 for next operation
    add rsp, 16             ;

    sub rsp, 16             ; push xmm0 as theta
    movsd [rsp], xmm0      ;
    sub rsp, 16             ; push xmm1 as operating val
    movsd [rsp], xmm1      ;
    mov rdi, 4              ; rdi = power
    call exp                ; call exp(xmm0, rdi)
    divsd xmm0, [twentyFour]; divide theta^n by fact(n)
    movsd xmm1, [rsp]      ; pop xmm1
    add rsp, 16             ;
    addsd xmm1, xmm0        ; eval xmm1
    movsd xmm0, [rsp]      ; pop xmm0 for next operation
    add rsp, 16             ;

    sub rsp, 16             ; push xmm0 as theta
    movsd [rsp], xmm0      ;
    sub rsp, 16             ; push xmm1 as operating val
    movsd [rsp], xmm1      ;
    mov rdi, 6              ; rdi = power
    call exp                ; call exp(xmm0, rdi)
    divsd xmm0,[sevenTwenty]; divide theta^n by fact(n)
    movsd xmm1, [rsp]      ; pop xmm1
    add rsp, 16             ;
    subsd xmm1, xmm0        ; eval xmm1
    movsd xmm0, [rsp]      ; pop xmm0 for next operation
    add rsp, 16             ;

    ; sub
    add rsp, 8              ; for 16-byte alignment
    movsd xmm0, xmm1
    ret
;-------------------------------------------------
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CODE ENDS HERE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
