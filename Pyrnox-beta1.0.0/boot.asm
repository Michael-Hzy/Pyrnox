org 07c00h              ; 告诉编译器代码将被加载到 0x7c00
    mov ax, cs
    mov ds, ax
    mov es, ax
    call DispStr        ; 调用显示字符串例程
    jmp $               ; 无限循环，停在这里

DispStr:
    mov ax, BootMessage
    mov bp, ax          ; ES:BP = 字符串地址
    mov cx, 8           ; CX = 字符串长度
    mov ax, 01301h      ; AH=13h, AL=01h (BIOS 显示字符串功能)
    mov bx, 000ch       ; 页号0，黑底红字
    mov dl, 0
    int 10h             ; 调用 BIOS 视频中断
    ret

BootMessage: db "Hello OS"
times 510-($-$$) db 0   ; 填充剩余空间，确保总大小为 512 字节
dw 0xaa55               ; 引导扇区结束标志（BIOS 以此识别可启动设备）
