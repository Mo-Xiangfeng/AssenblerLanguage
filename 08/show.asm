.8086
.model small
table segment para public 'TABLE'
extrn records:byte
table ends
.code
public show_table
show_table proc far
 mov ax,table
 mov es,ax
 mov di,offset records
 mov cx,21
show_row:
 xor bx,bx
show_year:
 mov dl,es:[di+bx]
 call putc
 inc bx
 cmp bx,4
 jb show_year
 call gap
 mov ax,es:[di+5]
 mov dx,es:[di+7]
 call print32
 call gap
 mov ax,es:[di+10]
 call print16
 call gap
 mov ax,es:[di+13]
 call print16
 call newline
 add di,16
 loop show_row
 ret
show_table endp

gap proc near
 mov dl,9
 call putc
 ret
gap endp
include io.inc
end
