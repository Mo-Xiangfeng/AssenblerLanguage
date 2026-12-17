; Survey probe: screen-space guidance, independent of orbital time.
steer proc near
 cmp ah,48h
 jne downkey
 sub py,5
 jmp short manual
downkey:
 cmp ah,50h
 jne leftkey
 add py,5
 jmp short manual
leftkey:
 cmp ah,4bh
 jne rightkey
 sub px,5
 jmp short manual
rightkey:
 cmp ah,4dh
 jne ignored
 add px,5
manual:
 mov pilot,0
 call bounds
ignored:
 ret
steer endp

bounds proc near
 cmp px,7
 jge xmax
 mov px,7
xmax:
 cmp px,312
 jle ymin
 mov px,312
ymin:
 cmp py,35
 jge ymax
 mov py,35
ymax:
 cmp py,174
 jle bounded
 mov py,174
bounded:
 ret
bounds endp

; AX target minus current coordinate, limit per-axis displacement.
limit proc near
 cmp ax,4
 jle negbound
 mov ax,4
negbound:
 cmp ax,-4
 jge limited
 mov ax,-4
limited:
 ret
limit endp

shipaddr proc near
 mov ax,320
 mul py
 add ax,px
 mov di,ax
 ret
shipaddr endp

fly proc near
 call shipaddr
 mov bx,tailpos
 mov tailbuf[bx],di
 add bx,2
 cmp bx,48
 jb keep
 xor bx,bx
keep:
 mov tailpos,bx
 cmp pilot,0
 je coast
 mov ax,tx
 sub ax,px
 ; Approach a point 11 pixels alongside the selected planet.
 cmp tx,160
 ja fromleft
 add ax,11
 jmp short seek
fromleft:
 sub ax,11
seek:
 call limit
 add px,ax
 mov ax,ty
 sub ax,py
 call limit
 add py,ax
 call bounds
coast:
 ret
fly endp

; Avoid 16-bit overflow by rejecting distant X before squaring.
scanbody proc near
 mov nearby,0
 mov ax,px
 sub ax,tx
 cmp ax,-16
 jl distant
 cmp ax,16
 jg distant
 imul ax
 mov bx,ax
 mov ax,py
 sub ax,ty
 imul ax
 add ax,bx
 cmp ax,256
 ja distant
 mov nearby,1
 mov cx,focus
 shr cx,1
 mov al,1
 shl al,cl
 or visited,al
distant:
 ret
scanbody endp

tag proc near
 mov dx,60
 mov bp,10
 call blit
 ret
tag endp

cockpit proc near
 call scanbody
 mov bx,tailpos
 mov cx,24
trail:
 mov di,tailbuf[bx]
 or di,di
 jz emptyslot
 mov al,bright
 cmp cx,12
 ja dimtail
 mov al,cyan
dimtail:
 mov es:[di],al
emptyslot:
 add bx,2
 cmp bx,48
 jb nowrap
 xor bx,bx
nowrap:
 loop trail
 call shipaddr
 sub di,1926
 mov si,offset art+27132
 mov dx,13
 mov bp,13
 call blit
 mov di,6727
 mov si,offset art+24132
 cmp pilot,0
 je status
 add si,600
status:
 call tag
 cmp nearby,0
 je notclose
 mov di,6770
 mov si,offset art+25332
 call tag
notclose:
 cmp reverse,0
 je direct
 mov di,6975
 mov si,offset art+25932
 call tag
direct:
 cmp visited,255
 jne progress
 mov di,6870
 mov si,offset art+26532
 call tag
progress:
 mov dl,visited
 mov di,7290
 mov cx,8
bar:
 mov al,track
 shr dl,1
 jnc emptybar
 mov al,gold
emptybar:
 mov ah,al
 mov es:[di],ax
 mov es:[di+2],ax
 mov es:[di+320],ax
 mov es:[di+322],ax
 mov es:[di+640],ax
 mov es:[di+642],ax
 add di,7
 loop bar
 ret
cockpit endp

; Test mode: acquire Earth, verify time reversal and manual override.
missiontest proc near
 mov al,13
 call control
 mov cx,42
flighttest:
 push cx
 call advance
 call fly
 call draw
 pop cx
 loop flighttest
 test visited,4
 jz badflight
 mov byte ptr dumpfile,'S'
 call dump
 mov ax,4d00h
 call control
 cmp pilot,0
 jne badflight
 call reset
 mov al,'n'
 call control
 mov al,'v'
 call control
 mov al,'n'
 call control
 cmp paused,1
 jne badflight
 mov bx,14
verifytime:
 mov ax,hiPhase[bx]
 cmp ax,phase0[bx]
 jne badflight
 cmp loPhase[bx],0
 jne badflight
 sub bx,2
 jns verifytime
 mov pilot,1
 mov focus,0
tour:
 call draw
 mov cx,82
leg:
 push cx
 call fly
 call draw
 pop cx
 loop leg
 add focus,2
 cmp focus,16
 jb tour
 cmp visited,255
 jne badflight
 call reset
 ret
badflight:
 mov ax,3
 int 10h
 mov ax,4c03h
 int 21h
missiontest endp
