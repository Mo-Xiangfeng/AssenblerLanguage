.8086
.model small
.data
extrn yr:word, mon:word
monthdays db 31,28,31,30,31,30,31,31,30,31,30,31
mathseg segment para public 'CODE'
assume cs:mathseg
public month_info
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
mathseg ends
end
