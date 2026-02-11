    ;; copyGem.asm
    ;; Asher D.Mckoyy
    ;; 2026-10-02
    section .data
    fileReadPath db "/path/to/large/file/src",0		; edit path to source file
    fileWritePath db "/path/to/large/file/dest",0	; edit path to destination file
    section .bss
    buffer resb 8192            ;8Kb buffer
    section .text
    global _start
_start:
    ;; open source file for reading
    mov rax, 2                  ; syscall to open
    mov rdi, fileReadPath       ; file path to open
    xor rsi, rsi                ; flags 0 = (O_RDONLY)
    xor rdx, rdx                ; mode not needed for reading
    syscall                     ; run syscall

    cmp rax, 0                  ; check if file opened without errors
    jl error_exit               ; if negative, error occured
    mov r12, rax                ; save read fd in r12
    
    ;; open desitination file for writing
    mov rax, 2                  ;syscall to open
    mov rdi, fileWritePath      ;file path to open
    mov rsi, 0x241              ; O_WRONLY | O_CREAT | O_TRUNC (577 decimal)
    mov rdx, 0644o              ; file permissions (rw-r--r--)
    syscall

    cmp rax, 0                  ; check if file opened without errors
    jl error_exit               ; if negative, error occured
    mov r13, rax                ; save read fd in r12

read_loop:
    ;; read from source file
    xor rax, rax                ; syscall to read
    mov rdi, r12                ; fd to source file
    mov rsi, buffer             ; buffer to read into
    mov rdx, 8192               ; size of buffer
    syscall

    cmp rax, 0                  ; check if file was read from without errors
    jle close_files             ; if negative, error occured
    mov r14, rax                ; number of bytes read

    ;; write to destination file
    mov rax, 1                  ; syscall to write
    mov rdi, r13                ; fd to write to
    mov rsi, buffer             ; buffer containing write data
    mov rdx, r14                ; number of bytes to write
    syscall

    cmp rax, 0                  ; check if file was written to without errors
    jle close_files

    jmp read_loop
    
close_files:
    ; close read file
    mov rax, 3                  ; sys_close
    mov rdi, r12                ; read fd
    syscall
    
    ; close write file
    mov rax, 3                  ; sys_close
    mov rdi, r13                ; write fd
    syscall
    
    ; exit successfully
    mov rax, 60                 ; sys_exit
    xor rdi, rdi                ; exit code 0
    
error_exit:
    mov rax, 60                 ; sys_exit
    mov rdi, 1                  ; exit code 1 (error)
    syscall
