.8086
.model small
.stack 1024
.data
inputbuf db 80,0,80 dup (?)
yearmsg db 'Year (1900-2099): $'
monthmsg db 'Month (1-12): $'
badmsg db 'Invalid date',13,10,'$'
public yr, mon
yr dw ?
mon dw ?
monthdays db 31,28,31,30,31,30,31,31,30,31,30,31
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
entryseg segment para public 'CODE'
assume cs:entryseg
start:
 mov ax,@data
 mov ds,ax
 lea dx,yearmsg
 call far ptr ask
 jc invalid
 cmp ax,1900
 jb invalid
 cmp ax,2099
 ja invalid
 mov yr,ax
 lea dx,monthmsg
 call far ptr ask
 jc invalid
 cmp ax,1
 jb invalid
 cmp ax,12
 ja invalid
 mov mon,ax
 call far ptr month_info
 ; Stack passes the first weekday. AX passes the month length.
 push dx
 call far ptr render_month
 add sp,2
 mov ax,4c00h
 int 21h
invalid:
 lea dx,badmsg
 mov ah,9
 int 21h
 mov ax,4c01h
 int 21h

entryseg ends
calseg segment para public 'CODE'
assume cs:calseg
emit_string macro
 mov ah,9
 int 21h
endm
; DS holds the shared date. Return AX=days, DX=weekday (Sunday=0).
month_info proc far
 mov ax,yr
 sub ax,1900
 ; 365 modulo 7 is 1. Keep the count small on 8086.
 mov si,ax
 ; Completed leap years are 1904, 1908, ..., strictly before yr.
 mov ax,yr
 sub ax,1901
 js month_first
 mov cl,2
 shr ax,cl
 add si,ax
month_first:
 inc si
 xor bx,bx
month_next:
 xor ax,ax
 mov al,monthdays[bx]
 cmp bx,1
 jne days_ready
 mov dx,yr
 cmp dx,1900
 je days_ready
 test dl,3
 jnz days_ready
 inc ax
days_ready:
 inc bx
 cmp bx,mon
 je weekday
 add si,ax
 jmp short month_next
weekday:
 push ax
 mov ax,si
 xor dx,dx
 mov bx,7
 div bx
 pop ax
 ret
month_info endp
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
ask proc far
 mov ah,9
 int 21h
 call readnum
 ret
ask endp
include input.inc
calseg ends
end start
