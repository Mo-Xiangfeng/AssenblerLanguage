; Planet lab. Orthographic inverse texture mapping, camera faces +Z.
labkey proc near
 cmp al,0
 jne labascii
 cmp ah,4bh
 jne turnright
 sub spin,4
 ret
turnright:
 cmp ah,4dh
 jne lookup
 add spin,4
 ret
lookup:
 cmp ah,48h
 jne lookdown
 cmp tilt,-128
 jle labdone
 sub tilt,16
 ret
lookdown:
 cmp ah,50h
 jne labdone
 cmp tilt,128
 jge labdone
 add tilt,16
 ret
labascii:
 cmp al,' '
 jne labplus
 xor freeze,1
 ret
labplus:
 cmp al,'+'
 je bigger
 cmp al,'='
 jne labminus
bigger:
 cmp zoom,4
 jae labdone
 add zoom,2
 ret
labminus:
 cmp al,'-'
 jne togglemesh
 cmp zoom,0
 je labdone
 sub zoom,2
 ret
togglemesh:
 or al,20h
 cmp al,'m'
 jne labdone
 xor mesh,1
labdone:
 ret
labkey endp

renderlab proc near
 push ds
 mov ax,labseg
 mov ds,ax
 xor si,si
 xor di,di
 mov cx,32000
 rep movsw
 pop ds
 mov ax,880
 mul focus
 add ax,offset art+6852
 mov si,ax
 mov di,16202
 mov dx,110
 mov bp,16
 call blit
 mov ax,360
 mul focus
 add ax,offset art+27301
 mov si,ax
 mov di,29643
 mov dx,60
 mov bp,12
 call blit
 mov ax,tilt
 add ax,128
 mov bx,98
 mul bx
 mov cl,8
 shr ax,cl
 mov di,43403
 add di,ax
 call slider
 mov ax,24
 mul zoom
 mov di,51403
 add di,ax
 call slider
 mov bx,zoom
 mov ax,radii[bx]
 mov radius,ax
 mov ax,coords[bx]
 mov basecoord,ax
 mov ax,focus
 mov cl,11
 shl ax,cl
 mov texbase,ax
 mov ax,tilt
 shl ax,1
 and ax,2047
 mov sinidx,ax
 add ax,512
 and ax,2047
 mov cosidx,ax
 mov ax,mapseg
 mov es,ax
 mov rowidx,0
labrow:
 mov bx,basecoord
 add bx,rowidx
 mov al,es:[bx]
 cbw
 mov normY,ax
 mov ax,rowidx
 add ax,100
 sub ax,radius
 mov bx,320
 mul bx
 add ax,101
 sub ax,radius
 mov di,ax
 xor cx,cx
labcol:
 mov bx,basecoord
 add bx,cx
 mov al,es:[bx]
 cbw
 mov normX,ax
 imul ax
 mov bx,ax
 mov ax,normY
 imul ax
 add bx,ax
 cmp bx,4096
 ja outside
 mov al,es:[bx+37256]
 xor ah,ah
 mov depth,ax
 call sampletex
 push es
 mov dx,backseg
 mov es,dx
 mov es:[di],al
 pop es
outside:
 inc di
 inc cx
 mov ax,radius
 shl ax,1
 cmp cx,ax
 jbe labcol
 inc rowidx
 cmp rowidx,ax
 jbe labrow
 mov ax,backseg
 mov es,ax
 ret
renderlab endp

slider proc near
 mov ax,gold+gold*256
 mov es:[di],ax
 mov es:[di+320],ax
 mov es:[di+640],ax
 mov es:[di+960],ax
 ret
slider endp

sampletex proc near
 ; Inverse X-axis rotation, Y' = Y cos - Z sin, Z' = Y sin + Z cos
 mov si,cosidx
 mov ax,normY
 call product
 mov temp,dx
 mov si,sinidx
 mov ax,depth
 call product
 mov bx,temp
 sub bx,dx
 mov gridY,bx
 mov al,es:[bx+37189]
 xor ah,ah
 mov latval,ax
 mov ax,normY
 call product
 mov temp,dx
 mov si,cosidx
 mov ax,depth
 call product
 add dx,temp
 mov rotZ,dx
 jns positiveZ
 neg dx
positiveZ:
 mov ax,65
 mul dx
 mov bx,normX
 or bx,bx
 jns positiveX
 neg bx
positiveX:
 add bx,ax
 mov al,es:[bx+32768]
 cmp rotZ,0
 jge front
 neg al
 add al,128
front:
 cmp normX,0
 jge rightside
 neg al
rightside:
 add ax,spin
 and ax,255
 mov bx,latval
 cmp mesh,0
 je material
 test al,31
 jz wire
 test gridY,31
 jnz material
wire:
 mov al,cyan
 ret
material:
 shr ax,1
 push cx
 mov cl,7
 shl bx,cl
 add bx,ax
 add bx,texbase
 mov bl,es:[bx]
 ; Diffuse lighting fixed in camera space, upper left light source.
 mov ax,depth
 shl ax,1
 sub ax,normX
 sub ax,normY
 sar ax,1
 sar ax,1
 sar ax,1
 jns lit
 xor ax,ax
lit:
 cmp ax,15
 jle shade
 mov ax,15
shade:
 mov bh,al
 mov al,es:[bx+41353]
 pop cx
 ret
sampletex endp

labtest proc near
 mov al,'g'
 call control
 mov al,'5'
 call control
 mov al,'+'
 call control
 call draw
 mov byte ptr dumpfile,'J'
 call dump
 mov ax,4800h
 call control
 mov al,'m'
 call control
 mov al,' '
 call control
 mov al,'-'
 call control
 call draw
 cmp freeze,1
 jne labfail
 cmp mesh,0
 jne labfail
 cmp tilt,16
 jne labfail
 cmp zoom,2
 jne labfail
 mov al,'g'
 call control
 cmp globe,0
 jne labfail
 call reset
 call draw
 mov byte ptr dumpfile,'F'
 ret
labfail:
 mov ax,3
 int 10h
 mov ax,4c04h
 int 21h
labtest endp
