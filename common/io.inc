; DL = character. Preserve AX and flags.
putc proc near
 pushf
 push ax
 mov ah,2
 int 21h
 pop ax
 popf
 ret
putc endp

newline proc near
 push dx
 mov dl,13
 call putc
 mov dl,10
 call putc
 pop dx
 ret
newline endp

; Print unsigned DX:AX, preserving general registers.
print32 proc near
 push ax
 push bx
 push cx
 push dx
 push si
 mov bx,10
 xor cx,cx
p32_div:
 mov si,ax
 mov ax,dx
 xor dx,dx
 div bx
 xchg ax,si
 div bx
 push dx
 inc cx
 mov dx,si
 or si,ax
 jnz p32_div
p32_emit:
 pop dx
 add dl,'0'
 call putc
 loop p32_emit
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret
print32 endp

print16 proc near
 push dx
 xor dx,dx
 call print32
 pop dx
 ret
print16 endp
