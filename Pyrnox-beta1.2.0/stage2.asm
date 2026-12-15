org 0x7E00
bits 16

; =========================================
; 16 位实模式入口
; =========================================
stage2_start:
    ; 初始化段寄存器（用 cs 对齐 ds，保证 lodsb 能读到字符串）
    push cs
    pop ds
    xor ax, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    ; 打印欢迎图案
    mov si, msg_hello
    call print_string_16

    ; 打印第二阶段消息
    mov si, msg_stage2
    call print_string_16

    ; 打印切换到保护模式的提示
    mov si, msg_real
    call print_string_16

    ; =====================================
    ; 切换到 32 位保护模式
    ; =====================================
    cli                     ; 关中断
    lgdt [gdt_descriptor]   ; 加载 GDT

    ; 打开 A20 地址线
    in al, 0x92
    or al, 2
    out 0x92, al

    ; 设置 CR0 的 PE 位
    mov eax, cr0
    or eax, 0x1
    mov cr0, eax

    ; 远跳转进入 32 位代码段（0x08 是代码段选择子）
    jmp 0x08:protected_mode_start

; =========================================
; 16 位实模式函数
; =========================================
print_string_16:
    mov ah, 0x0E
.next:
    lodsb
    or al, al
    jz .done
    int 0x10
    jmp .next
.done:
    ret

; =========================================
; 字符串数据
; =========================================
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

msg_real   db "Switching to 32-bit Protected Mode...", 13, 10, 0

; =========================================
; GDT 配置
; =========================================
gdt_start:
    dq 0x0000000000000000          ; 空描述符
gdt_code:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10011010b                   ; Present, Ring0, Code, Exec/Read
    db 11001111b                   ; 4KB 粒度, 32 位
    db 0x00
gdt_data:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10010010b                   ; Present, Ring0, Data, Read/Write
    db 11001111b
    db 0x00
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; =========================================
; 32 位保护模式代码
; =========================================
bits 32
protected_mode_start:
    ; 初始化 32 位数据段寄存器
    mov ax, 0x10                   ; 数据段选择子
    mov ds, ax
    mov ss, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    ; 设置 32 位栈
    mov esp, 0x90000

    ; 向显存 0xB8000 写入彩色字符
    mov esi, msg_32
    mov edi, 0xB8000
    mov ah, 0x0F                   ; 黑底白字

.print_loop:
    lodsb
    test al, al
    jz .hang
    mov [edi], al
    mov [edi + 1], ah
    add edi, 2
    jmp .print_loop

.hang:
    jmp $

msg_32 db "Success! You are now in 32-bit Protected Mode!", 0

; 填充到 2048 字节（注意：8 个扇区 = 4096 字节，你只读了 4 个扇区 = 2048 字节）
times 2048-($-$$) db 0