; ORBIT / 8086 real mode, MASM 5.0
.model small
.stack 1024
.data
include DATA.INC
skyfile db 'SKY.BIN',0
artfile db 'ART.BIN',0
dumpfile db 'FRAME.RAW',0
errmsg db 'Missing or incomplete BIN asset',13,10,'$'
testmode db 0
focus dw 4
rate dw 0
paused db 0
paths db 1
last dw ?
hiPhase dw 8 dup(?)
loPhase dw 8 dup(?)
points dw 8192 dup(?)
art db artsize dup(?)
px dw 28
py dw 150
tx dw ?
ty dw ?
pilot db 0
reverse db 0
visited db 0
nearby db 0
tailpos dw 0
tailbuf dw 24 dup(0)
labfile db 'LAB.BIN',0
mapfile db 'MAP.BIN',0
globe db 0
mesh db 1
freeze db 0
spin dw 0
tilt dw 32
zoom dw 2
radii dw 42,55,68
coords dw 45449,45586,45723
radius dw ?
basecoord dw ?
rowidx dw ?
normX dw ?
normY dw ?
depth dw ?
rotZ dw ?
latval dw ?
gridY dw ?
temp dw ?
cosidx dw ?
sinidx dw ?
texbase dw ?
labseg segment para public 'FAR_DATA'
labpic db 64000 dup(?)
labseg ends
mapseg segment para public 'FAR_DATA'
mapdata db 45860 dup(?)
mapseg ends
skyseg segment para public 'FAR_DATA'
sky db 64000 dup(?)
skyseg ends
backseg segment para public 'FAR_DATA'
frame db 64000 dup(?)
backseg ends
.code
start:
 mov ax,@data
 mov ds,ax
 cld
 cmp byte ptr es:[80h],0
 je normal
 cmp byte ptr es:[83h],'T'
 jne normal
 mov testmode,1
normal:
 lea dx,artfile
 lea di,art
 mov cx,artsize
 mov ax,ds
 call load
 lea dx,skyfile
 xor di,di
 mov cx,64000
 mov ax,skyseg
 call load
 lea dx,labfile
 xor di,di
 mov cx,64000
 mov ax,labseg
 call load
 lea dx,mapfile
 xor di,di
 mov cx,45860
 mov ax,mapseg
 call load
 call reset
 call cache
 mov ax,13h
 int 10h
 mov dx,3c8h
 xor al,al
 out dx,al
 inc dx
 lea si,art
 mov cx,768
palette:
 lodsb
 out dx,al
 loop palette
 call draw
 cmp testmode,0
 je live
 call dump
 call labtest
 call missiontest
 call check
 jmp quit
live:
 mov ah,0
 int 1ah
 mov last,dx
 cmp globe,0
 je systemtick
 cmp freeze,0
 jne poll
 inc spin
 call draw
 jmp poll
systemtick:
poll:
 mov ah,1
 int 16h
 jz tick
 xor ah,ah
 int 16h
 cmp al,27
 je quit
 call control
 call draw
 jmp poll
tick:
 xor ah,ah
 int 1ah
 cmp dx,last
 je poll
 mov last,dx
 cmp paused,0
 jne flyonly
 call advance
flyonly:
 call fly
 call draw
 jmp poll
quit:
 mov ax,3
 int 10h
 mov ax,4c00h
 int 21h

; DS:DX filename, AX:DI destination, CX required bytes
load proc near
 push ds
 push ax
 mov ax,3d00h
 int 21h
 pop bx
 jc broken
 mov ds,bx
 mov bx,ax
 mov dx,di
 mov ah,3fh
 int 21h
 jc broken
 cmp ax,cx
 jne broken
 mov ah,3eh
 int 21h
 pop ds
 ret
broken:
 pop ds
 lea dx,errmsg
 mov ah,9
 int 21h
 mov ax,4c01h
 int 21h
load endp

reset proc near
 mov globe,0
 mov mesh,1
 mov freeze,0
 mov spin,0
 mov tilt,32
 mov zoom,2
 mov px,28
 mov py,150
 mov pilot,0
 mov reverse,0
 mov visited,0
 mov tailpos,0
 mov bx,46
wipe:
 mov tailbuf[bx],0
 sub bx,2
 jns wipe
 mov focus,4
 mov rate,0
 mov paths,1
 mov paused,0
 xor bx,bx
initp:
 mov ax,phase0[bx]
 mov hiPhase[bx],ax
 mov loPhase[bx],0
 add bx,2
 cmp bx,16
 jb initp
 ret
reset endp

control proc near
 cmp al,'1'
 jb other
 cmp al,'8'
 ja other
 sub al,'1'
 xor ah,ah
 shl ax,1
 mov focus,ax
 ret
other:
 cmp al,'g'
 je switchlab
 cmp al,'G'
 jne route
switchlab:
 xor globe,1
 ret
route:
 cmp globe,0
 je navkey
 jmp labkey
navkey:
 cmp al,13
 jne arrows
 xor pilot,1
 ret
arrows:
 or al,al
 jnz ascii
 jmp steer
ascii:
 cmp al,' '
 jne faster
 xor paused,1
 ret
faster:
 cmp al,'='
 je upkey
 cmp al,'+'
 jne slower
upkey:
 cmp rate,3
 jae done
 inc rate
 ret
slower:
 cmp al,'-'
 jne letter
 cmp rate,0
 je done
 dec rate
 ret
letter:
 or al,20h
 cmp al,'v'
 jne single
 xor reverse,1
 ret
single:
 cmp al,'n'
 jne pathkey
 mov paused,1
 call advance
 ret
pathkey:
 cmp al,'o'
 jne restart
 xor paths,1
 ret
restart:
 cmp al,'r'
 jne done
 call reset
done:
 ret
control endp

; A full turn is 2^32. Overflow implements modulo one revolution.
advance proc near
 xor bx,bx
nextp:
 mov ax,lowInc[bx]
 mov dx,highInc[bx]
 mov cx,rate
 jcxz addp
scaleup:
 shl ax,1
 rcl dx,1
 loop scaleup
addp:
 cmp reverse,0
 je forward
 sub loPhase[bx],ax
 sbb hiPhase[bx],dx
 jmp short moved
forward:
 add loPhase[bx],ax
 adc hiPhase[bx],dx
moved:
 add bx,2
 cmp bx,16
 jb nextp
 ret
advance endp

; AX angle in 1/1024 turns, BX planet byte index. DI = y*320+x
project proc near
 and ax,1023
 shl ax,1
 mov si,ax
 mov ax,axisY[bx]
 call product
 add dx,100
 mov ax,320
 mul dx
 mov di,ax
 add si,512
 and si,2047
 mov ax,axisX[bx]
 call product
 add di,160
 add di,dx
 sub di,shiftX[bx]
 ret
project endp

; signed Q14 sine times AX, rounded to nearest integer
product proc near
 shl ax,1
 shl ax,1
 imul sines[si]
 add ax,8000h
 adc dx,0
 ret
product endp

cache proc near
 xor bx,bx
 lea bp,points
orbit:
 xor cx,cx
sample:
 mov ax,cx
 call project
 mov ds:[bp],di
 add bp,2
 inc cx
 cmp cx,1024
 jb sample
 add bx,2
 cmp bx,16
 jb orbit
 ret
cache endp

draw proc near
 mov ax,backseg
 mov es,ax
 cmp globe,0
 je overview
 call renderlab
 jmp present
overview:
 push ds
 mov ax,skyseg
 mov ds,ax
 xor di,di
 xor si,si
 mov cx,32000
 rep movsw
 pop ds
 cmp paths,0
 je planets
 lea si,points
 xor bx,bx
ringloop:
 mov dl,track
 cmp bx,focus
 jne regular
 mov dl,bright
regular:
 mov cx,1024
dotloop:
 lodsw
 mov di,ax
 mov es:[di],dl
 loop dotloop
 add bx,2
 cmp bx,16
 jb ringloop
planets:
 xor bx,bx
body:
 ; Three fixed point iterations of E = M + e*sin(E)
 mov ax,hiPhase[bx]
 mov cl,6
 shr ax,cl
 mov bp,ax
 mov cx,3
kepler:
 and ax,1023
 shl ax,1
 mov si,ax
 mov ax,factor[bx]
 call product
 mov ax,bp
 add ax,dx
 loop kepler
 call project
 cmp bx,focus
 jne otherbody
 mov ax,di
 xor dx,dx
 mov si,320
 div si
 mov tx,dx
 mov ty,ax
otherbody:
 sub di,4173
 mov ax,338
 mul bx
 add ax,offset art+768
 mov si,ax
 push di
 call sprite
 pop di
 cmp bx,focus
 jne skipmark
 mov si,offset art+768+5408
 call sprite
skipmark:
 add bx,2
 cmp bx,16
 jb body
 mov ax,880
 mul focus
 add ax,offset art+768+6084
 mov si,ax
 mov di,139
 mov dx,110
 mov bp,16
 call blit
 mov ax,rate
 cmp paused,0
 je running
 mov ax,4
running:
 mov dx,640
 mul dx
 add ax,offset art+768+6084+14080
 mov si,ax
 mov di,278
 mov dx,40
 mov bp,16
 call blit
 call cockpit
present:
 push ds
 mov ax,backseg
 mov ds,ax
 mov ax,0a000h
 mov es,ax
 xor si,si
 xor di,di
 mov cx,32000
 rep movsw
 pop ds
 ret
draw endp

sprite proc near
 mov dx,26
 mov bp,26
 call blit
 ret
sprite endp
blit proc near
rowloop:
 mov cx,dx
pixel:
 lodsb
 cmp al,keycol
 je clearpixel
 mov es:[di],al
clearpixel:
 inc di
 loop pixel
 add di,320
 sub di,dx
 dec bp
 jnz rowloop
 ret
blit endp

include PROBE.INC
include GLOBE.INC
; /T also renders 8 simulated days twice, then checks reset.
check proc near
 mov al,'8'
 call control
 mov al,'o'
 call control
 mov cx,3
press:
 mov al,'+'
 call control
 loop press
 call advance
 call draw
 mov al,' '
 call control
 call draw
 cmp focus,14
 jne failed
 cmp paused,1
 jne failed
 cmp paths,0
 jne failed
 cmp rate,3
 jne failed
 mov ax,hiPhase
 mov dx,loPhase
 push ax
 push dx
 call reset
 mov cx,8
eight:
 push cx
 call advance
 pop cx
 loop eight
 pop dx
 pop ax
 cmp ax,hiPhase
 jne failed
 cmp dx,loPhase
 jne failed
 mov al,'r'
 call control
 call draw
 mov byte ptr dumpfile,'P'
 call dump
 ret
failed:
 mov ax,3
 int 10h
 mov ax,4c02h
 int 21h
check endp

dump proc near
 lea dx,dumpfile
 xor cx,cx
 mov ah,3ch
 int 21h
 jc nodump
 mov bx,ax
 push ds
 mov ax,backseg
 mov ds,ax
 xor dx,dx
 mov cx,64000
 mov ah,40h
 int 21h
 pop ds
 mov ah,3eh
 int 21h
nodump:
 ret
dump endp
end start
