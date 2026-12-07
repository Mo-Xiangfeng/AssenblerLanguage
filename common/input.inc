; Read a line with DOS 0Ah. AX = decimal value, CF set on invalid input.
readnum proc near
 push bx
 push cx
 push dx
 push si
 lea dx,inputbuf
 mov byte ptr inputbuf[1],0
 mov ah,0ah
 int 21h
 call newline
 xor cx,cx
 mov cl,inputbuf[1]
 jcxz rn_bad
 lea si,inputbuf[2]
 xor ax,ax
 mov bx,10
rn_digit:
 mov dl,[si]
 sub dl,'0'
 cmp dl,9
 ja rn_bad
 push dx
 mul bx
 or dx,dx
 pop dx
 jnz rn_bad
 xor dh,dh
 add ax,dx
 jc rn_bad
 inc si
 loop rn_digit
 clc
 jmp short rn_done
rn_bad:
 stc
rn_done:
 pop si
 pop dx
 pop cx
 pop bx
 ret
readnum endp
