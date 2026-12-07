.8086
.model small
.stack 1024
.data
inputbuf db 80,0,80 dup (?)
nums dw 0,0,0,0,0,0,1,0,0,0,0,0,594 dup (0)
prompt db 'n (1-100): $'
badmsg db 'Invalid input',13,10,'$'
.code
include io.inc
start:
 mov ax,@data
 mov ds,ax
 lea dx,prompt
 mov ah,9
 int 21h
 call readnum
 jc invalid
 cmp ax,1
 jb invalid
 cmp ax,100
 ja invalid
 call fib
 add si,10
 mov cx,6
skip_zero:
 mov ax,[si]
 or ax,ax
 jnz leading
 sub si,2
 loop skip_zero
leading:
 call print16
 dec cx
 jcxz success
next_group:
 sub si,2
 mov ax,[si]
 mov bx,1000
digit:
 xor dx,dx
 div bx
 push dx
 mov dl,al
 add dl,'0'
 call putc
 mov ax,bx
 xor dx,dx
 mov bx,10
 div bx
 mov bx,ax
 pop ax
 or bx,bx
 jnz digit
 loop next_group
success:
 call newline
 jmp short done
invalid:
 lea dx,badmsg
 mov ah,9
 int 21h
 mov ax,4c01h
 int 21h
done:
 mov ax,4c00h
 int 21h
include input.inc

; AX = n. Return DS:SI pointing to six little-endian base-10000 limbs.
fib proc near
 cmp ax,1
 jbe fib_address
 push ax
 dec ax
 call fib
 pop ax
 ; The first descent fills both previous entries in order.
 push ax
 call fib_address_proc
 lea di,[si-12]
 lea bx,[si-24]
 mov cx,6
 xor dx,dx
fib_add:
 mov ax,[di]
 add ax,[bx]
 add ax,dx
 xor dx,dx
 cmp ax,10000
 jb fib_store
 sub ax,10000
 inc dx
fib_store:
 mov [si],ax
 add si,2
 add di,2
 add bx,2
 loop fib_add
 pop ax
fib_address:
 call fib_address_proc
 ret
fib endp

fib_address_proc proc near
 mov bx,12
 mul bx
 lea si,nums
 add si,ax
 ret
fib_address_proc endp
end start
