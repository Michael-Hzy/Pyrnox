org 0x7E00
bits 16

stage2_start:
	
    ; 刚进来立刻打印 'X'，证明执行了最新代码
    mov ah, 0x0E
    mov al, 'X'
    int 0x10
    mov al, 13
    int 0x10
    mov al, 10
    int 0x10

    ; 【关键修复 1】重新设置安全的栈
    xor ax, ax
    mov ss, ax
    mov sp, 0x7C00

    ; 【关键修复 2】保证 DS 指向 0
    mov ds, ax

    ; 打印测试信息
    mov si, msg_stage2
    call print_string

    ; 停在这里
    jmp $

print_string:
    mov ah, 0x0E
.next:
    lodsb
    or al, al
    jz .done
    int 0x10
    jmp .next
.done:
    ret

; 先用短字符串测试，成功了再换回你的图案
msg_stage2 db "Hello from Stage 2!", 13, 10, 0

; 填充到 512 字节
times 512-($-$$) db 0