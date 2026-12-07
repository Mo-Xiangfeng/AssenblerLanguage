.8086
.model small
.stack 1024
.data
oldoff dw ?
oldseg dw ?
normal db '100 + 23 = $'
overmsg db '32767 + 1: $'
warning db 'signed overflow',13,10,'$'
.code
include io.inc
start:
 mov ax,@data
 mov ds,ax
 mov ax,3504h
 int 21h
 mov oldoff,bx
 mov oldseg,es
 push ds
 push cs
 pop ds
 mov dx,offset overflow_isr
 mov ax,2504h
 int 21h
 pop ds

 lea dx,normal
 mov ah,9
 int 21h
 mov ax,100
 add ax,23
 into
 call print16
 call newline

 lea dx,overmsg
 mov ah,9
 int 21h
 mov byte ptr cs:overflowed,0
 mov ax,7fffh
 add ax,1
 into
 cmp byte ptr cs:overflowed,1
 jne restore
 lea dx,warning
 mov ah,9
 int 21h
restore:
 mov dx,oldoff
 mov bx,oldseg
 push ds
 mov ds,bx
 mov ax,2504h
 int 21h
 pop ds
 cmp byte ptr cs:overflowed,1
 je passed
 mov ax,4c01h
 int 21h
passed:
 mov ax,4c00h
 int 21h
overflowed db 0
overflow_isr proc far
 mov byte ptr cs:overflowed,1
 iret
overflow_isr endp
end start
