.8086
.model small
.data
extrn yr:word, mon:word
names dw offset nam0,offset nam1,offset nam2,offset nam3,offset nam4,offset nam5,offset nam6,offset nam7,offset nam8,offset nam9,offset nam10,offset nam11
nam0 db 'January',13,10,'$'
nam1 db 'February',13,10,'$'
nam2 db 'March',13,10,'$'
nam3 db 'April',13,10,'$'
nam4 db 'May',13,10,'$'
nam5 db 'June',13,10,'$'
nam6 db 'July',13,10,'$'
nam7 db 'August',13,10,'$'
nam8 db 'September',13,10,'$'
nam9 db 'October',13,10,'$'
nam10 db 'November',13,10,'$'
nam11 db 'December',13,10,'$'
week db 'Su Mo Tu We Th Fr Sa',13,10,'$'
viewseg segment para public 'CODE'
assume cs:viewseg
public render_month
emit_string macro
 mov ah,9
 int 21h
endm
render_month proc far
 push bp
 mov bp,sp
 mov di,ax
 mov si,ss:[bp+6]
 mov ax,yr
 call print16
 mov dl,' '
 call putc
 mov bx,mon
 dec bx
 shl bx,1
 mov dx,names[bx]
 emit_string
 lea dx,week
 emit_string
 mov cx,si
 jcxz begin_days
indent:
 mov dl,' '
 call putc
 call putc
 call putc
 loop indent
begin_days:
 mov bx,1
day_next:
 cmp bx,10
 jae day_number
 mov dl,' '
 call putc
day_number:
 mov ax,bx
 call print16
 inc si
 cmp si,7
 jne day_space
 call newline
 xor si,si
 jmp short day_advance
day_space:
 mov dl,' '
 call putc
day_advance:
 inc bx
 cmp bx,di
 jbe day_next
 or si,si
 jz end_render
 call newline
end_render:
 pop bp
 ret
render_month endp
include io.inc
viewseg ends
end
