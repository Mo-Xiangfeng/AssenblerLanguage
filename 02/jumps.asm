.8086
.model small
.stack 1024
.data

.code
include io.inc
start:
 mov ax,@data
 mov ds,ax
 mov bl,'a'
 mov cx,2
row_start:
 push cx
 mov cx,13
letter:
 mov dl,bl
 call putc
 inc bl
 cmp cx,1
 je next_letter
 mov dl,' '
 call putc
next_letter:
 dec cx
 jnz letter
 call newline
 pop cx
 dec cx
 jnz row_start
 mov ax,4c00h
 int 21h

end start
