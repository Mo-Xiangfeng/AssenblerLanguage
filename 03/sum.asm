.8086
.model small
.stack 1024
.data
inputbuf db 80,0,80 dup (?)
result dw 0
prompt db 'n (1-100, Enter defaults to 100): $'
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
 jnc sum_check
 cmp byte ptr inputbuf[1],0
 jne sum_bad
 mov ax,100
sum_check:
 cmp ax,1
 jb sum_bad
 cmp ax,100
 ja sum_bad
 mov cx,ax
 xor ax,ax
sum_next:
 add ax,cx
 loop sum_next
 ; AX holds the result, then demonstrate DS and SS storage.
 mov result,ax
 push result
 xor ax,ax
 pop ax
 call print16
 call newline
 jmp short sum_done
sum_bad:
 lea dx,badmsg
 mov ah,9
 int 21h
 mov ax,4c01h
 int 21h
sum_done:
 mov ax,4c00h
 int 21h
include input.inc
end start
