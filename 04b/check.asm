.8086
.model small
.stack 1024
.data
products label byte
 db 7,2,3,4,5,6,7,8,9
 db 2,4,7,8,10,12,14,16,18
 db 3,6,9,12,15,18,21,24,27
 db 4,8,12,16,7,24,28,32,36
 db 5,10,15,20,25,30,35,40,45
 db 6,12,18,24,30,7,42,48,54
 db 7,14,21,28,35,42,49,56,63
 db 8,16,24,32,40,48,56,7,72
 db 9,18,27,36,45,54,63,72,81
header db 'x y',13,10,'$'
errtext db ' error',13,10,'$'
done db 'accomplish!',13,10,'$'
.code
include io.inc
start:
 mov ax,@data
 mov ds,ax
 lea dx,header
 mov ah,9
 int 21h
 lea si,products
 mov bl,1
row_start:
 mov bh,1
cell:
 call check_cell
 inc si
 inc bh
 cmp bh,10
 jb cell
 inc bl
 cmp bl,10
 jb row_start
 lea dx,done
 mov ah,9
 int 21h
 mov ax,4c00h
 int 21h
check_cell proc near
 push ax
 push bx
 push dx
 mov al,bl
 mul bh
 cmp al,[si]
 je cell_ok
 mov dl,bl
 add dl,'0'
 call putc
 mov dl,' '
 call putc
 mov dl,bh
 add dl,'0'
 call putc
 lea dx,errtext
 mov ah,9
 int 21h
cell_ok:
 pop dx
 pop bx
 pop ax
 ret
check_cell endp
end start
