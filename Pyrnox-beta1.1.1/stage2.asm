org 0x7E00
bits 16

stage2_start:
    ; 【彻底修复】让数据段和代码段对齐，解决 lodsb 找不到字符串的问题
    push cs
    pop ds

    ; 打印欢迎图案
    mov si, msg_hello
    call print_string

    ; 打印第二阶段消息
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

; 确保多行 db 连续，且只在最后有 0 结束符
msg_hello db "  __        __   _                            _ ", 13, 10
                    db "  \ \      / /__| | ___ ___  _ __ ___   ___  | |", 13, 10
                   db "   \ \ /\ / / _ \ |/ __/ _ \| '_ ` _ \ / _ \ | |", 13, 10
                   db "    \ V  V /  __/ | (_| (_) | | | | | |  __/ |_|", 13, 10
                   db "     \_/\_/ \___|_|\___\___/|_| |_| |_|\___| (_)", 13, 10
                   db "                                              ", 13, 10
                   db "   __  __  __   __    ___   ___               ", 13, 10
                   db "  |  \/  | \ \ / /   / _ \ / __|              ", 13, 10
                   db "  | |\/| |  \ V /   | (_) |\__ \              ", 13, 10
                   db "  |_|  |_|   / /     \___/ |___/              ", 13, 10, 0   
msg_stage2 db "Stage 2 running! Hello from sector 2.", 13, 10, 0

; 填充到 2048 字节，务必放在最后
times 2048-($-$$) db 0