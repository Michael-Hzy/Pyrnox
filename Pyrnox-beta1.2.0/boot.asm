org 0x7c00
bits 16

start:
    ; 初始化段寄存器和栈
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00

    ; 打印加载提示
    mov si, msg_loading
    call print_string

    ; 用 int 13h 读取软盘第 2 扇区到 0x7E00
    mov ah, 0x02        ; BIOS 读扇区功能
    mov al, 4          ; 读 4 个扇区
    mov ch, 0           ; 柱面 0
    mov cl, 2           ; 起始扇区号 2（第 2 扇区）
    mov dh, 0           ; 磁头 0
    mov dl, 0           ; 驱动器 0（软盘 A:）
    mov bx, 0x7E00      ; ES:BX = 0x0000:0x7E00
    int 0x13
    jc disk_error       ; 如果进位标志置位，说明读取出错

    ; 跳转到第二阶段前，故意打印一个字符 'OK' 确认读取成功
    mov ah, 0x0E
    mov al, 'O'
    int 0x10
    mov al, 'K'
    int 0x10
    mov al, 13
    int 0x10
    mov al, 10
    int 0x10

    ; 跳转到第二阶段
    jmp 0x0000:0x7E00

disk_error:
    mov si, msg_error
    call print_string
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

msg_loading db "Loading stage 2...", 13, 10, 0
msg_error   db "Disk read error!", 13, 10, 0

times 510-($-$$) db 0
dw 0xaa55