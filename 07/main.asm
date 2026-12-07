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
entryseg segment para public 'CODE'
assume cs:entryseg
extrn month_info:far, render_month:far
start:
 mov ax,@data
 mov ds,ax
 lea dx,yearmsg
 call ask
 jc invalid
 cmp ax,1900
 jb invalid
 cmp ax,2099
 ja invalid
 mov yr,ax
 lea dx,monthmsg
 call ask
 jc invalid
 cmp ax,1
 jb invalid
 cmp ax,12
 ja invalid
 mov mon,ax
 call month_info
 ; Stack passes the first weekday. AX passes the month length.
 push dx
 call render_month
 add sp,2
 mov ax,4c00h
 int 21h
invalid:
 lea dx,badmsg
 mov ah,9
 int 21h
 mov ax,4c01h
 int 21h

ask proc near
 mov ah,9
 int 21h
 call readnum
 ret
ask endp
include io.inc
include input.inc
entryseg ends
end start
