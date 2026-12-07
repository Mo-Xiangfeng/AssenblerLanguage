.8086
.model small
.stack 1024
.data

.code
include io.inc
start:
 mov ax,@data
 mov ds,ax
 mov bl,9
row_start:
 mov bh,1
cell:
 call show_cell
 inc bh
 cmp bh,bl
 jbe cell
 call newline
 dec bl
 jnz row_start
 mov ax,4c00h
 int 21h
show_cell proc near
 push ax
 push bx
 push dx
 mov dl,bl
 add dl,'0'
 call putc
 mov dl,'*'
 call putc
 mov dl,bh
 add dl,'0'
 call putc
 mov dl,'='
 call putc
 mov al,bl
 mul bh
 call print16
 mov dl,' '
 call putc
 pop dx
 pop bx
 pop ax
 ret
show_cell endp
end start
